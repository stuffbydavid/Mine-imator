#pragma once

#include "Common.hpp"
#include "Type/VecType.hpp"
#include "Matrix.hpp"
#include "Bounds.hpp"

#define GFX GraphicsApiHandler::handler

// D3D11 headers
#if OS_WINDOWS
#include <windows.h>
#include <d3d11.h>
#if !RELEASE_MODE
#include <d3dcompiler.h>
#endif
#undef max
#undef min

#define D3DDevice GFX->d3dDevice
#define D3DContext GFX->d3dContext
#define DXGIFactory GFX->dxgiFactory
#define D3DCheckError(hResult) GFX->CheckD3DError(hResult, __FUNCTION__, __LINE__)
#endif

// GL headers
#include <QOpenGLFunctions_3_1>
#include <QOffscreenSurface>
#if DEBUG_MODE
#define GL_CHECK_ERROR() GFX->CheckGLError(__FUNCTION__, __LINE__)
#else
#define GL_CHECK_ERROR() false
#endif

namespace CppProject
{
	struct Shader;
	struct Surface;
	struct FrameBuffer;

	struct GraphicsApiHandler : QOpenGLFunctions_3_1
	{
		// Runs before QApp creation.
		GraphicsApiHandler();

		// Initialize graphics API and load application resources, runs after QApp creation.
		void Init();

		// Sets a world/view/projection matrix.
		void SetMatrix(IntType type, Matrix matrix);

		// Update frustum points from view * projection matrix.
		void UpdateFrustum();

		// Returns whether the given bounding box in world space is visible.
		BoolType IsVisible(const Bounds& worldBounds) const;

		// Submits the last batch of primitives/vertices to the GPU.
		void SubmitBatch();

		// Unbind sampled textures and invalidate cached bindings before changing render targets or textures.
		void ResetTextureBindings();

		// Returns the maximum width/height of an image or framebuffer.
		IntType GetMaxSize();

	#if OS_WINDOWS
		// Returns whether a Direct3D error has occurred.
		BoolType CheckD3DError(HRESULT result, QString func, IntType line);
	#endif

		// Returns whether an OpenGL error has occurred.
		BoolType CheckGLError(QString func, IntType line);

		// Starts rendering off-screen, returns whether successful.
		BoolType StartOffScreenRender();

		// Starts using a clipping rectangle.
		void ClipBegin(QRect rect);

		// Stops using a clipping rectangle.
		void ClipEnd();

		// Temporarily disables clipping while preserving the full nested clip state.
		void ClipSuspend();

		// Restores the most recently suspended nested clip state.
		void ClipResume();

		// Sets a framebuffer as render target at an index, optionally clearing it.
		void SetMRTIndex(IntType index, FrameBuffer* frameBuffer, QColor clearColor = QColor());

		// Resets the bound MRTs.
		void ResetMRT();

		// Clears the color buffer.
		void ClearColor(QColor color);

		// Clears the depth buffer.
		void ClearDepth();

		// Sets whether backface culling is enabled.
		void SetCulling(BoolType enabled);

		// Sets whether front faces are culled rather than back faces.
		void SetCullFrontFace(BoolType enabled);

		// Sets whether depth testing is enabled.
		void SetDepthTest(BoolType enabled);

		// Sets whether depth writing is enabled.
		void SetDepthWrite(BoolType enabled);

		// Apply a Direct3D depth stencil state based on the current depth settings.
		void ApplyDepthState();

		// Sets the depth comparison function.
		void SetDepthFunc(IntType func);

		// Sets which color channels can be written.
		void SetColorWrite(BoolType red, BoolType green, BoolType blue, BoolType alpha);

		// Sets whether color blending is enabled.
		void SetBlending(BoolType enabled);

		// Sets the blending functions.
		void SetBlendingFuncs(IntType src, IntType dest, IntType alphasrc, IntType alphadest);

		// Apply a Direct3D blend state based on the current blending settings.
		void ApplyBlendState();

		// Sets independent alpha blending for the mask and shared fog/emissive target.
		void SetMaskBlending(BoolType enabled, BoolType fog = false, BoolType unlit = false);

		// Alpha-blends sunlight and overwrites G-buffer data, including the combined color layout.
		void SetSunBlending(IntType index, BoolType enabled);

		// Applies sunlight blending and combined scene data overrides in OpenGL.
		void ApplySunBlendState();

		// Restores scene blending when true, otherwise uses normal alpha blending for the target.
		void SetTargetBlending(IntType index, BoolType enabled);

