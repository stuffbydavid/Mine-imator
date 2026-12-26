#include "AppHandler.hpp"
#include "AppWindow.hpp"

#include "Asset/Font.hpp"
#include "Asset/Shader.hpp"
#include "Asset/Sound.hpp"
#include "Asset/Surface.hpp"
#include "ErrorDialog.hpp"
#include "Generated/Scripts.hpp"
#include "Render/GLWidget.hpp"
#include "Render/GraphicsApiHandler.hpp"
#include "Render/GpuProfiler.hpp"
#include "Render/PrimitiveRenderer.hpp"
#include "Render/Raycast.hpp"
#include "Render/TexturePage.hpp"
#include "Render/VertexBufferRenderer.hpp"

#include <QDesktopWidget>
#include <QJsonDocument>
#include <QJsonObject>
#include <QMessageBox>
#include <QNetworkInterface>
#include <QSslConfiguration>
#include <QStyle>
#include <QTimer>

#ifdef OS_WINDOWS
#define USE_GPU 1
typedef unsigned long DWORD;
extern "C" __declspec(dllexport) DWORD NvOptimusEnablement = USE_GPU;
extern "C" __declspec(dllexport) DWORD AmdPowerXpressRequestHighPerformance = USE_GPU;
#elif OS_MAC
#include <IOKit/hidsystem/IOLLEvent.h>
#else
#include <X11/keysym.h>
#endif

int main(int argc, char* argv[])
{
	CppProject::AppHandler* app = new CppProject::AppHandler(argc, argv);
	int result = app->Run();
	delete app;
	return result;
}

namespace CppProject
{
	AppHandler* AppHandler::handler = nullptr;
	Random::ThreadData Random::threadData[OPENMP_MAX_THREADS];
	IntType Printer::indent = 0;

	void PackCacheFinishWrites();

