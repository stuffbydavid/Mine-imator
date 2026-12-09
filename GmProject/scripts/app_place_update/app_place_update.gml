function app_place_update()
{
	if (window_busy != place_busy)
		return 0
	
	// Placement mode
	if (!place_build)
	{
		// Stop placing (no view clicked)
		if (place_content_mouseon = null && mouse_left_released)
		{
			app_place_cancel()
			return 0
		}
	}
	
	// Build mode
	else
	{
		// Restore structure
		if (!view_main.mouseon && (!view_second.show || !view_second.mouseon))
		{
			action_build_structure(build_structure)
		
			place_target_tl = null
			place_view_pos = null
			place_block_pos = null
		}
	}
	
	if (place_view_pos = null)
		return 0

	// Modifiers allow free placement
	place_snap = (place_build || !(keyboard_check(vk_control) || keyboard_check(vk_shift)))
	
	// Update placed object or wireframe using the adjusted placement hit
	var oldpos, oldrot, oldtlroot, oldboxmat, oldboxrender;
	oldpos = place_pos != null ? point3D_copy(place_pos) : null
	oldrot = point3D_copy(place_rot)
	oldtlroot = place_target_tl_root
	oldboxmat = build_box_matrix
	oldboxrender = build_box_render

	place_target_tl = null
	place_target_tl_root = null
	place_block_pos = null
	
	place_pos = place_view_pos
	place_rot = vec3(0)
	if (place_selection)
		place_rot = point3D_copy(place_hobj.place_rot)
	
	build_box_render = null
		
	if (!place_view_air)
	{
		// Find target parent
		if (place_view_tl > 0 && instance_exists(place_view_tl))
		{
			place_target_tl = place_view_tl
			place_target_tl_root = place_view_tl
			
			// Retrieve containing model
			if (place_target_tl.type = e_tl_type.MODEL_PART && place_target_tl.part_of != null)
				place_target_tl_root = place_target_tl.part_of
					
			// Snap placement to the target's block grid
			if (place_snap)
				app_place_update_scenery()

			// Build placement
			if (place_build)
			{
				// Find parent actions
				var action = null;
				with (build_settings)
					action = tl_get_place_parent_action(app.place_target_tl)

				place_target_tl_root = null
					
				if (is_array(action) && array_length(action) > e_parent_action.TARGET)
				{
					var target = action[e_parent_action.TARGET];
					if (target != null && target != app)
					{
						// Assign new structure
						if (type_is_structure(target.type) && !build_structure_custom)
						{
							build_structure = target
							place_target_tl_root = target
						}
							
						// Assign model part
						else if (target.type = e_tl_type.MODEL_PART)
							place_target_tl_root = target
					}
				}
			}
		}
			
		// Ground placement
		else if (place_snap)
		{
			var rotpoint = point3D(block_half_size, block_half_size, 0);
			if (place_build)
			{
				if (build_type = e_tl_type.BLOCK)
					rotpoint = build_settings.rot_point
			}
			else if (place_tl.type = e_tl_type.BLOCK || place_tl.type = e_tl_type.SCENERY)
				rotpoint = place_block ? place_block_rot_point : place_tl.rot_point_render

			place_pos[X] = snap(place_pos[X] - rotpoint[X], block_size) + rotpoint[X]
			place_pos[Y] = snap(place_pos[Y] - rotpoint[Y], block_size) + rotpoint[Y]
			place_pos[Z] = 0
				
			if (place_build)
			{
				var boxpos = array_copy_1d(place_pos);
				boxpos[Z] -= block_half_size
				build_box_matrix = matrix_create(boxpos, vec3(0), vec3(1))
				build_box_render = build_box_top
			}
		}
	}
		
	var newparent, newparentindex, parentchanged, blockchanged, reparent;
	newparent = null
	newparentindex = -1
	blockchanged = false
	reparent = false
			
	// Placement mode
	if (!place_build)
	{
		// Adjust text/lights
		if (place_tl.type = e_tl_type.TEXT)
			app_place_update_text()
		else if (type_is_light(place_tl.type))
			place_pos[Z] += block_size
			
		// Find new parent 
		var action = null;
		if (place_target_tl != null)
			with (place_tl)
				action = tl_get_place_parent_action(app.place_target_tl)
			
		if (is_array(action) && array_length(action) > e_parent_action.TARGET)
			newparent = action[e_parent_action.TARGET]

		reparent = (place_tl.type = e_tl_type.ITEM || type_is_block(place_tl.type) ||
			(is_array(action) && array_length(action) > e_parent_action.SCA))

		if (!place_snap && newparent = null && reparent)
			newparent = app

		// Remove the frame's pivot before resolving the next placement state
		var framed;
		with (place_tl)
			framed = tl_get_framed()
		if (framed && (!is_array(action) || array_length(action) <= e_parent_action.ROT_POINT))
		{
			var save = null;
			if (place_selection)
				save = place_hobj.place_old_tl[0]
			
			with (place_tl)
			{
				if ((type = e_tl_type.BLOCK || type = e_tl_type.SPECIAL_BLOCK) &&
					app.place_block_source != null && app.place_block_data != null)
				{
					tl_apply_place_block(app.place_block_source, app.place_hobj, false)
					app.place_block_data = null
				}

				if (save != null)
				{
					rot_point_custom = save.rot_point_custom
					rot_point = point3D_copy(save.rot_point)
				}
				else
				{
					rot_point_custom = false

					if (has_temp)
						rot_point = point3D_copy(temp.rot_point)
					else
						temp_update_rot_point()
				}

				tl_update_rot_point()
			}
		}

		if (place_block)
			blockchanged = app_place_update_block(newparent)

		if (place_selection)
		{
			if (!reparent)
				newparent = place_tl_parent
			else if (newparent = null)
				newparent = (place_target_tl != null ? place_target_tl : app)
		}
			
		place_target_tl_root = (newparent != app ? newparent : null)
			
		// Ignore unchanged picks
		if (!blockchanged && oldpos != null && vec3_equals(oldpos, place_pos) && vec3_equals(oldrot, place_rot) && oldtlroot = place_target_tl_root)
		{
			place_view_pos = null
			return 0
		}
	}
	
	// Build mdoe
	else
	{
		// No object on cursor
		if (place_target_tl_root = null)
		{
			if (build_structure != null && !instance_exists(build_structure))
				build_structure = null
				
			// Return to chosen structure
			place_target_tl_root = build_structure
		}
	}
		
	// Mark new target parent
	if (oldtlroot != place_target_tl_root)
	{
		if (oldtlroot != null && instance_exists(oldtlroot))
			with (oldtlroot)
				tl_mark_place_target(false)
			
		if (place_target_tl_root != null)
			with (place_target_tl_root)
				tl_mark_place_target(true)
	}
		
	if (place_build)
	{
		if (oldboxrender != build_box_render || (build_box_render != null && !matrix_equals(oldboxmat, build_box_matrix)))
		{
			render_samples = -1
			if (oldtlroot = place_target_tl_root)
				view_changed(build_first_person ? view_main : null)
		}
		
		place_view_pos = null
		
		return 0
	}

	// Update timeline and parent to compatible objects
	if (!place_selection)
		action_tl_lock_tree(place_tl, false, null)
	
	tl_value_set_matrix(place_tl, matrix_create(place_pos, place_rot, place_sca), place_spawn)
	place_tl.update_matrix = true
		
	// Restore original parent/index
	if (newparent = null)
	{
		newparent = place_tl_parent
		newparentindex = place_tl_parent_index
	}
	
	// Parent to new or restore original parent
	parentchanged = (place_tl.parent != newparent)
	if (!parentchanged && newparentindex < 0)
		newparentindex = ds_list_find_index(newparent.tree_list, place_tl)
		
	if (!place_selection || reparent || parentchanged)
		with (place_tl)
			tl_set_parent(newparent, newparentindex, true, null, !app.place_selection || reparent)

	// Timelines with keyframes need their world transform converted after changing parents
	if (place_selection && parentchanged && ds_list_size(place_tl.keyframe_list) > 0 &&
		(!is_array(action) || array_length(action) <= e_parent_action.SCA))
		tl_value_set_matrix(place_tl, matrix_create(place_pos, place_rot, place_sca), false)

	if (parentchanged)
		tl_update_list()
	
	tl_update_matrix()
		
	// Update the remaining roots or the workbench creation defaults
	if (place_selection)
		app_place_update_selection()
	else
	{
		with (place_hobj)
		{
			tl_value_copy_vec3(e_value.POS_X, value_default, app.place_tl.value_default)
			tl_value_copy_vec3(e_value.ROT_X, value_default, app.place_tl.value_default)
			tl_value_copy_vec3(e_value.SCA_X, value_default, app.place_tl.value_default)
		}
	}
	
	place_view_pos = null
	
	// Force re-render in Realistic mode
	render_samples = -1
}
