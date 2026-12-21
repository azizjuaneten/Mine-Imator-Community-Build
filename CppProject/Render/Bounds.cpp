#include "Bounds.hpp"

#include <cmath>

namespace CppProject
{
	Bounds::Bounds(const Heap<Vertex>& vertexData)
	{
		for (IntType i = 0; i < vertexData.Size(); i++)
		{
			const Vertex& vertex = vertexData.Value(i);
			AddPoint({ vertex.x, vertex.y, vertex.z });
		}
	}

	QVector<VecType> Bounds::GetPoints() const
	{
		return {
			{ minPoint.x, minPoint.y, minPoint.z, 1 },
			{ maxPoint.x, minPoint.y, minPoint.z, 1 },
			{ minPoint.x, maxPoint.y, minPoint.z, 1 },
			{ maxPoint.x, maxPoint.y, minPoint.z, 1 },
			{ minPoint.x, minPoint.y, maxPoint.z, 1 },
			{ maxPoint.x, minPoint.y, maxPoint.z, 1 },
			{ minPoint.x, maxPoint.y, maxPoint.z, 1 },
			{ maxPoint.x, maxPoint.y, maxPoint.z, 1 }
		};
	}

	void Bounds::AddPoint(VecType point)
	{
		if (empty)
		{
			minPoint = point;
			maxPoint = point;
			empty = false;
		}
		else
		{
			minPoint = { std::min(minPoint.x, point.x), std::min(minPoint.y, point.y), std::min(minPoint.z, point.z) };
			maxPoint = { std::max(maxPoint.x, point.x), std::max(maxPoint.y, point.y), std::max(maxPoint.z, point.z) };
		}
	}

	void Bounds::AddBounds(const Bounds& bounds)
	{
		if (bounds.empty)
			return;

		AddPoint(bounds.minPoint);
		AddPoint(bounds.maxPoint);
	}

	void Bounds::AddBounds(const Bounds& bounds, Matrix transform)
	{
		if (bounds.empty)
			return;

		// Transform the center and extents of an affine AABB without
		// allocating and transforming eight corners for each instance.
		const RealType cx = (bounds.minPoint.x + bounds.maxPoint.x) * 0.5;
		const RealType cy = (bounds.minPoint.y + bounds.maxPoint.y) * 0.5;
		const RealType cz = (bounds.minPoint.z + bounds.maxPoint.z) * 0.5;
		const RealType ex = (bounds.maxPoint.x - bounds.minPoint.x) * 0.5;
		const RealType ey = (bounds.maxPoint.y - bounds.minPoint.y) * 0.5;
		const RealType ez = (bounds.maxPoint.z - bounds.minPoint.z) * 0.5;
		const VecType center = transform * VecType(cx, cy, cz, 1.0);
		const RealType x = std::abs(transform.m[0]) * ex + std::abs(transform.m[4]) * ey + std::abs(transform.m[8]) * ez;
		const RealType y = std::abs(transform.m[1]) * ex + std::abs(transform.m[5]) * ey + std::abs(transform.m[9]) * ez;
		const RealType z = std::abs(transform.m[2]) * ex + std::abs(transform.m[6]) * ey + std::abs(transform.m[10]) * ez;
		AddPoint({ center.x - x, center.y - y, center.z - z, 1.0 });
		AddPoint({ center.x + x, center.y + y, center.z + z, 1.0 });
	}
}