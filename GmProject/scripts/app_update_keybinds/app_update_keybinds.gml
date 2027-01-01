function app_update_keybinds()
{
	// Consume Alt+Enter before other shortcuts and textboxes handle Enter
	if (keyboard_check_pressed(vk_enter) && keyboard_check(vk_alt) && !keyboard_check(vk_control) &&
		!keyboard_check(vk_shift) && platform_get() = e_platform.WINDOWS && window_has_focus())
	{
		keyboard_clear(vk_enter)
		window_toggle_fullscreen()
	}

	var navclear = false;
	
	for (var i = 0; i < e_keybind.amount; i++)
	{
		var obj, check;
		obj = keybinds[i]
		
		check = keybind_check(obj, "keyboard_check")
		
		obj.released = false
		
		if (obj.active)
			obj.released = keybind_check(obj, "keyboard_check_released")
		
		obj.pressed = keybind_check(obj, "keyboard_check_pressed")
		obj.active = check
		
		if (obj.pressed && obj.navigation && string_contains(window_busy, "camera"))
			navclear = true
	}
	
	if (navclear)
	{
		for (var i = 0; i < e_keybind.amount; i++)
		{
			var obj = keybinds[i];
		
			if (!obj.navigation)
			{
				obj.pressed = false
				obj.active = false
			}
		}
	}
}
