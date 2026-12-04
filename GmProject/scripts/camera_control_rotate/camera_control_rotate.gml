/// @arg camera
/// @arg lockx
/// @arg locky
/// @arg [lockmouse]

function camera_control_rotate(cam, lockx, locky, lockmouse = true)
{
	var mx, my;
	mx = -((display_mouse_get_x() - lockx) / 4)
	my = ((display_mouse_get_y() - locky) / 4)
	if (lockmouse)
		display_mouse_set(lockx, locky)
	
	if (!cam)
	{
		cam_work_angle_xy += mx
		cam_work_angle_z += my
		cam_work_angle_z = clamp(cam_work_angle_z, -pitch_limit, pitch_limit)
		
		cam_work_angle_look_xy += mx
		cam_work_angle_look_z -= my
		cam_work_angle_look_z = clamp(cam_work_angle_look_z, -pitch_limit, pitch_limit)
		
		cam_work_angle_goal_xy = cam_work_angle_xy
		cam_work_angle_goal_z = cam_work_angle_z
		cam_work_angle_goal_look_xy = cam_work_angle_look_xy
		cam_work_angle_goal_look_z = cam_work_angle_look_z
		
		camera_work_set_from()
		
		if (keybinds[e_keybind.CAM_RESET].pressed)
			camera_work_reset()
	}
	else
	{
		if (mx = 0 && my = 0)
			return 0

		tl_value_set_start(camera_control_rotate, true, false)
		tl_value_set(e_value.CAM_ROTATE_ANGLE_XY, mx, true)
		tl_value_set(e_value.CAM_ROTATE_ANGLE_Z, my, true)
		
		if (frame_editor.camera.look_at_rotate)
		{
			tl_value_set(e_value.ROT_Z, cam.value[e_value.CAM_ROTATE_ANGLE_XY], false)
			tl_value_set(e_value.ROT_X, cam.value[e_value.CAM_ROTATE_ANGLE_Z], false)
		}
		
		tl_value_set_done()
	}
}
