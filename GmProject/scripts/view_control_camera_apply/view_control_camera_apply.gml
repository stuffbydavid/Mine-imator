/// @desc Rotates selected cameras around their orbit points while preserving distance.
/// @arg rotationmatrix

function view_control_camera_apply(rotmat)
{
	tl_value_set_start(view_control_camera_apply, view_control_history_started)

	for (var i = X; i <= Z; i++)
		ds_map_clear(view_control_targets[i])

	for (var t = 0; t < history_data.tl_set_amount + history_data.kf_set_amount; t++)
	{
		var tl, target, reference, rot, look;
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
			reference = vec2(value[e_value.CAM_ROTATE_ANGLE_XY], value[e_value.CAM_ROTATE_ANGLE_Z])
			look = [ value[e_value.ROT_Z], value[e_value.ROT_X] ]
		}
		
		rot = point2D_copy(reference)

		if (tl.type = e_tl_type.CAMERA && target.value[e_value.CAM_ROTATE])
		{
			// Camera orbit offsets are added in world space after evaluating the parent transform
			var offset, horizontal, alternate;
			offset = vec3(
				lengthdir_x(1, reference[X] + 90) * lengthdir_x(1, reference[Y]),
				lengthdir_y(1, reference[X] + 90) * lengthdir_x(1, reference[Y]),
				lengthdir_z(1, reference[Y])
			)
			offset = vec3_mul_matrix(offset, rotmat)
			horizontal = sqrt(sqr(offset[X]) + sqr(offset[Y]))
			
			if (horizontal > 0.000001)
				rot[X] = point_direction(0, 0, offset[X], offset[Y]) - 90
			
			rot[Y] = radtodeg(arctan2(offset[Z], horizontal))

			// Keep the closest equivalent orbit angles when crossing either pole
			alternate = vec2(rot[X] + 180, 180 - rot[Y])
			for (var i = X; i <= Y; i++)
			{
				rot[i] = reference[i] + angle_difference_fix(rot[i], reference[i])
				alternate[i] = reference[i] + angle_difference_fix(alternate[i], reference[i])
			}
			
			if (point_distance(rot[X], rot[Y], reference[X], reference[Y]) > point_distance(alternate[X], alternate[Y], reference[X], reference[Y]))
				rot = alternate

			look = [ rot[X], rot[Y] ]
		}

		view_control_targets[X][?target.id] = rot[X]
		view_control_targets[Y][?target.id] = rot[Y]
		view_control_targets[Z][?target.id] = look
	}

	tl_value_set(e_value.CAM_ROTATE_ANGLE_XY, 0, false, false, view_control_targets[X])
	tl_value_set(e_value.CAM_ROTATE_ANGLE_Z, 0, false, false, view_control_targets[Y])

	// Follow the existing Look at point option without changing other selected objects
	if (frame_editor.camera.look_at_rotate)
	{
		var targetid = ds_map_find_first(view_control_targets[Z]);
		while (!is_undefined(targetid))
		{
			var rotation = view_control_targets[Z][?targetid];
			view_control_targets[X][?targetid] = rotation[X]
			view_control_targets[Y][?targetid] = rotation[Y]
			targetid = ds_map_find_next(view_control_targets[Z], targetid)
		}

		tl_value_set(e_value.ROT_Z, 0, false, false, view_control_targets[X])
		tl_value_set(e_value.ROT_X, 0, false, false, view_control_targets[Y])
	}

	view_control_history_started = true
	
	tl_value_set_done()
}
