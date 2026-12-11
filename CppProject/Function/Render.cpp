#include "Generated/Scripts.hpp"

#include "AppHandler.hpp"
#include "Asset/Shader.hpp"
#include "Asset/Surface.hpp"
#include "Render/GraphicsApiHandler.hpp"
#include "Render/GpuProfiler.hpp"

namespace CppProject
{
	void gpu_profile_frame(BoolType start)
	{
	#if OS_WINDOWS
		auto& profiler = GpuProfiler::Get();
		if (!profiler.enabled)
			return;

		if (start)
			profiler.BeginFrame();
		else
			profiler.EndFrame(global::_app ? global::_app->timeline_marker.Real() : -1);
	#endif
	}

	void gpu_profile_collect()
	{
	#if OS_WINDOWS
		GpuProfiler::Get().Collect();
	#endif
	}

	void gpu_set_opaque_pass(BoolType enable)
	{
		if (GFX->shader)
			GFX->shader->SetOpaquePass(enable);
	}

	void render_wait_gpu()
	{
		GFX->SubmitBatch();

	#if OS_WINDOWS
		if (IS_D3D11)
		{
			D3D11_QUERY_DESC desc = { D3D11_QUERY_EVENT, 0 };
			ID3D11Query* query = nullptr;
			if (D3DCheckError(D3DDevice->CreateQuery(&desc, &query)))
				return;

			D3DContext->End(query);
			D3DContext->Flush();
			HRESULT result;
			while ((result = D3DContext->GetData(query, nullptr, 0, D3D11_ASYNC_GETDATA_DONOTFLUSH)) == S_FALSE)
				QThread::yieldCurrentThread();

			query->Release();
			D3DCheckError(result);
		}
	#endif
		if (IS_OPENGL)
			GFX->glFinish();
	}

	void render_update_frustum()
	{
		GFX->UpdateFrustum();
	}

	void render_set_viewport(IntType x, IntType y, IntType width, IntType height)
	{
		GFX->SubmitBatch();

	#if OS_WINDOWS
		if (IS_D3D11)
		{
			D3D11_VIEWPORT viewport = { (float)x, (float)y, (float)width, (float)height, 0.0f, 1.0f };
			D3DContext->RSSetViewports(1, &viewport);
		}
	#endif
		if (IS_OPENGL)
		{
			// Convert top-left surface coordinates to OpenGL's bottom-left origin
			GFX->glViewport(x, GFX->surface->size.height() - y - height, width, height);
			GL_CHECK_ERROR();
		}
	}

	void render_set_target_write(IntType index, BoolType enabled)
	{
		if (index >= 0 && index < 8)
			GFX->SetTargetWrite(index, enabled);
	}

	BoolType render_mask_blend_is_supported()
	{
		return !IS_OPENGL || Shader::gl43Supported;
	}

	BoolType render_set_target_blend(IntType index, BoolType enabled)
	{
		if (IS_OPENGL && !Shader::gl43Supported)
			return false;

		GFX->SetTargetBlending(index, enabled);
		
		return true;
	}

	BoolType render_set_mask_blend(BoolType enabled, IntType mask, IntType fog, BoolType unlit)
	{
		if (!render_mask_blend_is_supported())
			return false;

		GFX->SubmitBatch();

		if (enabled && !GFX->maskBlend)
		{
			Surface* surf = FindSurface(mask);
			Surface* fogSurf = (fog != noone ? FindSurface(fog) : nullptr);
			if (!surf || (fog != noone && !fogSurf))
				return false;

			surf->ClearColorCache();
			GFX->SetMRTIndex(1, surf->frameBuffer, QColor(0, 0, 0, 0));

			if (fogSurf)
			{
				fogSurf->ClearColorCache();
				GFX->SetMRTIndex(2, fogSurf->frameBuffer, QColor(0, 0, 0, 0));
			}
		}
		else if (!enabled)
		{
			GFX->ResetMRT();
			GFX->surface->frameBuffer->BeginUse();
		}

		GFX->SetMaskBlending(enabled, enabled && fog != noone, enabled && unlit);

		return true;
	}

