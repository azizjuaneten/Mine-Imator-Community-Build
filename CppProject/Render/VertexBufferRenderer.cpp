#include "VertexBufferRenderer.hpp"

#include "AppHandler.hpp"
#include "Asset/Shader.hpp"
#include "Asset/Surface.hpp"
#include "Asset/VertexBuffer.hpp"
#include "GraphicsApiHandler.hpp"

#include <QThread>
#include <cstring>
#include <cmath>

namespace CppProject
{
	VertexBufferRenderer::VertexBufferRenderer()
	{
		currentBatch = new Batch;
	}

	VertexBufferRenderer::~VertexBufferRenderer()
	{
		for (OcclusionQuery* query : occlusionQueries)
		{
		#if API_D3D11
			releaseAndReset(query->query);
		#else
			if (query->query && GFX->glContext && QOpenGLContext::currentContext() == GFX->glContext)
				GFX->glDeleteQueries(1, &query->query);
		#endif
			delete query;
		}
	}

	void VertexBufferRenderer::BeginOcclusionObject(IntType id)
	{
		if (occlusionStage != 2 || activeOcclusionQuery || id < 0 || occlusionTested >= 512)
			return;
		OcclusionQuery* query = occlusionQueries.value(id, nullptr);
		if (!query)
		{
			query = new OcclusionQuery;
		#if API_D3D11
			D3D11_QUERY_DESC desc = {};
			desc.Query = D3D11_QUERY_OCCLUSION;
			if (FAILED(D3DDevice->CreateQuery(&desc, &query->query)))
		#else
			GFX->glGenQueries(1, &query->query);
			if (!query->query)
		#endif
			{
				delete query;
				return;
			}
			occlusionQueries.insert(id, query);
		}
		GFX->SubmitBatch();
		activeOcclusionQuery = query;
		currentOcclusionObject = id;
		occlusionTested++;
	#if API_D3D11
		D3DContext->Begin(query->query);
	#else
		GFX->glBeginQuery(GL_SAMPLES_PASSED, query->query);
	#endif
	}

	void VertexBufferRenderer::EndOcclusionObject()
	{
		if (!activeOcclusionQuery)
			return;
		GFX->SubmitBatch();
	#if API_D3D11
		D3DContext->End(activeOcclusionQuery->query);
	#else
		GFX->glEndQuery(GL_SAMPLES_PASSED);
		GL_CHECK_ERROR();
	#endif
		pendingOcclusionObjects.append(currentOcclusionObject);
		activeOcclusionQuery = nullptr;
		currentOcclusionObject = -1;
	}

	void VertexBufferRenderer::ResolveOcclusionQueries()
	{
		for (IntType id : pendingOcclusionObjects)
		{
			OcclusionQuery* query = occlusionQueries.value(id, nullptr);
			if (!query)
				continue;
			bool visible = true;
		#if API_D3D11
			UINT64 samples = 1;
			HRESULT result;
			do
			{
				result = D3DContext->GetData(query->query, &samples, sizeof(samples), 0);
				if (result == S_FALSE)
					QThread::yieldCurrentThread();
			} while (result == S_FALSE);
			if (result == S_OK)
				visible = samples > 0;
		#else
			GLuint samples = 1;
			GFX->glGetQueryObjectuiv(query->query, GL_QUERY_RESULT, &samples);
			visible = samples > 0;
			GL_CHECK_ERROR();
		#endif
			if (!visible)
				occlusionHidden.insert(id, true);
		}
		pendingOcclusionObjects.clear();
	}

	BoolType VertexBufferRenderer::OcclusionObjectHidden(IntType id)
	{
		if ((occlusionStage == 3 || occlusionStage == 4) && occlusionHidden.contains(id))
		{
			if (occlusionStage == 3)
				occlusionCulled++;
			else
				occlusionAuxCulled++;
			return true;
		}
		return false;
	}

	void VertexBufferRenderer::SetOcclusionStage(IntType stage)
	{
		if (stage == occlusionStage)
			return;
		GFX->SubmitBatch();
		if (stage == 1)
		{
			occlusionHidden.clear();
			pendingOcclusionObjects.clear();
			occlusionTested = occlusionCulled = occlusionAuxCulled = 0;
			GFX->SetDepthTest(true);
			GFX->SetDepthWrite(true);
			if (occlusionQueries.size() > 4096)
			{
				for (OcclusionQuery* query : occlusionQueries)
				{
				#if API_D3D11
					releaseAndReset(query->query);
				#else
					GFX->glDeleteQueries(1, &query->query);
				#endif
					delete query;
				}
				occlusionQueries.clear();
			}
		}
		else if (stage == 2)
		{
			depthWriteBeforeQueries = GFX->depthMask;
			GFX->SetDepthTest(true);
			GFX->SetDepthWrite(false);
		}
		else if (occlusionStage == 2)
		{
			EndOcclusionObject();
			ResolveOcclusionQueries();
			GFX->SetDepthWrite(depthWriteBeforeQueries);
		}
		occlusionStage = stage;
	}

