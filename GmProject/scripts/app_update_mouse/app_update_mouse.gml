function app_update_mouse()
{
	window_set_cursor(mouse_cursor)
	
	mouse_cursor = cr_default
	mouse_previous_x = mouse_current_x
	mouse_previous_y = mouse_current_y
	mouse_current_x = mouse_x
	mouse_current_y = mouse_y
	mouse_dx = mouse_x - mouse_previous_x
	mouse_dy = mouse_y - mouse_previous_y
	mouse_left_pressed = (!mouse_left && mouse_check_button(mb_left))
	mouse_left_released = (mouse_left && !mouse_check_button(mb_left))
	mouse_left = mouse_check_button(mb_left)
	mouse_right_pressed = (!mouse_right && mouse_check_button(mb_right))
	mouse_right_released = (mouse_right && !mouse_check_button(mb_right))
	mouse_right = mouse_check_button(mb_right)
	mouse_middle_pressed = (!mouse_middle && mouse_check_button(mb_middle))
	mouse_middle_released = (mouse_middle && !mouse_check_button(mb_middle))
	mouse_middle = mouse_check_button(mb_middle)
	mouse_wheel = mouse_wheel_down() - mouse_wheel_up()
	mouse_wheel_dx = mouse_wheel_delta_x()
	mouse_wheel_dy = mouse_wheel_delta_y()
	
	// Main wheel axis
	mouse_wheel_d = (mouse_wheel_dy != 0 ? mouse_wheel_dy : mouse_wheel_dx)
	
	// Accumulate whole wheel steps
	var mods = keyboard_check(vk_shift) * 4 + keyboard_check(vk_alt) * 2 + keyboard_check(vk_control);
	if (mods != mouse_wheel_step_mods)
	{
		mouse_wheel_step_acc = 0
		mouse_wheel_step_mods = mods
	}
	
	if (mouse_wheel_d != 0)
	{
		if (sign(mouse_wheel_d) != sign(mouse_wheel_step_acc) || mouse_wheel_step_timer > 500)
			mouse_wheel_step_acc = 0
		
		mouse_wheel_step_acc += mouse_wheel_d
		mouse_wheel_step_timer = 0
	}
	else
		mouse_wheel_step_timer += (1/max(1, fps)) * 1000
	
	mouse_wheel_step = sign(mouse_wheel_step_acc) * floor(abs(mouse_wheel_step_acc) + 0.001)
	mouse_wheel_step_acc -= mouse_wheel_step
	
	if (mouse_left_pressed || mouse_right_pressed)
	{
		mouse_click_x = mouse_x
		mouse_click_y = mouse_y
	}
	else if (mouse_left || mouse_right)
		mouse_move = max(abs(mouse_x - mouse_click_x), abs(mouse_y - mouse_click_y))
	else
		mouse_move = 0
	
	if (mouse_previous_x != mouse_x || mouse_previous_y != mouse_y)
		mouse_still = 0
	else
		mouse_still++
	
	if (mouse_left_released || mouse_right_released)
	{
		mouse_wrap_x = 0
		mouse_wrap_y = 0
	}
	
	window_scroll_focus_prev = window_scroll_focus
	window_scroll_focus = ""
	
	#region Double click
	
	if (mouse_still = 0)
	{
		mouse_click_count = 0
		mouse_click_timer = 0
	}
	
	if (mouse_click_count = 1)
	{
		mouse_click_timer += (1/max(1, fps)) * 1000
		
		if (mouse_click_timer < 500 && mouse_left_pressed)
			mouse_click_count++
		
		if (mouse_click_timer >= 500)
		{
			mouse_click_count = 0
			mouse_click_timer = 0
		}
	}
	
	if (mouse_click_count >= 2 && mouse_left_pressed)
		mouse_left_double_pressed = true
	else
		mouse_left_double_pressed = false
	
	if (mouse_click_count >= 2 && mouse_left_released)
	{
		mouse_click_count = 0
		mouse_click_timer = 0
	}
	
	if (mouse_left_pressed && mouse_click_count = 0)
		mouse_click_count++
	
	#endregion
}
