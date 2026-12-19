#pragma once

#include "GraphicsApiHandler.hpp"

#if OS_WINDOWS
#include <deque>

namespace CppProject
{
	// Collects D3D11 timestamp timings between shader and frame boundaries.
	class GpuProfiler
	{
	public:
		// Returns the shared render profiler.
		static GpuProfiler& Get();

		// Releases active and queued timestamp queries.
		~GpuProfiler();

		// Starts a named interval within the active capture.
		void BeginSpan(const QString& name);

		// Ends the current named interval.
		void EndSpan();

		// Starts a capture after submitting preceding draws.
		void BeginFrame();

		// Queues the completed capture using the current timeline frame.
		void EndFrame(RealType frame);

		// Logs ready captures without flushing GPU work.
		void Collect();

		// Drains pending captures after rendering has stopped.
		void Finish();

		bool enabled = false;

	private:
		GpuProfiler() = default;
		GpuProfiler(const GpuProfiler&) = delete;
		GpuProfiler& operator=(const GpuProfiler&) = delete;

		struct Span
		{
			QString name;
			ID3D11Query* start = nullptr;
			ID3D11Query* end = nullptr;
		};

		struct Capture
		{
			// Releases the queries owned by this capture.
			void Clear();

			QVector<Span> spans;
			ID3D11Query* disjoint = nullptr;
			RealType frame = -1;
		};

		// Reports the capture once its timestamps are ready.
		static bool TryReport(const Capture& capture);

		Capture current;
		std::deque<Capture> pending;
		IntType activeSpan = -1;
		IntType frameSpan = -1;
	};
}
#endif
