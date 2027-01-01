/// @desc Frames an object in the work camera.

function action_view_object(view = null, target = null)
{
	if (view = null)
	{
		view = view_main
		if (view_main.surface_camera_last != view_camera_work && view_second.show)
			view = view_second
	}
	if (target = null)
		target = tl_edit

	if (target = null || !instance_exists(target) || !target.value_type[e_value_type.TRANSFORM_POS] ||
		view.surface_camera_last != view_camera_work || view.surface_width <= 0 || view.surface_height <= 0)
		return 0

	tl_focus = target
	cam_work_angle_xy = cam_work_angle_look_xy
	cam_work_angle_z = -cam_work_angle_look_z
	cam_work_angle_goal_xy = cam_work_angle_xy
	cam_work_angle_goal_z = cam_work_angle_z
	cam_work_angle_goal_look_xy = cam_work_angle_look_xy
	cam_work_angle_goal_look_z = cam_work_angle_look_z

	var bounds = null;
	with (target)
		bounds = tl_get_bounds(true)

	if (bounds != null)
	{
		cam_work_focus = vec3_mul(vec3_add(bounds[0], bounds[1]), 0.5)

		// Project the bounds onto the view axes
		var halfsize, viewmat, fovtan, aspect;
		halfsize = vec3_mul(vec3_sub(bounds[1], bounds[0]), 0.5)
		viewmat = array_copy_1d(view.surface_view_matrix)
		for (var i = 0; i < 12; i++)
			viewmat[@i] = abs(viewmat[@i])

		halfsize = vec3_mul_matrix(halfsize, viewmat)
		fovtan = tan(degtorad(45 * 0.5))
		aspect = view.surface_width / view.surface_height

		// Fit width and height while keeping the nearest face in view
		cam_work_zoom_goal = (halfsize[Z] + max(halfsize[X] / (fovtan * aspect), halfsize[Y] / fovtan, clip_near)) * 1.25
	}
	else
		cam_work_focus = target.world_pos

	cam_work_zoom_goal = max(block_size, cam_work_zoom_goal)
	cam_work_focus_last = point3D_copy(cam_work_focus)
	
	camera_work_set_from()
	
	cam_work_jump = true
}
