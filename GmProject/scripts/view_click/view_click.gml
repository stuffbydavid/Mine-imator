/// @arg view
/// @arg camera
/// @arg [ctrl]

function view_click(view, cam, ctrl = false)
{
	var surf = surface_create(content_width, content_height);
	
	// Create selection meshes for paths without a shape
	with (obj_timeline)
		if (type = e_tl_type.PATH && path_shape = "none" && path_select_vbuffer = null && array_length(path_table) > 1)
			path_select_vbuffer = vbuffer_create_path(id, true)
	
	render_camera = cam
	render_ratio = content_width / content_height
	cam_from = point3D_copy(view.surface_cam_from)
	cam_to = point3D_copy(view.surface_cam_to)
	cam_up = point3D_copy(view.surface_cam_up)
	cam_fov = view.surface_cam_fov
	cam_near = view.surface_cam_near
	cam_far_prev = view.surface_cam_far

	var alphahash, hashforce, aamatrix;
	alphahash = render_alpha_hash
	hashforce = render_alpha_hash_force
	aamatrix = aa_matrix
	render_alpha_hash = false
	render_alpha_hash_force = true
	aa_matrix = MAT_IDENTITY
	
	surface_set_target(surf)
	{
		draw_clear(c_black)
		render_world_start()
		render_world(e_render_mode.CLICK)
		render_world_done()
	}
	surface_reset_target()
	
	render_alpha_hash = alphahash
	render_alpha_hash_force = hashforce
	aa_matrix = aamatrix
	
	camera_apply(cam_window)
	
	var tl = surface_getpixel(surf, mouse_x - content_x, mouse_y - content_y);
	
	if (tl > 0 && instance_exists(tl))
	{
		// Prefer a model root until it or one of its parts is selected
		if (!ctrl && !keyboard_check(vk_control))
		{
			if (tl.type = e_tl_type.MODEL_PART && tl.part_of != null)
			{
				var root, partselected;
				root = tl.part_of
				partselected = root.selected

				if (!partselected)
				{
					for (var p = 0; p < ds_list_size(root.part_list); p++)
					{
						if (root.part_list[|p].selected)
						{
							partselected = true
							break
						}
					}
				}

				if (!partselected)
					tl = root
			}
			else if (tl.type = e_tl_type.BLOCK)
			{
				// Prefer the structure until it or one of its blocks is selected
				var structure = tl.parent;
				while (structure != null && structure != app && !type_is_structure(structure.type))
					structure = structure.parent

				if (structure != null && structure != app && !structure.lock && !structure.selected)
				{
					var blockselected = false;
					for (var s = 0; s < ds_list_size(structure.tree_list); s++)
					{
						var sibling = structure.tree_list[|s];
						if (sibling.type = e_tl_type.BLOCK && sibling.selected)
						{
							blockselected = true
							break
						}
					}

					if (!blockselected)
						tl = structure
				}
			}
			else if (!tl_edit)
			{
				while (tl.parent != app && !tl.parent.lock && tl_update_list_filter(tl.parent))
					tl = tl.parent
			}
		}
		
		// Select
		action_tl_select(tl)
		
		// Jump in list
		if (setting_timeline_select_jump)
			tl_jump(tl)
	}
	else
		if (tl_edit_amount > 0 && !keyboard_check(vk_shift))
			action_tl_deselect_all()
	
	surface_free(surf)
}