	AppHandler::AppHandler(int& argc, char* argv[])
	{
		handler = this;

		try
		{
			// Initialize string table
			StringType::AddQThread(QThread::currentThread());
			VecType::AddQThread(QThread::currentThread());
			StringType::AddGMLStrings();

			// Parse args
			for (int a = 1; a < argc; a++)
			{
				QString arg = argv[a];
				QString nextArg = (a + 1 < argc) ? argv[a + 1] : "";

				if (arg == "--gfx")
				{
					nextArg = nextArg.toLower();

				#if OS_WINDOWS
					if (nextArg == "d3d" || nextArg == "d3d11")
						gfxApi = GfxApi::D3D11;
					else
				#endif

					if (nextArg == "gl" || nextArg == "opengl")
						gfxApi = GfxApi::OpenGL;
					else
						FATAL("Unknown graphics API: " + nextArg);
					
					a++;
					
					continue;
				}
				else if (arg == "--saveShaders" && !RELEASE_MODE)
				{
					Shader::saveConverted = true;
					continue;
				}
				else if (arg == "--gpuProfile")
				{
				#if OS_WINDOWS
					GpuProfiler::Get().enabled = true;
				#endif
					continue;
				}
				else if (arg == "--test" && !RELEASE_MODE)
					headless = true;

				args.append(arg);
			}

			// Create graphics API handler
			new GraphicsApiHandler;

			// Disable DPI scaling
			QCoreApplication::setAttribute(Qt::AA_DisableHighDpiScaling);

			// Create application
			new QApplication(argc, argv);
			QCoreApplication::setApplicationName(PROJECT_NAME);

			// Initialize HTTPS certificates while startup loads the application assets
			QThread* sslThread = QThread::create([]
			{
				QSslConfiguration::defaultConfiguration();
			});
			threads.append(sslThread);
			sslThread->start();

			// Set working directory
		#if RELEASE_MODE
			gmlGlobal::working_directory = QCoreApplication::applicationDirPath() + "/";
			gmlGlobal::debug_mode = false;
		#else
			DEBUG("Debug mode enabled");
			gmlGlobal::working_directory = QDir::currentPath() + "/";
			gmlGlobal::debug_mode = true;
		#endif

			// Set paths
			QDir().mkpath(user_directory_get());
			QDir().mkpath(projects_directory_get());

			// Cycle logs
			StringType prevLog = log_file_get();
			if (file_exists_lib(prevLog))
			{
				StringType prevLogDest = filename_change_ext(log_file_get(), ".previous.txt");
				file_delete_lib(prevLogDest);
				file_rename_lib(prevLog, prevLogDest);
			}

			DEBUG("Mine-imator version " + version_get() + " (" + mineimator_version_date + ")");

		#if OS_WINDOWS
		#ifdef _WIN64
			DEBUG("Platform: Windows x64");
			DEBUG("Executable: 64-bit");
		#else
			DEBUG("Platform: Windows x86");
			DEBUG("Executable: 32-bit");
		#endif
			DEBUG("Graphics API: " + QString(IS_D3D11 ? "D3D11" : "OpenGL"));
		#elif OS_MAC
			DEBUG("Platform: MacOS");
		#else
			DEBUG("Platform: Linux");
		#endif

			DEBUG("OS: " + os_get());
			DEBUG("working_directory: " + gmlGlobal::working_directory);
			DEBUG("user_directory: " + user_directory_get());
			DEBUG("DPI: " + NumStr(qApp->desktop()->logicalDpiX()));

			omp_set_num_threads(std::min(omp_get_max_threads(), OPENMP_MAX_THREADS));
			DEBUG("OpenMP max threads: " + NumStr(omp_get_max_threads()));

			// Create temporary folder
			StringType fileDir = file_directory_get();
			if (QDir(fileDir).exists())
				DEBUG("Using file directory " + fileDir);
			else if (QDir().mkdir(fileDir))
				DEBUG("Created file directory " + fileDir);
			else
				FATAL("Could not create file directory " + fileDir);

			QString mcDir = minecraft_java_directory_get();
			if (QDir(mcDir).exists())
				DEBUG("Minecraft Java location: " + mcDir);
			else
				DEBUG("Minecraft Java not found");

			// Set globals
			gmlGlobal::delta_time = 1.0;
			gmlGlobal::GM_runtime_version = "NA";
			gmlGlobal::async_load = ds_map_create();
			targetFps = 60;
			fpsLastUpdate = QDateTime::currentDateTime();
			startTime = QDateTime::currentDateTime().toMSecsSinceEpoch();

			// Map cursors
			cursorMap[cr_none] = Qt::BlankCursor;
			cursorMap[cr_default] = Qt::ArrowCursor;
			cursorMap[cr_beam] = Qt::IBeamCursor;
			cursorMap[cr_drag] = Qt::ClosedHandCursor;
			cursorMap[cr_size_nesw] = Qt::SizeBDiagCursor;
			cursorMap[cr_size_ns] = Qt::SizeVerCursor;
			cursorMap[cr_size_nwse] = Qt::SizeFDiagCursor;
			cursorMap[cr_size_we] = Qt::SizeHorCursor;
			cursorMap[cr_size_all] = Qt::SizeAllCursor;
			cursorMap[cr_handpoint] = Qt::PointingHandCursor;

			// Map Qt/GML key codes
			keyMap[Qt::Key_Backspace] = vk_backspace;
			keyMap[Qt::Key_CapsLock] = 20;
			keyMap[Qt::Key_Clear] = 12;
			keyMap[Qt::Key_Delete] = vk_delete;
			keyMap[Qt::Key_Down] = vk_down;
			keyMap[Qt::Key_End] = vk_end;
			keyMap[Qt::Key_Return] = keyMap[Qt::Key_Enter] = vk_enter;
			keyMap[Qt::Key_Escape] = vk_escape;
			keyMap[Qt::Key_F1] = vk_f1;
			keyMap[Qt::Key_F2] = vk_f2;
			keyMap[Qt::Key_F3] = vk_f3;
			keyMap[Qt::Key_F4] = vk_f4;
			keyMap[Qt::Key_F5] = vk_f5;
			keyMap[Qt::Key_F6] = vk_f6;
			keyMap[Qt::Key_F7] = vk_f7;
			keyMap[Qt::Key_F8] = vk_f8;
			keyMap[Qt::Key_F9] = vk_f9;
			keyMap[Qt::Key_F10] = vk_f10;
			keyMap[Qt::Key_F11] = vk_f11;
			keyMap[Qt::Key_F12] = vk_f12;
			keyMap[Qt::Key_Home] = vk_home;
			keyMap[Qt::Key_Insert] = vk_insert;
			keyMap[Qt::Key_Left] = vk_left;
			keyMap[Qt::Key_Menu] = 93;
			keyMap[Qt::Key_NumLock] = 144;
			keyMap[Qt::Key_PageDown] = vk_pagedown;
			keyMap[Qt::Key_PageUp] = vk_pageup;
			keyMap[Qt::Key_Pause] = vk_pause;
			keyMap[Qt::Key_Print] = vk_printscreen;
			keyMap[Qt::Key_Right] = vk_right;
			keyMap[Qt::Key_ScrollLock] = 145;
			keyMap[Qt::Key_Space] = vk_space;
			keyMap[Qt::Key_Super_L] = 91;
			keyMap[Qt::Key_Super_R] = 92;
			keyMap[Qt::Key_Tab] = keyMap[Qt::Key_Backtab] = vk_tab;
			keyMap[Qt::Key_Up] = vk_up;

			// Media keys
			keyMap[Qt::Key_Search] = 170;
			keyMap[Qt::Key_VolumeMute] = 173;
			keyMap[Qt::Key_VolumeDown] = 174;
			keyMap[Qt::Key_VolumeUp] = 175;
			keyMap[Qt::Key_MediaNext] = 176;
			keyMap[Qt::Key_MediaPrevious] = 177;
			keyMap[Qt::Key_MediaStop] = 178;
			keyMap[Qt::Key_MediaTogglePlayPause] = 179;

			// Punctuation uses the virtual key codes in text_control_name
			keyMap[Qt::Key_Semicolon] = 186;
			keyMap[Qt::Key_Equal] = 187;
			keyMap[Qt::Key_Comma] = 188;
			keyMap[Qt::Key_Minus] = 189;
			keyMap[Qt::Key_Period] = 190;
			keyMap[Qt::Key_Slash] = 191;
			keyMap[Qt::Key_QuoteLeft] = 192;
			keyMap[Qt::Key_BracketLeft] = 219;
			keyMap[Qt::Key_Backslash] = 220;
			keyMap[Qt::Key_BracketRight] = 221;
			keyMap[Qt::Key_Apostrophe] = 222;

			// Distinguish keypad keys from the same characters on the main keyboard
			const int keypad = Qt::KeypadModifier;
			for (int i = 0; i < 10; i++)
				keyMap[keypad | (Qt::Key_0 + i)] = vk_numpad0 + i;

			keyMap[keypad | Qt::Key_Asterisk] = vk_multiply;
			keyMap[keypad | Qt::Key_Plus] = vk_add;
			keyMap[keypad | Qt::Key_Minus] = vk_subtract;
			keyMap[keypad | Qt::Key_Comma] = vk_decimal;
			keyMap[keypad | Qt::Key_Period] = vk_decimal;
			keyMap[keypad | Qt::Key_Slash] = vk_divide;

			// Initialize D3D11 manually, OpenGL manually only when headless
		#if OS_WINDOWS
			if (IS_D3D11)
				GFX->Init();
		#endif
			if (IS_OPENGL && headless)
				GFX->Init();

			// Initialize audio
			audio.Init();

			if (headless)
			{
				if (!GFX->StartOffScreenRender())
					FATAL("Could not start headless rendering");
				
				headlessSurface = new Surface({ 1, 1 });
			}
			else
				// Create main window
				AddWindow();
		}
		catch (const QString& ex)
		{
			if (headless)
				DEBUG("[FATAL ERROR] " + ex);
			else
				new ErrorDialog(ex);
			
			qApp->exit(1);
		}
	}

