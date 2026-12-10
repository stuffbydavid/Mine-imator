/// @arg view
/// @arg camera
/// @arg [buildedit]

function view_update_surface(view, cam, buildedit = false)
{
	//debug("view_update_surface", view, cam)
	
	view.update = false
	view.update_gizmos = true
	
	render_view_current = view

	app_update_cameras(view.renderer, false)

	var fogshow = env_fog_show;
	env_fog_show = (env_fog_show && view.fog)
	
	// Render
	renderer_current = view.renderer
	render_lights = (view.renderer != e_renderer.QUICK || setting_quick_mode_shading)
	render_particles = view.particles
	render_effects = (view = view_second && view.effects)
	render_background = !view.transparent_background
	render_watermark = false
	
	render_start(view.surface, cam, view, content_width, content_height)
	
	if (view.renderer = e_renderer.REALISTIC || view.renderer = e_renderer.STANDARD)
		render_high()
	else
		render_low()

	if (view = view_main && tl_focus != null && instance_exists(tl_focus))
	{
		tl_focus.world_pos_2d = view_shape_project(tl_focus.world_pos)
		cam_work_focus_2d_error = (point3D_project_error || tl_focus.world_pos_2d[X] < 0 || tl_focus.world_pos_2d[Y] < 0 || tl_focus.world_pos_2d[X] >= content_width || tl_focus.world_pos_2d[Y] >= content_height)
	}
	
	// Selected objects
	if (view.gizmos && !place_build && !place_selection)
	{
		var cameraonly = (tl_edit_amount = 1 && tl_edit != null && tl_edit.type = e_tl_type.CAMERA &&
			ds_list_size(tl_edit.tree_list) = 0);
		if (tl_edit_amount > 0 && !cameraonly)
			view.surface_select = render_select_outline(e_render_mode.SELECT, view.surface_select)
		
		if (!view.transparent_background && surface_exists(render_target))
		{
			surface_set_target(render_target)
			{
				gpu_set_blendmode_ext(bm_src_color, bm_one)
				draw_box(0, 0, render_width, render_height, false, c_black, 1)
				gpu_set_blendmode(bm_normal)
			}
			surface_reset_target()
		}
	}

	// Placed objects
	var showplace;
	if (place_build)
		showplace = (content_mouseon || (build_structure != null && instance_exists(build_structure)))
	else
		showplace = (place_tl != null && (place_selection || content_mouseon || place_content_mouseon = null || place_content_mouseon = "timeline"))
	
	if (showplace)
	{
		// Highlight target parent while placing
		if (place_target_tl_root != null && instance_exists(place_target_tl_root))
		{
			// Hide large scenery highlighting when camera is within bounds
			var bounds, inside;
			bounds = null
			
			with (place_target_tl_root)
			{
				if (type = e_tl_type.SCENERY && temp != null)
				{
					var res = temp.scenery;
					if (res != null && res.ready &&
						res.scenery_size[X] > scenery_large_threshold * 0.5 &&
						res.scenery_size[Y] > scenery_large_threshold * 0.5)
						bounds = tl_get_bounds()
				}
			}
			
			inside = (bounds != null)
			if (inside)
			{
				var minpos, maxpos;
				minpos = bounds[0]
				maxpos = bounds[1]
				for (var a = X; a <= Z; a++)
					if (cam_from[a] < minpos[a] || cam_from[a] > maxpos[a])
						inside = false
			}

			if (!inside)
				view.surface_select = render_select_outline(e_render_mode.PLACE_PARENT, view.surface_select)
		}
			
		// Highlight selection
		if (!place_build)
			view.surface_select = render_select_outline(e_render_mode.PLACE_SELECT, view.surface_select)
	}
	
	view.surface = render_done()
	env_fog_show = fogshow
	
	// Save the view state
	view.surface_cam_from = point3D_copy(cam_from)
	view.surface_cam_to = point3D_copy(cam_to)
	view.surface_cam_up = point3D_copy(cam_up)
	view.surface_cam_fov = cam_fov
	view.surface_cam_near = cam_near
	view.surface_cam_far = cam_far
	view.surface_cam_work_from = point3D_copy(cam_work_from)
	view.surface_cam_work_angle = vec3(cam_work_angle_look_xy, cam_work_angle_look_z, cam_work_roll)
	
	view.surface_proj_matrix = array_copy_1d(proj_matrix)
	view.surface_view_matrix = array_copy_1d(view_matrix)
	view.surface_view_proj_matrix = array_copy_1d(view_proj_matrix)
	view.surface_proj_matrix_inverse = matrix_inverse_ext(view.surface_proj_matrix)
	view.surface_view_matrix_inverse = matrix_inverse_ext(view.surface_view_matrix)
	
	view.surface_width = content_width
	view.surface_height = content_height
	view.surface_renderer = view.renderer
	view.surface_camera_last = cam
	view.surface_particles = view.particles
	view.surface_fog_enabled = view.fog
	view.surface_effects = view.effects
	view.surface_gizmos_enabled = view.gizmos
	view.surface_transparent_background = view.transparent_background
	
	// Keep accumulating Realistic samples until the image is finished
	if (view.renderer = e_renderer.REALISTIC && !render_samples_done)
		view_changed(view)
	
	render_background = true
	render_lights = true
	render_particles = true
	
	if (buildedit)
	{
		// Pick the edited scene before drawing its new wireframe
		view_place(view)
		
		app_place_update()
		
		if (view.update)
		{
			render_samples = -1
			view_update_surface(view, cam)
		}
	}
}
