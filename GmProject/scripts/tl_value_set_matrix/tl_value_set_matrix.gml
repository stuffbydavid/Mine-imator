/// @desc Sets transform values from a world-space matrix.
/// @arg timeline
/// @arg worldmatrix
/// @arg [default]

function tl_value_set_matrix(tl, worldmatrix, def = true)
{
	var parentmatrix, localmatrix, scalematrix, resize, pos, sca, angle, rot;
	if (tl.parent = app)
		parentmatrix = MAT_IDENTITY
	else if (tl.inherit_rot_point)
		parentmatrix = tl.parent.matrix_render
	else
		parentmatrix = tl.parent.matrix

	if (tl.parent != app && tl.parent.type = e_tl_type.MODEL_PART && tl.lock_bend &&
		tl.parent.model_part != null && tl.parent.model_part.bend_part != null)
	{
		var bend;
		with (tl.parent)
			bend = vec3(value_inherit[e_value.BEND_ANGLE_X], value_inherit[e_value.BEND_ANGLE_Y], value_inherit[e_value.BEND_ANGLE_Z])
		
		parentmatrix = matrix_multiply(model_part_get_bend_matrix(tl.parent.model_part, bend, vec3(0)), parentmatrix)
	}

	localmatrix = matrix_multiply(worldmatrix, matrix_inverse_ext(parentmatrix))
	pos = matrix_position(localmatrix)
	if (!tl.inherit_position)
		pos = matrix_position(worldmatrix)

	// Resize mode handles rotation and inherited scale separately
	resize = (tl.scale_resize || !tl.inherit_scale || tl.type = e_tl_type.PARTICLE_SPAWNER)
	scalematrix = localmatrix
	if (resize)
	{
		var parentrotation = matrix_copy(parentmatrix);
		matrix_remove_scale(parentrotation)
		if (!tl.inherit_rotation)
			matrix_remove_rotation(parentrotation)

		localmatrix = matrix_multiply(worldmatrix, matrix_inverse_ext(parentrotation))
		scalematrix = localmatrix
	}
	else if (!tl.inherit_rotation)
	{
		localmatrix = matrix_copy(worldmatrix)
		scalematrix = worldmatrix
	}

	sca = vec3(
		sqrt(sqr(scalematrix[0]) + sqr(scalematrix[1]) + sqr(scalematrix[2])),
		sqrt(sqr(scalematrix[4]) + sqr(scalematrix[5]) + sqr(scalematrix[6])),
		sqrt(sqr(scalematrix[8]) + sqr(scalematrix[9]) + sqr(scalematrix[10])))

	if (resize && tl.inherit_scale)
	{
		var parent, parentscale;
		parent = tl
		parentscale = vec3(1)
		while (parent.inherit_scale && parent.parent != app)
		{
			parent = parent.parent
			with (parent)
				parentscale = vec3_mul(parentscale, vec3_mul(tl_value_get_vec3(e_value.SCA_X), transform_pose_scale))
		}

		for (var i = X; i <= Z; i++)
			if (parentscale[i] != 0)
				sca[i] /= parentscale[i]
	}
	else if (!resize && !tl.inherit_rotation)
	{
		// Rotation is independent, but inherited scale still follows the local axes
		for (var i = X; i <= Z; i++)
		{
			sca[i] = sqrt(sqr(worldmatrix[i]) + sqr(worldmatrix[i + 4]) + sqr(worldmatrix[i + 8]))
			if (sca[i] != 0)
			{
				localmatrix[i] /= sca[i]
				localmatrix[i + 4] /= sca[i]
				localmatrix[i + 8] /= sca[i]
			}
		}

		var basis = matrix_copy(localmatrix);
		basis = matrix_multiply(basis, parentmatrix)
		for (var i = X; i <= Z; i++)
		{
			var scale = sqrt(sqr(basis[i * 4]) + sqr(basis[i * 4 + 1]) + sqr(basis[i * 4 + 2]));
			if (scale != 0)
				sca[i] /= scale
		}
	}

	matrix_remove_scale(localmatrix)
	angle = matrix_angle(localmatrix)
	rot = vec3(radtodeg(angle[X]), radtodeg(angle[Y]), radtodeg(angle[Z]))

	pos = vec3_snap(pos, transform_snap)
	rot = vec3_snap(rot, transform_snap)
	sca = vec3_snap(sca, transform_snap)
	
	with (tl)
	{
		tl_value_set_vec3(e_value.POS_X, pos)
		tl_value_set_vec3(e_value.ROT_X, rot)
		tl_value_set_vec3(e_value.SCA_X, sca)
		
		if (def)
		{
			tl_value_set_vec3(e_value.POS_X, pos, true)
			tl_value_set_vec3(e_value.ROT_X, rot, true)
			tl_value_set_vec3(e_value.SCA_X, sca, true)
		}
	}
	
	render_world_changed()
}
