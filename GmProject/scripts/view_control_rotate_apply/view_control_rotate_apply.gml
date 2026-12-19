/// @desc Applies a world rotation and preserves nearby Euler angles.
/// @arg angle
/// @arg [rotationmatrix]

function view_control_rotate_apply(angle, rotmat = null)
{
	if (rotmat = null)
	{
		var axismat = matrix_copy(view_control_matrix);
		axismat[MAT_X] = 0
		axismat[MAT_Y] = 0
		axismat[MAT_Z] = 0
		rotmat = matrix_create(vec3(0), vec3(0, 0, angle - view_control_rotation_angle), vec3(1))
		rotmat = matrix_multiply(matrix_multiply(matrix_inverse_ext(axismat), rotmat), axismat)
	}
	
	tl_value_set_start(view_control_rotate_apply, view_control_history_started)
	
	for (var i = X; i <= Z; i++)
		ds_map_clear(view_control_targets[i])
	
	for (var t = 0; t < history_data.tl_set_amount + history_data.kf_set_amount; t++)
	{
		var tl, target, parentmat, mat, rot, alternate, reference;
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

		parentmat = tl.matrix_parent_rotation
		if (!tl.inherit_rotation)
			parentmat = MAT_IDENTITY

		with (target)
			reference = tl_value_get_vec3(e_value.ROT_X)
		
		mat = matrix_create(vec3(0), reference, vec3(1))
		mat = matrix_multiply(matrix_multiply(matrix_multiply(mat, parentmat), rotmat), matrix_inverse_ext(parentmat))
		matrix_remove_scale(mat)

		rot = vec3_mul(matrix_angle(mat), radtodeg(1))

		// Keep the previous Z angle at the Euler singularity
		if (abs(cos(degtorad(rot[X]))) < 0.000001)
		{
			var withoutz = matrix_multiply(mat, matrix_create(vec3(0), vec3(0, 0, -reference[Z]), vec3(1)));
			rot[Y] = radtodeg(arctan2(-withoutz[8], withoutz[0]))
			rot[Z] = reference[Z]
		}

		alternate = vec3(180 - rot[X], rot[Y] + 180, rot[Z] + 180)
		for (var i = X; i <= Z; i++)
		{
			rot[i] = reference[i] + angle_difference_fix(rot[i], reference[i])
			alternate[i] = reference[i] + angle_difference_fix(alternate[i], reference[i])
		}
		if (vec3_length(vec3_sub(alternate, reference)) < vec3_length(vec3_sub(rot, reference)))
			rot = alternate

		for (var i = X; i <= Z; i++)
			view_control_targets[i][?target.id] = rot[i]
	}

	for (var i = X; i <= Z; i++)
		tl_value_set(e_value.ROT_X + i, 0, false, false, view_control_targets[i])
	
	view_control_rotation_angle = angle
	view_control_history_started = true
	
	tl_value_set_done()
}
