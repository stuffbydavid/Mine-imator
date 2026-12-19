#include "Generated/GmlFunc.hpp"

#include "AppHandler.hpp"
#include "AppWindow.hpp"

#if OS_WINDOWS
#include <windows.h>
#endif

namespace CppProject
{
	BoolType keyboard_check_direct(IntType key)
	{
	#if OS_WINDOWS
		// Qt can combine presses of the left and right modifier into one event
		if (key == vk_ralt || key == vk_lalt ||
			key == vk_rcontrol || key == vk_lcontrol ||
			key == vk_rshift || key == vk_lshift)
			return (GetKeyState(static_cast<int>(key)) & 0x8000) != 0;
	#endif
		
		return App->keyStateMap[key].down;
	}

	BoolType keyboard_check_pressed(IntType key)
	{
		return (App->keyStateMap[key].pressed);
	}

	BoolType keyboard_check_released(IntType key)
	{
		return App->keyStateMap[key].released;
	}

	BoolType keyboard_check(IntType key)
	{
		return App->keyStateMap[key].down;
	}

	void keyboard_clear(IntType key)
	{
		App->keyStateMap[key] = { false, false, false };
	}

	BoolType mouse_check_button(IntType button)
	{
		return AppWin && AppWin->mouseDown[button];
	}

	BoolType mouse_clear(IntType button)
	{
		if (AppWin)
			AppWin->mouseDown[button] = false;
		
		return false;
	}

	BoolType mouse_wheel_down()
	{
		return AppWin && AppWin->mouseWheel < 0;
	}

	BoolType mouse_wheel_up()
	{
		return AppWin && AppWin->mouseWheel > 0;
	}
}
