/// @desc Places the selected root objects together with undo and redo.

function action_tl_place(restore = false)
{
	var hobj;
	if (history_undo || history_redo || restore)
	{
		hobj = history_data
		if (restore)
			hobj = place_hobj

		var maincam, secondcam, activecam;
		maincam = null
		secondcam = null
		activecam = save_id_get(timeline_camera)
		
		if (instance_exists(view_main.camera))
			maincam = view_main.camera.save_id
		
		if (instance_exists(view_second.camera))
			secondcam = view_second.camera.save_id

		// Remove the current trees before restoring their saved hierarchy and values
		for (var t = 0; t < array_length(hobj.place_save_id); t++)
			with (save_id_find(hobj.place_save_id[t]))
				tl_remove_clean()

		with (obj_timeline)
			if (delete_ready)
				instance_destroy()

		var saves = hobj.place_new_tl;
		if (history_undo || restore)
			saves = hobj.place_old_tl

		// Restore siblings in order even when the active object was placed first
		var ordered = array_copy_1d(saves);
		for (var t = 1; t < array_length(ordered); t++)
		{
			var save, index;
			save = ordered[t]
			index = t
			
			while (index > 0 && ordered[index - 1].parent_tree_index > save.parent_tree_index)
			{
				ordered[index] = ordered[index - 1]
				index--
			}
			
			ordered[index] = save
		}

		for (var t = 0; t < array_length(ordered); t++)
			history_restore_tl(ordered[t], null, ordered[t].block_build_waterlogged != null)

		if (maincam != null)
			view_main.camera = save_id_find(maincam)
		
		if (secondcam != null)
			view_second.camera = save_id_find(secondcam)
		
		if (is_string(activecam) && activecam != "")
			timeline_camera = save_id_find(activecam)

		with (hobj)
			history_restore_tl_select()

		tl_update_list()
		tl_update_length()
		tl_update_matrix()
		
		app_update_tl_edit()
		project_update_counts()
		
		return true
	}

	if (place_selection)
	{
		app_place_stop(true)
		return true
	}

	if (window_place || window_busy != "" || tl_edit_amount = 0 || tl_edit = null)
		return false

	if ((tl_edit.type = e_tl_type.MODEL_PART && tl_edit.part_of != null) || tl_edit.parent_is_selected ||
		tl_edit.lock || !tl_edit.value_type[e_value_type.TRANSFORM_POS])
		return false

	// Only move selected roots, leaving attached parts and selected children alone
	var roots = [];
	for (var t = 0; t < ds_list_size(project_timeline_list); t++)
	{
		var tl = project_timeline_list[|t];
		if (tl.selected && !tl.parent_is_selected && (tl.type != e_tl_type.MODEL_PART || tl.part_of = null) && !tl.lock &&
			tl.value_type[e_value_type.TRANSFORM_POS])
			array_add(roots, tl)
	}

	if (array_length(roots) = 0)
		return false

	// Start with the object that owns the selection gizmos
	for (var t = 1; t < array_length(roots); t++)
	{
		if (roots[t] = tl_edit)
		{
			roots[t] = roots[0]
			roots[0] = tl_edit
			break
		}
	}

	action_tl_play_break()
	timeline_marker = round(timeline_marker)
	
	app_update_animate()
	tl_update_matrix()

	// Keep placement history separate until the user confirms
	hobj = new_history(action_tl_place)
	hobj.place_save_id = []
	hobj.place_old_tl = []
	hobj.place_new_tl = []
	hobj.place_matrix = []
	hobj.place_source = []
	hobj.place_block_source = []
	hobj.place_block_data = []
	hobj.place_block_rot_point = []
	hobj.sign_front_text = true
	
	with (hobj)
		history_save_tl_select()

	for (var t = 0; t < array_length(roots); t++)
	{
		var tl = roots[t];
		hobj.place_save_id[t] = tl.save_id
		hobj.place_matrix[t] = matrix_copy(tl.matrix)
		with (hobj)
			place_old_tl[t] = history_save_tl(tl)

		// Block variants belong to the placed instance, not other template users
		if ((tl.type = e_tl_type.BLOCK || tl.type = e_tl_type.SPECIAL_BLOCK) && tl.has_temp)
		{
			var name = tl.name;
			with (tl.temp)
				temp_copy(tl)
			
			tl.name = name
			tl.has_temp = false
			tl.temp = tl
			
			with (tl)
			{
				tl_update_value_types()
				
				if (type = e_tl_type.BLOCK)
					temp_update_block()
				else
				{
					temp_update_model()
					temp_update_model_shape()
					
					if (part_list != null)
						for (var p = 0; p < ds_list_size(part_list); p++)
							part_list[|p].temp = id
				}
			}
		}

		var source = new_obj(obj_history_save);
		source.hobj = hobj
		
		if (tl.type = e_tl_type.BLOCK || tl.type = e_tl_type.SPECIAL_BLOCK)
			with (tl.temp)
				temp_copy(source, false)
		
		hobj.place_source[t] = source
		hobj.place_block_data[t] = null
		hobj.place_block_rot_point[t] = point3D_copy(tl.rot_point_render)
		
		with (tl)
		{
			hobj.place_block_source[t] = tl_get_block_build()

			// Characters and custom models can leave fixed placement targets
			var action = null;
			if (type = e_tl_type.CHARACTER || type = e_tl_type.MODEL)
				action = tl_get_parent_action(parent)

			if (type = e_tl_type.ITEM || type_is_block(type) ||
				(is_array(action) && array_length(action) > e_parent_action.SCA))
			{
				// Remove retained source cells after their block data has been saved
				tl_update_block_build(true)

				// Release scenery ownership before moving the block independently
				if (block_timeline)
				{
					var root = part_of;
					ds_list_delete_value(root.part_list, id)
					part_of = null
					part_root = null
					block_timeline = false

					if (part_list != null)
						for (var p = 0; p < ds_list_size(part_list); p++)
							with (part_list[|p])
								if (part_root = root)
									part_root = other.id
				}

				tl_set_parent(app)
				tl_value_set_matrix(id, hobj.place_matrix[t], false)
				update_matrix = true
			}
		}
	}

	tl_update_list()
	tl_update_matrix()
	
	app_place_start(false, roots[0])
	
	place_selection = true
	place_hobj = hobj
	place_block = (place_tl.type = e_tl_type.BLOCK || place_tl.type = e_tl_type.SPECIAL_BLOCK)
	place_block_source = hobj.place_block_source[0]
	place_block_rot_point = hobj.place_block_rot_point[0]
	hobj.bench_save_obj = hobj.place_source[0]

	// Keep the starting world rotation and scale after removing placement parents
	var matrix, angle;
	matrix = matrix_copy(hobj.place_matrix[0])
	place_sca = vec3(
		sqrt(sqr(matrix[0]) + sqr(matrix[1]) + sqr(matrix[2])),
		sqrt(sqr(matrix[4]) + sqr(matrix[5]) + sqr(matrix[6])),
		sqrt(sqr(matrix[8]) + sqr(matrix[9]) + sqr(matrix[10])))
	matrix_remove_scale(matrix)
	
	angle = matrix_angle(matrix)
	hobj.place_rot = vec3(radtodeg(angle[X]), radtodeg(angle[Y]), radtodeg(angle[Z]))

	for (var t = 0; t < array_length(roots); t++)
		with (roots[t])
			tl_mark_placed(true)

	view_changed()
	
	return true
}
