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
			quint64 sceneSignature = 0;
			QVector<quint64> members;
			bool pending = false;
			bool hasResult = false;
			bool validForPass = false;
			BoolType visible = true;
		#if API_D3D11
			ID3D11Query* query = nullptr;
		#else
			GLuint query = 0;
		#endif
		};

		// Query consecutive objects together. A group is hidden only when
		// the GPU reports zero samples for all of its members.
		static constexpr IntType OCCLUSION_GROUP_SIZE = 1;
		static constexpr IntType MAX_OCCLUSION_GROUPS = 4096;
		QVector<OcclusionQuery*> occlusionQueries;
		OcclusionQuery* activeOcclusionQuery = nullptr;
		QVector<quint64> currentOcclusionMembers;
		IntType occlusionGroupIndex = 0;
		IntType occlusionMemberCount = 0;
		bool reuseOcclusionGroup = false;
		VecType occlusionGroupCenter;
		IntType occlusionGroupBufferId = -1;
		RealType occlusionGroupExtent = 0;

		IntType occlusionUnproductiveFrames = 0;
		IntType occlusionPauseFrames = 0;

		// Periodically retry when the extra passes have not hidden anything.
		BoolType ShouldRunOcclusion();
		QHash<quint64, BoolType> occlusionResults;
		QHash<IntType, QVector<quint64>> occlusionObjectParts;
		QSet<IntType> occlusionInvalidObjects;
		IntType occlusionObject = -1;
		void BeginOcclusionObject(IntType id);
		void EndOcclusionObject();
		BoolType IsOcclusionObjectHidden(IntType id);
		quint64 occlusionSceneSignature = 1469598103934665603ull;
		IntType occlusionStage = 0;
		IntType occlusionTested = 0;
		IntType occlusionCulled = 0;
		IntType occlusionAuxCulled = 0;
		BoolType depthWriteBeforeQueries = false;

		quint64 GetOcclusionKey(const VertexBuffer* buffer) const;
		OcclusionQuery* GetOcclusionQuery(IntType index);
		void BeginOcclusionGroup();
		void EndOcclusionGroup();
		void ResolveOcclusionQueries();
		void PollOcclusionQuery(OcclusionQuery* query);
	};
}