	void VertexBufferRenderer::Add(VertexBuffer* buffer)
	{
		// Empty
		if (buffer->meshes.size() == 0)
			return;

		Mesh<>* mesh = buffer->meshes[0];

		// Cull this object's full bounds before it joins a shared batch.
		// Per-member testing prevents off-screen objects being kept by a visible neighbor.
		Bounds objectBounds;
		for (Mesh<>* objectMesh : buffer->meshes)
			objectBounds.AddBounds(objectMesh->bounds, GFX->matrixM);
		if (!objectBounds.empty && !GFX->IsVisible(objectBounds))
			return;


		// Max triangles exceeded
		if (currentBatch->numObjects && currentBatch->mesh.numIndices + mesh->numIndices >= MAX_BATCH_INDICES)
			SubmitBatch();

		// Append new object
		currentBatch->objects[currentBatch->numObjects] = buffer->id;
		currentBatch->matrixM[currentBatch->numObjects] = GFX->matrixM;
		currentBatch->bounds.AddBounds(mesh->bounds, GFX->matrixM);
		currentBatch->mesh.numVertices += mesh->numVertices;
		currentBatch->mesh.numIndices += mesh->numIndices;
		currentBatch->numObjects++;

		bool submit = GFX->shader->SubmitObject();
		if (!GFX->shader->useBatching ||
			submit ||
			currentBatch->numObjects >= MAX_BATCH_OBJECTS ||
			currentBatch->mesh.numIndices >= MAX_BATCH_INDICES)
			SubmitBatch();

	}

	void VertexBufferRenderer::SubmitBatch()
	{
		if (!currentBatch->numObjects || !GFX->shader || !GFX->shader->IsLoaded())
			return;

		submitBatch = nullptr;

		// Bind the only submitted vertex buffer if batching is disabled or max triangles was exceeded
		if (currentBatch->numObjects == 1)
		{
			VertexBuffer* buffer = FindVertexBuffer(currentBatch->objects[0]);
			IntType calls = buffer->Submit(GFX->shader, currentBatch->matrixM[0]);
			renderCalls += calls;
			if (calls)
				trianglesSubmitted += buffer->numIndices / 3;
		}
		else
		{
			// Look for identical batches
			for (Batch* frameBatch : activeBatches)
			{
				if (*currentBatch == *frameBatch)
				{
					submitBatch = frameBatch;
					break;
				}
			}

			// Use the current batch
			if (!submitBatch)
			{
				submitBatch = currentBatch;
				submitBatch->CreateBuffers();
				activeBatches.append(submitBatch);
			}

			// Render if within view
			if (GFX->IsVisible(currentBatch->bounds))
			{
				submitBatch->mesh.BeginUse();
				GFX->shader->SubmitVertices(Shader::TRIANGLE_LIST, submitBatch->mesh.numIndices);
				submitBatch->mesh.EndUse();
				renderCalls++;
				trianglesSubmitted += submitBatch->mesh.numIndices / 3;
			}
			else
				GFX->shader->ResetObjects();
		}

		// Mark as active
		if (submitBatch)
			submitBatch->isInCurrentFrame = true;

		// Reset current batch
		if (submitBatch == currentBatch)
			currentBatch = new Batch;
		else
			currentBatch->Reset();
	}

	void VertexBufferRenderer::EndFrame()
	{
		SubmitBatch();

		// Free unused batches
		IntType batchesFreed = 0;
		for (IntType b = 0; b < activeBatches.size(); b++)
		{
			Batch* batch = activeBatches[b];
			if (!batch->isInCurrentFrame)
			{
				delete batch;
				batchesFreed++;
				activeBatches.removeAt(b--);
			}
			else
				batch->isInCurrentFrame = false;
		}

		if (batchesCreated)
			batchesCreated = 0;

		if (batchesCopied)
			batchesCopied = 0;
	}

	VertexBufferRenderer::Batch::~Batch()
	{
		mesh.FreeBuffers();
	}

	bool VertexBufferRenderer::Batch::operator==(const Batch& other) const
	{
		if (numObjects != other.numObjects ||
			mesh.numVertices != other.mesh.numVertices ||
			mesh.numIndices != other.mesh.numIndices)
			return false;

		for (IntType i = 0; i < numObjects; i++)
			if (objects[i] != other.objects[i])
				return false;

		return true;
	}

	void VertexBufferRenderer::Batch::Reset()
	{
		numObjects = 0;
		bounds.Reset();
		mesh.numVertices = mesh.numIndices = 0;
		mesh.FreeBuffers();
	}

	void VertexBufferRenderer::Batch::CreateBuffers()
	{
		mesh.vertexData.Alloc(mesh.numVertices);
		mesh.indexData.Alloc(mesh.numIndices);

		IntType vertexOffset = 0, indexOffset = 0;
		for (IntType objIndex = 0; objIndex < numObjects; objIndex++)
		{
			Mesh<>* objMesh = FindVertexBuffer(objects[objIndex])->meshes[0];
			if (!objMesh->vertexData.Size())
				continue;

			// Copy vertices and assign object index
			memcpy(&mesh.vertexData[vertexOffset], objMesh->vertexData.Data(), objMesh->numVertices * sizeof(Vertex));
			for (IntType v = 0; v < objMesh->numVertices; v++)
				mesh.vertexData[vertexOffset + v].SetIndex(objIndex);

			// Copy indices and apply vertex offset
			for (IntType i = 0; i < objMesh->numIndices; i++)
				mesh.indexData[indexOffset + i] = objMesh->indexData.Value(i) + vertexOffset;

			vertexOffset += objMesh->numVertices;
			indexOffset += objMesh->numIndices;
		}

		mesh.CreateBuffers();
		VB->batchesCreated++;
	}
}