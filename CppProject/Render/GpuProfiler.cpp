#include "AppHandler.hpp"
#include "GpuProfiler.hpp"

#if OS_WINDOWS
namespace CppProject
{
	GpuProfiler& GpuProfiler::Get()
	{
		static GpuProfiler profiler;
		return profiler;
	}

	GpuProfiler::~GpuProfiler()
	{
		current.Clear();
		for (Capture& capture : pending)
			capture.Clear();
	}

	void GpuProfiler::Capture::Clear()
	{
		for (Span& span : spans)
		{
			releaseAndReset(span.start);
			releaseAndReset(span.end);
		}

		spans.clear();

		releaseAndReset(disjoint);
	}

	void GpuProfiler::EndSpan()
	{
		if (activeSpan >= 0)
		{
			D3DContext->End(current.spans[activeSpan].end);
			activeSpan = -1;
		}
	}

	void GpuProfiler::BeginSpan(const QString& name)
	{
		if (!current.disjoint)
			return;

		EndSpan();

		D3D11_QUERY_DESC desc = { D3D11_QUERY_TIMESTAMP, 0 };
		Span span;
		span.name = name;
		if (D3DCheckError(D3DDevice->CreateQuery(&desc, &span.start)))
			return;
		
		if (D3DCheckError(D3DDevice->CreateQuery(&desc, &span.end)))
		{
			releaseAndReset(span.start);
			return;
		}

		D3DContext->End(span.start);
		current.spans.append(span);
		activeSpan = current.spans.size() - 1;
	}

	void GpuProfiler::BeginFrame()
	{
		if (!enabled || !IS_D3D11 || current.disjoint)
			return;

		GFX->SubmitBatch();

		D3D11_QUERY_DESC desc = { D3D11_QUERY_TIMESTAMP_DISJOINT, 0 };
		if (D3DCheckError(D3DDevice->CreateQuery(&desc, &current.disjoint)))
			return;

		D3DContext->Begin(current.disjoint);
		BeginSpan("RENDER");

		frameSpan = activeSpan;
		activeSpan = -1;
	}

	void GpuProfiler::EndFrame(RealType frame)
	{
		if (!current.disjoint)
			return;

		GFX->SubmitBatch();

		EndSpan();

		if (frameSpan >= 0)
		{
			D3DContext->End(current.spans[frameSpan].end);
			frameSpan = -1;
		}

		D3DContext->End(current.disjoint);
		current.frame = frame;
		pending.push_back(std::move(current));
		current = {};
	}

	bool GpuProfiler::TryReport(const Capture& capture)
	{
		D3D11_QUERY_DATA_TIMESTAMP_DISJOINT data = {};
		HRESULT result = D3DContext->GetData(capture.disjoint, &data, sizeof(data), D3D11_ASYNC_GETDATA_DONOTFLUSH);
		if (result == S_FALSE)
			return false;
		
		if (D3DCheckError(result) || data.Disjoint || !data.Frequency)
			return true;

		QMap<QString, double> totals;
		UINT64 first = 0, last = 0;
		for (const Span& span : capture.spans)
		{
			UINT64 start = 0, end = 0;
			HRESULT startResult = D3DContext->GetData(span.start, &start, sizeof(start), D3D11_ASYNC_GETDATA_DONOTFLUSH);
			HRESULT endResult = D3DContext->GetData(span.end, &end, sizeof(end), D3D11_ASYNC_GETDATA_DONOTFLUSH);
			if (startResult == S_FALSE || endResult == S_FALSE)
				return false;
			
			if (D3DCheckError(startResult) || D3DCheckError(endResult))
				return true;

			if (!first)
				first = start;
			
			last = std::max(last, end);
			totals[span.name] += (end - start) * 1000.0 / data.Frequency;
		}
		
		if (first)
			totals["TOTAL"] = (last - first) * 1000.0 / data.Frequency;
		
		for (auto it = totals.constBegin(); it != totals.constEnd(); ++it)
			DEBUG("GPU_PROFILE," + QString::number(capture.frame) + "," + it.key() + "," + QString::number(it.value(), 'f', 6));

		return true;
	}

	void GpuProfiler::Collect()
	{
		while (!pending.empty() && TryReport(pending.front()))
		{
			pending.front().Clear();
			pending.pop_front();
		}
	}

	void GpuProfiler::Finish()
	{
		if (pending.empty())
			return;

		D3DContext->Flush();

		while (!pending.empty())
		{
			Collect();

			if (!pending.empty())
				QThread::yieldCurrentThread();
		}
	}
}
#endif
