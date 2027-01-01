/// @desc Applies control-space scaling using the timeline's supported scale channels.
/// @arg scale
/// @arg matrix

function view_control_scale_apply(scale, mat)
{
	var factors, move;
	factors = vec3_div(scale, view_control_value_scale)
	move = vec3_sub(scale, view_control_value_scale)
	
	tl_value_set_start(view_control_scale_apply, view_control_history_started)
	
	for (var i = X; i <= Z; i++)
		ds_map_clear(view_control_targets[i])
	
	for (var t = 0; t < history_data.tl_set_amount + history_data.kf_set_amount; t++)
	{
		var tl, target, start, basis, result;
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

		// Capture each timeline or keyframe once so scaling is independent of update count
		if (!ds_map_exists(view_control_scale_values, target.id))
		{
			var orientation, parentmat, rotation, startscale;
			parentmat = tl.matrix_parent_rotation
			if (!tl.inherit_rotation)
				parentmat = MAT_IDENTITY
			
			with (target)
			{
				rotation = tl_value_get_vec3(e_value.ROT_X)
				startscale = tl_value_get_vec3(e_value.SCA_X)
			}

			orientation = matrix_create(vec3(0), rotation, vec3(1))
			orientation = matrix_multiply(orientation, parentmat)
			
			// Include IK and inherited pose rotation when scale uses the final local axes
			if (tl.scale_resize || !tl.inherit_scale)
			{
				var currentmat = matrix_multiply(matrix_create(vec3(0), tl.transform_local_rot, vec3(1)), parentmat);
				orientation = matrix_multiply(matrix_multiply(tl.matrix_rotation, matrix_inverse_ext(currentmat)), orientation)
			}
			
			matrix_remove_scale(orientation)
			
			view_control_scale_values[?target.id] = [ startscale, orientation ]
		}
		
		start = view_control_scale_values[?target.id]
		result = vec3_add(start[0], move)
		
		if (transform_space = e_transform_space.GLOBAL)
		{
			basis = matrix_multiply(start[1], matrix_inverse_ext(mat))

			// Project world-axis scaling onto the available local scale components
			for (var i = X; i <= Z; i++)
			{
				var axis = vec3(0);
				axis[i] = 1
				axis = vec3_mul(vec3_mul_matrix(axis, basis), factors)
				result[i] = start[0][i] * vec3_length(axis)
			}
		}

		for (var i = X; i <= Z; i++)
			view_control_targets[i][?target.id] = result[i]
	}

	for (var i = X; i <= Z; i++)
		tl_value_set(e_value.SCA_X + i, 0, false, false, view_control_targets[i])
	
	view_control_history_started = true
	
	tl_value_set_done()
}
