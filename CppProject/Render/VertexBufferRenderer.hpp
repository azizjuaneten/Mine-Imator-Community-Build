#pragma once
#include "Asset/Shader.hpp"
#include "Asset/VertexBuffer.hpp"
#include "Type/MatrixType.hpp"

#include <QSet>

namespace CppProject
{
	struct VertexBuffer;

	// Stores a batch of vertex buffers and submits them to the GPU when needed.
	// When possible, batches from the same or previous frame are re-used and combined.
	struct VertexBufferRenderer
	{
		VertexBufferRenderer();
		~VertexBufferRenderer();

		// Sets the optional occlusion-culling stage (off, occluder, query, cull).
		void SetOcclusionStage(IntType stage);

		// Adds an object to the queue with the current uniform settings.
		void Add(VertexBuffer* buffer);

		// Submits all the queued objects for rendering.
		void SubmitBatch();

		// Cleans up unused batches for the current frame.
		void EndFrame();

		// A list of objects to be rendered.
		struct Batch
		{
			~Batch();

			// Returns whether the batch matches another.
			bool operator==(const Batch& other) const;

			// Reset the batch for continued usage.
			void Reset();

			// Creates and binds vertex and index buffers.
			void CreateBuffers();

			IntType objects[MAX_BATCH_OBJECTS];
			Matrix matrixM[MAX_BATCH_OBJECTS];
			IntType numObjects = 0;
			Mesh<> mesh;
			Bounds bounds;
			bool isInCurrentFrame = false;
		};

		Batch* currentBatch = nullptr;
		Batch* submitBatch = nullptr;

		QVector<Batch*> activeBatches;

		IntType renderCalls = 0;
		IntType batchesCreated = 0;
		IntType batchesCopied = 0;
		IntType trianglesSubmitted = 0;

		struct OcclusionQuery
		{
		#if API_D3D11
			ID3D11Query* query = nullptr;
		#else
			GLuint query = 0;
		#endif
			quint64 pendingSignature = 0;
			quint64 resultSignature = 0;
			bool pending = false;
			bool hasResult = false;
			bool visible = true;
		};

		QHash<IntType, OcclusionQuery*> occlusionQueries;
		QHash<IntType, BoolType> occlusionHidden;
		QVector<IntType> pendingOcclusionObjects;
		OcclusionQuery* activeOcclusionQuery = nullptr;
		IntType currentOcclusionObject = -1;
		quint64 occlusionSceneSignature = 1469598103934665603ull;
		IntType occlusionStage = 0;
		IntType occlusionTested = 0;
		IntType occlusionCulled = 0;
		IntType occlusionAuxCulled = 0;
		BoolType depthWriteBeforeQueries = false;

		void BeginOcclusionObject(IntType id);
		void EndOcclusionObject();
		BoolType OcclusionObjectHidden(IntType id);
		BoolType ShouldRunOcclusion() { return true; }
		OcclusionQuery* GetOcclusionQuery(IntType id);
		void ResolveOcclusionQueries();

	};
}