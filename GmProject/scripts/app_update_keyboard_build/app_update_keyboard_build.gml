/// @desc Handles build shortcuts and returns whether further shortcuts should be skipped.

function app_update_keyboard_build()
{
	if (!place_build)
		return false

	if (build_drag_update())
		return true

	// Build list and hotbar shortcuts
	if (!textbox_isediting && window_state = "" && window_busy = place_busy &&
		!popup_mouseon && !context_menu_mouseon && popup_ani_type = "" && window_has_focus())
	{
		var slots, first;
		slots = array_length(build_hotbar_current.blocks)
		first = floor(round(view_main.hotbar_offset) / 68)

		if (keyboard_check(vk_control) && !keyboard_check(vk_shift) && !keyboard_check(vk_alt))
		{
			var lists = block_build_lists;
			for (var i = 0; i <= array_length(lists); i++)
			{
				if (keyboard_check_pressed(ord("1") + i) || keyboard_check_pressed(vk_numpad1 + i))
				{
					if (i < array_length(lists))
						action_build_list(lists[i])
					else
						action_build_list("all")
					
					return true
				}
			}
		}

		if (!keyboard_check(vk_control) && !keyboard_check(vk_shift) && !keyboard_check(vk_alt))
		{
			var dir = (keyboard_check_pressed(vk_down) - keyboard_check_pressed(vk_up));
			if (dir != 0)
			{
				action_build_hotbar_scroll(dir)
				return true
			}

			for (var i = 0; i < 10; i++)
			{
				var digit = (i + 1) mod 10;
				if (keyboard_check_pressed(ord("0") + digit) || keyboard_check_pressed(vk_numpad0 + digit))
				{
					if (keyboard_check(ord("C")))
					{
						if (i < 9)
							action_build_hotbar_save(i)
					}
					else if (keyboard_check(ord("X")))
					{
						if (i < 9 && i < ds_list_size(build_hotbars.list.list))
						{
							action_build_hotbars_list(build_hotbars.list.list[|i])
							sortlist_view(build_hotbars.list, build_hotbar_current, false)
							window_focus = string(view_main)
						}
					}
					else if (first + i < slots)
						action_build_hotbar_select(first + i)
					
					return true
				}
			}
		}

		if (mouse_wheel != 0 && !menu_button_mouseon)
		{
			// Wait for a whole step
			var wheelused = true;
			if (keyboard_check(vk_control))
			{
				if (mouse_wheel_step != 0)
					action_build_scroll()
			}
			else if (keyboard_check(vk_alt))
			{
				if (mouse_wheel_step != 0)
					action_build_state_scroll(sign(mouse_wheel_step))
			}
			else if (build_first_person || view_main.hotbar_mouseon)
			{
				if (slots > 0 && mouse_wheel_step != 0)
					action_build_hotbar_select(mod_fix(build_hotbar_slot + sign(mouse_wheel_step), slots))
			}
			else
				wheelused = false
			
			// Consume wheel
			if (wheelused)
			{
				mouse_wheel = 0
				mouse_wheel_dx = 0
				mouse_wheel_dy = 0
				mouse_wheel_d = 0
				mouse_wheel_step = 0
			}
		}
	}

	// First-person build shortcuts
	if (build_first_person)
	{
		if (keyboard_check_pressed(ord("T")) && !cam_work_moving)
		{
			action_build_search()
			return true
		}
		
		if (keybinds[e_keybind.BUILD_TOOL].pressed)
		{
			action_toolbar_build_mode()
			return true
		}
		
		if (keybinds[e_keybind.UNDO].pressed)
			action_toolbar_undo()
		
		if (keybinds[e_keybind.REDO].pressed)
			action_toolbar_redo()
		
		if (keyboard_check_pressed(vk_escape) || keybinds[e_keybind.BUILD_FIRST_PERSON].pressed)
		{
			if (build_first_person_exit)
				action_toolbar_build_mode()
			else
				action_build_first_person(false)
			return true
		}
		
		return true
	}

	// Build mode shortcuts
	if (!textbox_isediting && window_busy = "")
	{
		if (keybinds[e_keybind.BUILD_FIRST_PERSON].pressed)
		{
			action_build_first_person(true)
			return true
		}

		if (keyboard_check_pressed(vk_escape) || keybinds[e_keybind.BUILD_TOOL].pressed)
		{
			action_toolbar_build_mode()
			return true
		}
		
		if (!keyboard_check(vk_control) && !keyboard_check(vk_alt))
		{
			if (keyboard_check_pressed(ord("S")))
			{
				action_build_structure(null, true)
				return true
			}
		
			if (keyboard_check_pressed(ord("T")))
			{
				action_build_search()
				return true
			}
		}
	}

	return false
}