		// Apply the target blending state for assigned targets.
		void ApplyTargetBlendState();

		// Enables color writes for an individual render target.
		void SetTargetWrite(IntType index, BoolType enabled);

		// Set bias level for mipmapping.
		void SetLODBias(IntType value);

		// Set the highest sampled mipmap level.
		void SetMaxMip(IntType value);

		// Converts an integer to a QColor.
		static QColor IntToQColor(IntType in, RealType alpha = 1.0);

		// Convers a QColor to an integer.
		static IntType QColorToInt(const QColor& col);

		// Assets
		Shader* shader = nullptr;
		Surface* surface = nullptr;
		BoolType clipEnabled = false;
		QRect clipRect;
		QVector<QRect> clipStack;
		struct ClipState
		{
			BoolType enabled;
			QRect rect;
			QVector<QRect> stack;
		};
		QVector<ClipState> clipSuspendStack;

		// Matrix
		Matrix matrixM, matrixV, matrixP, matrixVP;
		Matrix frustumV, frustumP;
		VecType frustum[6];
		BoolType frustumUpdate = true;

		// Multi-view rendering
		BoolType pointMultiview = false;
		Bounds pointBounds;
		float pointParameters[12] = {};

		// Current GPU settings
		BoolType depthMask = false;
		BoolType depthTest = false;
		IntType depthFunc = 4; // cmpfunc_lessequal
		BoolType culling = false;
		BoolType cullFront = false;
		BoolType blend = false;
		IntType colorWriteMask = 15;
		IntType blendSrcFactor = 5; // bm_src_alpha
		IntType blendDstFactor = 6; // bm_inv_src_alpha
		IntType blendAlphaSrcFactor = 5;
		IntType blendAlphaDstFactor = 6;
		BoolType maskBlend = false, fogBlend = false, maskUnlit = false;
		IntType sunBlendIndex = 0;
		BoolType sunBlendEnabled = false;
		IntType targetAlphaBlendMask = 0, targetWriteDisableMask = 0;
		BoolType texFilter = false;
		BoolType texRepeat = true;
		IntType lodBias = 0;
		IntType maxMip = 1000;
		BoolType mipMap = true;

	#if OS_WINDOWS
		ID3D11Device* d3dDevice = nullptr;
		ID3D11DeviceContext* d3dContext = nullptr;
		QHash<QPair<IntType, IntType>, ID3D11SamplerState*> d3dSamplerStateMap;
		QHash<D3D11_CULL_MODE, ID3D11RasterizerState*> d3dRasterizerStateMap;
		enum DepthStencilState
		{
			DEPTH_TEST_WRITE,
			DEPTH_TEST_NO_WRITE,
			DEPTH_TEST_EQUAL_WRITE,
			DEPTH_TEST_EQUAL_NO_WRITE,
			DEPTH_NO_TEST_NO_WRITE,
			STENCIL_WRITE,
			STENCIL_TEST
		};
		QHash<DepthStencilState, ID3D11DepthStencilState*> d3dDepthStencilStateMap;

		struct BlendState
		{
			IntType src, dst, srcAlpha, dstAlpha, writeMask;
			IntType sunIndex;
			BoolType enabled, maskBlend, fogBlend, maskUnlit, sunEnabled;
			IntType targetAlphaBlendMask, targetWriteDisableMask;
			ID3D11BlendState* state = nullptr;
		};
		QVector<BlendState> d3dBlendStates;
		IntType d3dBlendStateIndex = -1;
		ID3D11BlendState* d3dNoBlendState = nullptr;
		ID3D11BlendState* d3dNoColorState = nullptr;
		QHash<IntType, D3D11_BLEND> d3dBlendColorMap;
		QHash<IntType, D3D11_BLEND> d3dBlendAlphaMap;
		IDXGIFactory* dxgiFactory = nullptr;
		QVector<ID3D11RenderTargetView*> d3dMrtRTVs;
		ID3D11DepthStencilView* d3dMrtDSV = nullptr;
	#endif

		QOpenGLContext* glContext = nullptr;
		QOffscreenSurface* glOffScreenSurface = nullptr;
		GLuint glHeadlessVboId = 0;
		GLuint glCurrentVboId = 0;
		QString glVersion = "";
		QHash<IntType, IntType> glBlendMap;
		IntType glMrtCount = 0;
		static bool glEnableLogger;

		static GraphicsApiHandler* handler;

	};
}