	BoolType render_high_shadows_viewports(BoolType enabled, IntType size, VecType eye, RealType range)
	{
		Shader* shader = FindShader(ID_shader_depth_point);
		if (enabled && (!shader || !shader->IsLoaded() || shader->pointMultiviewUniform < 0 || (IS_OPENGL && shader->glPointProjection < 0)))
			return false;

	#if OS_WINDOWS
		if (enabled && IS_D3D11 && !shader->d3dPointShader)
			return false;
	#endif

		GFX->SubmitBatch();
		
		GFX->pointMultiview = enabled;
		
		if (!enabled)
		{
			render_set_viewport(0, 0, GFX->surface->size.width(), GFX->surface->size.height());
			return true;
		}

		// Multi-view setup
		const Matrix& projection = GFX->matrixP;
		Matrix vertical = Matrix::LookAt(eye, eye + VecType(0, -0.0001, 1), { 0, 0, 1 });
		RealType extent = range * 1.0001;

		GFX->pointBounds = Bounds(eye - VecType(extent, extent, extent), eye + VecType(extent, extent, extent));

		// Keep the existing projection and vertical-face normalization
		float* parameters = GFX->pointParameters;
		parameters[0] = eye.x;
		parameters[1] = eye.y;
		parameters[2] = eye.z;
		parameters[3] = vertical.m[10];
		parameters[4] = projection.m[0];
		parameters[5] = projection.m[5];
		parameters[6] = projection.m[10];
		parameters[7] = projection.m[14];
		parameters[8] = vertical.m[0];
		parameters[9] = vertical.m[5];
		parameters[10] = vertical.m[9];
		parameters[11] = vertical.m[6];
	
	#if OS_WINDOWS
		if (IS_D3D11)
		{
			D3D11_VIEWPORT viewports[6];
			for (IntType face = 0; face < 6; face++)
				viewports[face] = { (float)((face % 3) * size), (float)((face / 3) * size), (float)size, (float)size, 0.0f, 1.0f };
			
			D3DContext->RSSetViewports(6, viewports);
		}
	#endif
		if (IS_OPENGL)
		{
			GLfloat viewports[6 * 4];
			for (IntType face = 0; face < 6; face++)
			{
				viewports[face * 4] = (face % 3) * size;
				viewports[face * 4 + 1] = GFX->surface->size.height() - (face / 3 + 1) * size;
				viewports[face * 4 + 2] = viewports[face * 4 + 3] = size;
			}

			Shader::gl43Core->glViewportArrayv(0, 6, viewports);
			GL_CHECK_ERROR();
		}

		return true;
	}

	void render_high_set_sun_blend(IntType index, BoolType enabled)
	{
		if (render_mask_blend_is_supported())
			GFX->SetSunBlending(index, enabled);
	}

	BoolType render_high_set_color_gbuffers(IntType depth, IntType normal, IntType material, IntType shadows, IntType specular)
	{
		if (!render_mask_blend_is_supported() || !GFX->maskBlend || !GFX->fogBlend)
			return false;
		
		Surface* surfaces[] = {
			FindSurface(depth),
			FindSurface(normal),
			FindSurface(material),
			FindSurface(shadows),
			FindSurface(specular)
		};
		QColor clearColors[] = {
			QColor(255, 0, 0, 255),
			QColor(0, 0, 0, 0),
			QColor(0, 0, 0, 0),
			QColor(0, 0, 0, 255),
			QColor(0, 0, 0, 255)
		};

		for (Surface* surface : surfaces)
			if (!surface)
				return false;
		
		GFX->SubmitBatch();
		
		for (IntType i = 0; i < 5; i++)
		{
			surfaces[i]->ClearColorCache();
			GFX->SetMRTIndex(i + 3, surfaces[i]->frameBuffer, clearColors[i]);
		}
		
		GFX->SetSunBlending(6, true);
		
		return true;
	}
}