	AppHandler::~AppHandler()
	{
		StringType::qThreadActive = false;
	}

	int AppHandler::Run()
	{
		int result = qApp->exec();

	#if OS_WINDOWS
		if (!result)
			GpuProfiler::Get().Finish();
	#endif

		PackCacheFinishWrites();

		// Wait for all threads to finish
		for (QThread* thread : threads)
		{
			thread->wait();
			delete thread;
		}

		threads.clear();

		return result;
	}

	void AppHandler::LoadAssets()
	{
		if (prRenderer)
			return;

		DEBUG("Load assets");

		// Create renderers
		prRenderer = new PrimitiveRenderer;
		vbRenderer = new VertexBufferRenderer;
		worldRaycast = new Raycast;

		// Reserve UI and resource texture pages before loading assets
		texture_page_set_current(texture_page_create());
		texture_page_create();

		// Load sprites and shaders into memory
		Shader::Init();
		Asset::Load();

		// GPU settings
		gpu_set_blendenable(true);
		gpu_set_blendmode(bm_normal);
		gpu_set_ztestenable(false);
		gpu_set_zwriteenable(false);
		gpu_set_cullmode(cull_counterclockwise);

		DEBUG("Resources loaded");

		// Start application loop
		fpsSampleStart = std::chrono::steady_clock::now();
		fpsSampleFrames = 0;
		gmlGlobal::fps = 0;
		stepDeadline = fpsSampleStart + std::chrono::milliseconds(10);
		frameTimer.Reset();

		stepTimer.start(10, Qt::PreciseTimer, this);
	}

