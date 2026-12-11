/// @arg camera
/// @arg lockx
/// @arg locky
/// @arg [lockmouse]

function camera_control_move(cam, lockx, locky, lockmouse = true)
{
	var movespeed, mx, my, elapsed, ascend, descend, fast, slow;
	movespeed = 3
	ascend = keybinds[e_keybind.CAM_ASCEND].active
	descend = keybinds[e_keybind.CAM_DESCEND].active
	fast = keybinds[e_keybind.CAM_FAST].active
	slow = keybinds[e_keybind.CAM_SLOW].active

	if (build_first_person)
	{
		movespeed *= setting_first_person_move_speed

		if (setting_first_person_minecraft_keybinds)
		{
			ascend = keyboard_check(vk_space)
			descend = keyboard_check(vk_shift)

			// Keep fast travel enabled until horizontal movement stops
			var moving = (keybinds[e_keybind.CAM_FORWARD].active || keybinds[e_keybind.CAM_BACK].active ||
				keybinds[e_keybind.CAM_LEFT].active || keybinds[e_keybind.CAM_RIGHT].active);
			
			if (!moving)
				build_first_person_fast = false
			else if (keyboard_check(vk_control))
				build_first_person_fast = true

			fast = build_first_person_fast
			slow = false
		}
	}

	elapsed = delta_time / (1000000 / 60)
	mx = -((display_mouse_get_x() - lockx) / 8) * setting_look_sensitivity
	my = -((display_mouse_get_y() - locky) / 8) * setting_look_sensitivity
	
	if (lockmouse)
		display_mouse_set(lockx, locky)
	
	cam_work_moving = false
	
	if (!cam)
	{
		var move, spd, spdm, xd, yd, zd;
		
		cam_work_angle_look_xy += mx
		cam_work_angle_look_z += my
		cam_work_angle_look_z = clamp(cam_work_angle_look_z, -pitch_limit, pitch_limit)
		
		if (!cam_work_focus_tl && (mx != 0 || my != 0))
		{
			camera_work_set_focus()
			camera_work_set_angle()
		}
		
		// Move
		move = movespeed * setting_move_speed * setting_move_speed_scroll * elapsed
		spd = (keybinds[e_keybind.CAM_FORWARD].active - keybinds[e_keybind.CAM_BACK].active) * move
		spdm = 1
		if (fast)
			spdm = setting_fast_modifier
		if (slow)
			spdm = setting_slow_modifier
		
		xd = 0
		yd = 0
		
		cam_work_moving = (spd != 0)
		
		if (keybinds[e_keybind.CAM_RIGHT].active)
		{
			cam_work_moving = true
			xd += -sin(degtorad(cam_work_angle_look_xy)) * move
			yd += -cos(degtorad(cam_work_angle_look_xy)) * move
		}
		
		if (keybinds[e_keybind.CAM_LEFT].active)
		{
			cam_work_moving = true
			xd += sin(degtorad(cam_work_angle_look_xy)) * move
			yd += cos(degtorad(cam_work_angle_look_xy)) * move
		}
		
		xd += -lengthdir_x(spd, cam_work_angle_look_xy)
		yd += -lengthdir_y(spd, cam_work_angle_look_xy)
		zd = (ascend - descend) * move
		zd += (dsin(cam_work_angle_look_z)) * (keybinds[e_keybind.CAM_FORWARD].active - keybinds[e_keybind.CAM_BACK].active) * move
		
		cam_work_from[X] += xd * spdm
		cam_work_from[Y] += yd * spdm
		cam_work_from[Z] += zd * spdm
		
		if (!cam_work_focus_tl)
		{
			cam_work_focus[X] += xd * spdm
			cam_work_focus[Y] += yd * spdm
			cam_work_focus[Z] += zd * spdm
		}
		
		// Reset
		if (keybinds[e_keybind.CAM_RESET].pressed)
			camera_work_reset()
		
		if (xd != 0 || yd != 0 || zd != 0 || mx != 0 || my != 0)
			camera_work_set_angle()
	}
	else
	{
		var move, roll, spd, spdm, xd, yd, zd;
		
		// Move
		move = movespeed * setting_move_speed * setting_move_speed_scroll * elapsed
		spd = (keybinds[e_keybind.CAM_FORWARD].active - keybinds[e_keybind.CAM_BACK].active) * move
		spdm = 1
		if (fast)
			spdm = setting_fast_modifier
		if (slow)
			spdm = setting_slow_modifier
		
		xd = 0
		yd = 0
		
		cam_work_moving = (spd != 0)
		
		if (keybinds[e_keybind.CAM_RIGHT].active)
		{
			cam_work_moving = true
			xd += -sin(degtorad(cam.value[e_value.ROT_Z] + 90)) * move
			yd += -cos(degtorad(cam.value[e_value.ROT_Z] + 90)) * move
		}
		
		if (keybinds[e_keybind.CAM_LEFT].active)
		{
			cam_work_moving = true
			xd += sin(degtorad(cam.value[e_value.ROT_Z] + 90)) * move
			yd += cos(degtorad(cam.value[e_value.ROT_Z] + 90)) * move
		}
		
		xd += -lengthdir_x(spd, cam.value[e_value.ROT_Z] + 90)
		yd += -lengthdir_y(spd, cam.value[e_value.ROT_Z] + 90)
		zd = (ascend - descend) * move
		zd += (-dsin(cam.value[e_value.ROT_X])) * (keybinds[e_keybind.CAM_FORWARD].active - keybinds[e_keybind.CAM_BACK].active) * move
		
		// Roll
		var resetroll = keybinds[e_keybind.CAM_ROLL_RESET].active;
		roll = (keybinds[e_keybind.CAM_ROLL_FORWARD].active - keybinds[e_keybind.CAM_ROLL_BACK].active) * 4 * spdm * elapsed
		if (xd = 0 && yd = 0 && zd = 0 && mx = 0 && my = 0 && roll = 0 && !resetroll)
			return 0
		
		// Set
		tl_value_set_start(camera_control_move, true, false)
		tl_value_set(e_value.POS_X, xd * spdm, true)
		tl_value_set(e_value.POS_Y, yd * spdm, true)
		tl_value_set(e_value.POS_Z, zd * spdm, true)
		tl_value_set(e_value.ROT_X, -my, true)
		tl_value_set(e_value.ROT_Y, roll, true)
		tl_value_set(e_value.ROT_Z, mx, true)
		
		if (resetroll)
			tl_value_set(e_value.ROT_Y, 0, false)
		
		tl_value_set_done()
	}
}
