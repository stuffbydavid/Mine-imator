/// @desc Applies movement in control space through the timeline's position basis.
/// @arg move
/// @arg matrix
/// @arg axes

function view_control_move_apply(move, mat, axes)
{
	var start, pos, snapval, offset;
	start = point3D_mul_matrix(view_control_value, tl_edit.matrix_parent_position)
	start = vec3_mul_matrix(start, matrix_inverse_ext(mat))
	pos = vec3_add(start, move)
	snapval = (dragger_snap ? setting_snap_size_position : snap_min)

	for (var i = X; i <= Z; i++)
	{
		if (!axes[i])
			pos[i] = start[i]
		else if (dragger_snap && !setting_snap_absolute)
			pos[i] = start[i] + snap(move[i], snapval)
		else if (move[i] != 0)
			pos[i] = snap(pos[i], snapval)
	}

	// Convert the change since the previous update through each parent's position basis
	pos = vec3_mul_matrix(vec3_sub(pos, start), mat)
	offset = vec3_sub(pos, view_control_move_applied)

	tl_value_set_start(view_control_move_apply, view_control_history_started)
	
	for (var i = X; i <= Z; i++)
		ds_map_clear(view_control_targets[i])
	
	for (var t = 0; t < history_data.tl_set_amount + history_data.kf_set_amount; t++)
	{
		var tl, target, localmove;
		if (t < history_data.tl_set_amount)
		{
			tl = save_id_find(history_data.tl_set_save_id[t])
			target = tl
		}
		else
		{
			var k = t - history_data.tl_set_amount;
			tl = save_id_find(history_data.kf_set_tl_save_id[k])
			target = tl.keyframe_list[|history_data.kf_set_index[k]]
		}

		localmove = vec3_mul_matrix(offset, matrix_inverse_ext(tl.matrix_parent_position))
		
		for (var i = X; i <= Z; i++)
			view_control_targets[i][?target.id] = localmove[i]
	}

	for (var i = X; i <= Z; i++)
		tl_value_set(e_value.POS_X + i, 0, true, false, view_control_targets[i])
	
	view_control_move_applied = pos
	view_control_history_started = true
	
	tl_value_set_done()
}