	AppWindow* AppHandler::AddWindow(QRect rect, IntType id, AppWindow* from)
	{
		// Create main window
		AppWindow* win = new AppWindow(id);
		mouseWindow = win;
		windows.append(win);

		// Set as main
		if (!mainWindow)
			mainWindow = win;

		if (rect == QRect()) // Show minimized if no rect given
			win->showMinimized();
		
		else if (from) // Show relative to a window
		{
			win->setGeometry(from->x() + rect.x(), from->y() + rect.y() + QApplication::style()->pixelMetric(QStyle::PM_TitleBarHeight) + 4, rect.width(), rect.height());
			win->ShowNormal();
		}
		else
		{
			win->setGeometry(rect);
			win->ShowNormal();
		}

		win->UpdateSize();
		
		return win;
	}

	void AppHandler::timerEvent(QTimerEvent* event)
	{
		stepTimer.stop();

	#if OS_WINDOWS
		GpuProfiler::Get().Collect();
	#endif

		auto stepStart = std::chrono::steady_clock::now();
		BoolType loading = (!headless && global::_app && load_active());
		BoolType drawFrame = (!loading || stepStart >= loadDrawDeadline);
		BoolType loadMore = false;

		// Measure the full interval between update steps
		if (drawFrame)
		{
			gmlGlobal::delta_time = frameTimer.ElapsedMs() * 1000.0;
			frameTimer.Reset();
			loadDrawDeadline = stepStart + std::chrono::milliseconds(33);
		}
		
		audio.Update();
		Sound::UpdateLoads();

		// Debug
		if (drawFrame && keyboard_check_pressed(vk_f6) && !RELEASE_MODE)
		{
			move_all_to_texture_page();
			TexturePage::Debug();
		}

		QVector<AppWindow*> activeWindows = windows;
		if (headless)
			activeWindows = { nullptr };
		else if (!drawFrame)
			activeWindows = { mainWindow };

		// Loop through opened windows or a single headless render target
		for (AppWindow* win : activeWindows)
		{
			if (win && win->closing)
				continue;

			currentWindow = win;

			// Set mouse to widget window
			if (win && mouseWindow == win)
			{
				if (AppWin->mouseLocked)
				{
					QPoint winPos = AppWin->mouseLockWinPos + (AppWin->mousePos - AppWin->mouseLastPos) / scale;
					gmlGlobal::mouse_x = winPos.x();
					gmlGlobal::mouse_y = winPos.y();
				}
				else
				{
					gmlGlobal::mouse_x = win->mousePos.x() / scale;
					gmlGlobal::mouse_y = win->mousePos.y() / scale;
				}
			}
			else
				gmlGlobal::mouse_x = gmlGlobal::mouse_y = -1;

			if (!GFX->StartOffScreenRender())
				continue;
			
			GFX->surface = win ? win->GetSurface() : headlessSurface;
			GFX->surface->BeginUse(win ? win->size() : QSize());

			if (drawFrame)
				GFX->ClearDepth();
			
			GFX->shader = PR->GetShader();
			GFX->shader->BeginUse();

			// Run application
			try
			{
				// Start
				if (!global::_app)
				{
					new app;
					app_event_create(global::_app->id);
				}

				// Load resources
				if (loading && win == mainWindow)
					loadMore = load_update();
				
				if (drawFrame)
				{
					app_event_step(global::_app->id);
					app_event_draw(global::_app->id);
				}
			}
			catch (AppEndRequest)
			{
				DEBUG("App end requested");

				GFX->shader->EndUse();
				GFX->surface->EndUse();
				
				if (win)
				{
					mainWindow->closing = true;
					mainWindow->close();
				}
				else
					qApp->exit();
				
				return;
			}
			catch (const QString& ex)
			{
				if (headless)
				{
					DEBUG("[FATAL ERROR] " + ex);

					GFX->shader->EndUse();
					GFX->surface->EndUse();
					
					qApp->exit(1);
					
					return;
				}
				else
					new ErrorDialog(ex);

				qApp->exit(1);
			}

			GFX->SubmitBatch();

			GFX->shader->EndUse();
			GFX->surface->EndUse();

			if (win && drawFrame)
			{
				win->mouseWheel = 0;
				win->mouseWheelDelta = QPointF();
				win->mouseLastPos = win->mousePos;
				if (win->mouseUnlock)
					win->mouseLocked = win->mouseUnlock = false;

				win->Present();
				win->UpdateSize();
			}
		}

		if (drawFrame)
			VB->EndFrame();

		currentWindow = mainWindow;
		blocked = false;

		// Wait between loading batches
		if (!drawFrame)
		{
			int delay = 0;
			if (!loadMore && load_active())
				delay = 33;
			stepTimer.start(delay, Qt::PreciseTimer, this);
			
			return;
		}

		// Reset pressed & release key states
		for (IntType key : keyStateMap.keys())
			keyStateMap[key].pressed = keyStateMap[key].released = false;
		
		keyStateMap[vk_nokey].pressed = keyStateMap[vk_nokey].released = true;

		// Add new window(s)
		if (!headless && global::_app->window_state == "")
		{
			for (const AddedWindow& addWin : addedWindows)
			{
				AppWindow* win = AddWindow(addWin.rect, addWin.id, addWin.from);
				if (addWin.maximize)
					win->Maximize();
			}

			addedWindows.clear();
		}

		// Measure completed frames
		auto fpsNow = std::chrono::steady_clock::now();
		fpsSampleFrames++;
		
		double fpsElapsed = std::chrono::duration<double>(fpsNow - fpsSampleStart).count();
		if (fpsElapsed >= 1.0)
		{
			gmlGlobal::fps = std::clamp(IntType(fpsSampleFrames / fpsElapsed + 0.5), IntType(0), targetFps);
			fpsSampleFrames = 0;
			fpsSampleStart = fpsNow;
		}

		// Update fps every second
		if (fpsLastUpdate.msecsTo(QDateTime::currentDateTime()) > 1000)
		{
			// Measure processing time directly, excluding the variable timer delay
			double elapsedMs = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - stepStart).count();
			if (elapsedMs > 0.0)
				gmlGlobal::fps_real = 1.0 / (elapsedMs / 1000.0);

			fpsLastUpdate = QDateTime::currentDateTime();

			// Clean unused data
			VecType::CleanHeapData();
			Font::CleanUnused();
			Mesh<>::CleanBuffers();
			StringType::GetCurrentQThreadData()->mainTable.Clean();

			// Reload shader when debugging
			Shader::CheckReload();
		}

