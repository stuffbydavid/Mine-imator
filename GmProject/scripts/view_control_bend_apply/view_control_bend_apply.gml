/// @desc Applies endpoint movement as undoable rotation and bend changes.
/// @arg move
/// @arg matrix

function view_control_bend_apply(move, mat)
{
	var start, pos, snapval, offset;
	start = vec3_mul_matrix(view_control_value, matrix_inverse_ext(mat))
	pos = vec3_add(start, move)
	snapval = (dragger_snap ? setting_snap_size_position : snap_min)
	
	for (var i = X; i <= Z; i++)
	{
		if (dragger_snap && !setting_snap_absolute)
			pos[i] = start[i] + snap(move[i], snapval)
		else if (move[i] != 0)
			pos[i] = snap(pos[i], snapval)
	}
	
	offset = vec3_mul_matrix(vec3_sub(pos, start), mat)

	tl_value_set_start(view_control_bend_apply, view_control_history_started)
	
	for (var i = X; i <= Z; i++)
	{
		ds_map_clear(view_control_targets[i])
		ds_map_clear(view_control_bend_targets[i])
	}

	for (var t = 0; t < history_data.tl_set_amount + history_data.kf_set_amount; t++)
	{
		var tl, target, rotation, bend, scale, result, part, bendaxis;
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
		
		with (target)
		{
			rotation = tl_value_get_vec3(e_value.ROT_X)
			bend = tl_value_get_vec3(e_value.BEND_ANGLE_X)
			scale = tl_value_get_vec3(e_value.SCA_X)
		}
		
		result = vec4(rotation[X], rotation[Y], rotation[Z], 0)
		part = tl.model_part
		bendaxis = null
		if (part != null && part.bend_part != null)
		{
			// Use one supported bend axis, preferring X for parts with multiple axes
			for (var i = X; i <= Z; i++)
			{
				if (part.bend_axis[i])
				{
					bendaxis = i
					break
				}
			}
		}

		if (part != null && part.bend_end_valid && bendaxis != null && target.value[e_value.IK_TARGET] = null)
		{
			// Capture each pose's frame and endpoint once, including its scale and inherited bending
			if (!ds_map_exists(view_control_bend_values, target.id))
			{
				var currentrot, currentscale, effective, parentmat, parentrot, posemat, localmat, bendadd, point, position;
				with (tl)
				{
					currentrot = tl_value_get_vec3(e_value.ROT_X)
					currentscale = tl_value_get_vec3(e_value.SCA_X)
					bendadd = vec3_sub(vec3(value_inherit[e_value.BEND_ANGLE_X], value_inherit[e_value.BEND_ANGLE_Y], value_inherit[e_value.BEND_ANGLE_Z]), tl_value_get_vec3(e_value.BEND_ANGLE_X))
				}
				
				effective = point3D_copy(currentscale)
				if (tl.scale_resize || !tl.inherit_scale)
					for (var i = X; i <= Z; i++)
						effective[i] = sqrt(sqr(tl.matrix[i * 4]) + sqr(tl.matrix[i * 4 + 1]) + sqr(tl.matrix[i * 4 + 2]))
				
				// Keep inherited pose scale before the part's own rotation
				if (tl.scale_resize || !tl.inherit_scale)
				{
					parentrot = tl.matrix_parent_rotation
					if (!tl.inherit_rotation)
						parentrot = MAT_IDENTITY
					posemat = matrix_multiply(tl.matrix_rotation, matrix_inverse_ext(matrix_multiply(matrix_create(vec3(0), currentrot, vec3(1)), parentrot)))
				}
				else
				{
					posemat = matrix_multiply(tl.matrix, matrix_inverse_ext(tl.matrix_parent_pre_ik))
					posemat[MAT_X] = 0
					posemat[MAT_Y] = 0
					posemat[MAT_Z] = 0
				}
				
				localmat = matrix_create(vec3(0), vec3(0), effective)
				
				if (tl.scale_resize || !tl.inherit_scale)
					localmat = matrix_multiply(localmat, posemat)
				else
					localmat = matrix_multiply(posemat, localmat)
				
				parentmat = matrix_multiply(matrix_inverse_ext(matrix_multiply(localmat, matrix_create(vec3(0), currentrot, vec3(1)))), tl.matrix)
				
				with (target)
					position = tl_value_get_vec3(e_value.POS_X)
				
				with (tl)
					position = vec3_sub(position, tl_value_get_vec3(e_value.POS_X))
				
				position = vec3_mul_matrix(position, tl.matrix_parent_position)
				
				for (var i = X; i <= Z; i++)
					parentmat[MAT_X + i] += position[i]
				
				effective = vec3_mul(scale, vec3_div(effective, currentscale))
				localmat = matrix_create(vec3(0), vec3(0), effective)
				
				if (tl.scale_resize || !tl.inherit_scale)
					localmat = matrix_multiply(localmat, posemat)
				else
					localmat = matrix_multiply(posemat, localmat)
				
				point = vec3_sub(model_part_get_bend_end(part, vec3_add(bend, bendadd)), tl.rot_point_render)
				point = point3D_mul_matrix(point, matrix_multiply(matrix_multiply(localmat, matrix_create(vec3(0), rotation, vec3(1))), parentmat))
				
				view_control_bend_values[?target.id] = [ parentmat, localmat, bendadd, point ]
			}

			var data, goal, bendvalues;
			data = view_control_bend_values[?target.id]
			goal = point3D_mul_matrix(vec3_add(data[3], offset), matrix_inverse_ext(data[0]))
			bendvalues = vec3_add(bend, data[2])
			bendvalues[bendaxis] = data[2][bendaxis]
			result[W] = bend[bendaxis]
			result = view_control_bend_solve(part, goal, result, bendvalues, data[1], tl.rot_point_render, bendaxis)
			bend[bendaxis] = result[W]
		}

		for (var i = X; i <= Z; i++)
		{
			view_control_targets[i][?target.id] = result[i]
			view_control_bend_targets[i][?target.id] = bend[i]
		}
	}

	for (var i = X; i <= Z; i++)
		tl_value_set(e_value.ROT_X + i, 0, false, false, view_control_targets[i])
	
	for (var i = X; i <= Z; i++)
		tl_value_set(e_value.BEND_ANGLE_X + i, 0, false, false, view_control_bend_targets[i])
	tl_value_set_done()

	view_control_history_started = true
	
	with (obj_view)
		update_gizmos = true
}
