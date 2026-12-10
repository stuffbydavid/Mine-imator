/// @desc Moves the remaining selected roots relative to the object on the cursor.

function app_place_update_selection()
{
	var hobj, prevtl, prevpos, prevrot, prevsca, prevdata, prevsource, prevpoint, prevparent, prevblockpos, transform, parentchanged;
	hobj = place_hobj
	prevtl = place_tl
	prevpos = place_pos
	prevrot = place_rot
	prevsca = place_sca
	prevdata = place_block_data
	prevsource = place_block_source
	prevpoint = place_block_rot_point
	prevparent = place_target_tl_root
	prevblockpos = place_block_pos
	
	transform = matrix_multiply(matrix_inverse_ext(hobj.place_matrix[0]), prevtl.matrix)
	parentchanged = false

	for (var t = 1; t < array_length(hobj.place_save_id); t++)
	{
		var tl, matrix, target, action;
		tl = save_id_find(hobj.place_save_id[t])
		matrix = matrix_multiply(hobj.place_matrix[t], transform)
		target = tl.parent
		action = null

		// Only placement categories acquire a new parent
		if (tl.type = e_tl_type.ITEM || type_is_block(tl.type))
		{
			target = (place_target_tl != null ? place_target_tl : app)
			
			if (place_target_tl != null)
				with (tl)
					action = tl_get_place_parent_action(app.place_target_tl)
			
			if (is_array(action) && array_length(action) > e_parent_action.TARGET)
				target = action[e_parent_action.TARGET]
		}
		
		// Resolve each block at its own transformed cell using the same placement rules
		if (tl.type = e_tl_type.BLOCK || tl.type = e_tl_type.SPECIAL_BLOCK)
		{
			place_tl = tl
			place_pos = matrix_position(matrix)
			place_sca = vec3(
				sqrt(sqr(matrix[0]) + sqr(matrix[1]) + sqr(matrix[2])),
				sqrt(sqr(matrix[4]) + sqr(matrix[5]) + sqr(matrix[6])),
				sqrt(sqr(matrix[8]) + sqr(matrix[9]) + sqr(matrix[10])))
			
			matrix_remove_scale(matrix)
			
			var angle = matrix_angle(matrix);
			place_rot = vec3(radtodeg(angle[X]), radtodeg(angle[Y]), radtodeg(angle[Z]))
			place_block_source = hobj.place_block_source[t]
			place_block_data = hobj.place_block_data[t]
			place_block_rot_point = hobj.place_block_rot_point[t]
			place_target_tl_root = target
			place_block_pos = null
			
			hobj.bench_save_obj = hobj.place_source[t]

			app_place_update_block(target)
			
			hobj.place_block_data[t] = place_block_data
			matrix = matrix_create(place_pos, place_rot, place_sca)
		}

		with (tl)
		{
			// Only the primary object uses the target's fixed placement transform
			if (parent != target)
			{
				tl_set_parent(target, -1, false, null, false)
				parentchanged = true
			}
			
			tl_value_set_matrix(id, matrix, false)
			
			update_matrix = true
			
			tl_mark_placed(true)
		}
	}

	// Leave the primary object's hit and block state ready for the next update
	place_tl = prevtl
	place_pos = prevpos
	place_rot = prevrot
	place_sca = prevsca
	place_block_data = prevdata
	place_block_source = prevsource
	place_block_rot_point = prevpoint
	place_target_tl_root = prevparent
	place_block_pos = prevblockpos
	
	hobj.bench_save_obj = hobj.place_source[0]
	with (prevtl)
		tl_mark_placed(true)

	if (parentchanged)
		tl_update_list()
	
	tl_update_matrix()
}