		// Delete finished sounds
		SoundInstance::CleanSounds();

		// Loading throughput is independent of the normal frame limit
		if (!headless && load_active())
		{
			int delay = 0;
			if (!loadMore)
				delay = 33;
			
			stepTimer.start(delay, Qt::PreciseTimer, this);
			
			return;
		}

		// Wait only for the remaining frame budget, preserving fractional milliseconds
		auto stepNow = std::chrono::steady_clock::now();
		auto stepBudget = std::chrono::duration<double>(1.0 / std::max(IntType(1), targetFps));
		stepDeadline += std::chrono::duration_cast<std::chrono::steady_clock::duration>(stepBudget);
		if (stepDeadline < stepNow)
			stepDeadline = stepNow; // Do not accumulate catch-up frames after a slow frame or dialog
		
		auto stepDelay = std::chrono::ceil<std::chrono::milliseconds>(stepDeadline - stepNow);
		stepTimer.start(int(stepDelay.count()), Qt::PreciseTimer, this);
	}

	IntType AppHandler::GetMsec() const
	{
		return QDateTime::currentDateTime().toMSecsSinceEpoch() - startTime;
	}

	int AppHandler::ExecDialog(QDialog* dialog)
	{
		if (headless)
		{
			WARNING("Modal dialog requested while headless");
			delete dialog;
			return QDialog::Rejected;
		}

		GFX->SubmitBatch();

		// Clear keys
		pressedKeys.clear();
		for (IntType key : keyStateMap.keys())
			keyStateMap[key] = {};
		
		blocked = true;

		int res = dialog->exec();

		GFX->StartOffScreenRender();

		return res;
	}

	IntType AppHandler::GetKeyCode(const QKeyEvent* event) const
	{
		const int key = event->key();
		if (event->modifiers() & Qt::KeypadModifier)
		{
			const IntType keypadKey = keyMap.value(key | int(Qt::KeypadModifier));
			if (keypadKey)
				return keypadKey;
		}

		if ((key >= Qt::Key_A && key <= Qt::Key_Z) || (key >= Qt::Key_0 && key <= Qt::Key_9))
			return key;

		const IntType mapped = keyMap.value(key);
		const bool printable = (key > Qt::Key_Space && key <= 0x10ffff);

	#if OS_WINDOWS
		// Preserve the base key for shifted symbols and non-Latin layouts
		const bool shifted = printable && (event->modifiers() & Qt::ShiftModifier);
		if ((shifted || (!mapped && key > 255)) && event->nativeVirtualKey() > 1)
			return event->nativeVirtualKey();
	#endif

		if (mapped)
			return mapped;

		// Keep other printable characters outside the virtual key range
		if (printable)
			return 256 + key;

		return vk_nokey;
	}

	void AppHandler::SetKeyDown(QKeyEvent* event, BoolType down)
	{
		IntType key, left = vk_nokey, right = vk_nokey;
		switch (event->key())
		{
			case Qt::Key_Alt:	  key = vk_alt;	    left = vk_lalt;	    right = vk_ralt;	 break;
			case Qt::Key_Control: key = vk_control; left = vk_lcontrol; right = vk_rcontrol; break;
			case Qt::Key_Shift:	  key = vk_shift;	left = vk_lshift;	right = vk_rshift;   break;

			default:
			{
			#if OS_MAC
				// Cocoa reports zero for both A and some modifiers, so handle those by Qt key
				const quint32 physicalKey = event->nativeVirtualKey();
			#else
				const quint32 physicalKey = event->nativeScanCode();
			#endif

				// A modifier change can send another press for a key that's still held
				if (down && physicalKey && pressedKeys.contains(physicalKey))
					return;

				// Release the original key even if Shift was released first
				key = (!down && physicalKey) ? pressedKeys.take(physicalKey) : GetKeyCode(event);
				if (key == vk_nokey)
					return;

				if (down && physicalKey)
					pressedKeys.insert(physicalKey, key);

				break;
			}
		}

		// Keep the modifier active until both sides are released
		if (left != vk_nokey)
		{
			bool leftDown = down, rightDown = false;
		#if OS_WINDOWS
			if (event->nativeScanCode())
			{
				leftDown = keyboard_check_direct(left);
				rightDown = keyboard_check_direct(right);
			}
		#elif OS_MAC
			// Cocoa reports Command as Qt Control and may omit the modifier's key code
			quint32 leftMask, rightMask;
			switch (key)
			{
				case vk_shift:	 leftMask = NX_DEVICELSHIFTKEYMASK; rightMask = NX_DEVICERSHIFTKEYMASK; break;
				case vk_control: leftMask = NX_DEVICELCMDKEYMASK;   rightMask = NX_DEVICERCMDKEYMASK;   break;
				default:		 leftMask = NX_DEVICELALTKEYMASK;   rightMask = NX_DEVICERALTKEYMASK;   break;
			}

			const quint32 flags = event->nativeModifiers();
			if (flags & (leftMask | rightMask))
			{
				leftDown = (flags & leftMask) != 0;
				rightDown = (flags & rightMask) != 0;
			}
		#else
			// XKB identifies the modifier side by its keysym
			const quint32 sym = event->nativeVirtualKey();
			if (sym == XK_Shift_R || sym == XK_Control_R || sym == XK_Alt_R)
			{
				leftDown = keyStateMap[left].down;
				rightDown = down;
			}
			else
				rightDown = keyStateMap[right].down;
		#endif

			keyStateMap[left].SetDown(leftDown);
			keyStateMap[right].SetDown(rightDown);
			keyStateMap[key].SetDown(leftDown || rightDown);
		}
		else
			keyStateMap[key].SetDown(down);

		// Set last key
		if (down)
			gmlGlobal::keyboard_lastkey = key;

		// Update vk_nokey/vk_anykey down state
		keyStateMap[vk_nokey].down = true;
		keyStateMap[vk_anykey].down = false;

		QHashIterator<IntType, KeyState> it(keyStateMap);
		while (it.hasNext())
		{
			it.next();
			if (it.key() == vk_nokey || !it.value().down)
				continue;
			
			keyStateMap[vk_nokey].down = false;
			keyStateMap[vk_anykey].down = true;
			
			break;
		}

	#if DEBUG_MODE && 0
		DEBUG(QString(down ? "KeyPress" : "KeyRelease") + " key=" + NumStr(event->key()) + ", nativeVirtualKey=" + NumStr(event->nativeVirtualKey()) + ", nativeScanCode=" + NumStr(event->nativeScanCode()) + " => " + NumStr(key));
	#endif
	}

	void AppHandler::KeyState::SetDown(BoolType down)
	{
		if (down && !this->down)
			pressed = true;

		if (!down && this->down)
			released = true;
		
		this->down = down;

		if (pressed)
		{
			App->keyStateMap[vk_nokey].pressed = false;
			App->keyStateMap[vk_anykey].pressed = true;
		}

		if (released)
		{
			App->keyStateMap[vk_nokey].released = false;
			App->keyStateMap[vk_anykey].released = true;
		}
	}

	void AppHandler::HttpProgress(const HttpRequest& request, IntType received, IntType total)
	{
		GFX->StartOffScreenRender();
		
		Map& asyncMap = DsMap(gmlGlobal::async_load);
		asyncMap["id"] = request.id;
		asyncMap["status"] = 1;
		asyncMap["sizeDownloaded"] = received;
		asyncMap["contentLength"] = total;
		
		app_event_http(ScopeAny(global::_app->id));
	}

	void AppHandler::HttpResponse(const HttpRequest& request)
	{
		GFX->StartOffScreenRender();
		
		Map& asyncMap = DsMap(gmlGlobal::async_load);
		asyncMap["id"] = request.id;
		asyncMap["http_status"] = request.data->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
		
		if (request.data->error())
		{
			asyncMap["status"] = -1;
			WARNING("Error fetching " + request.url + ":\n" + request.data->errorString());
		}
		else
		{
			asyncMap["status"] = 0;
			asyncMap["result"] = QString(request.data->readAll());
		}

		app_event_http(ScopeAny(global::_app->id));
	}
}
