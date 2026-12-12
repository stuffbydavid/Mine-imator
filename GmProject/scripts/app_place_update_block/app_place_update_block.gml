/// @desc Resolves the workbench block being placed against the current hit.

function app_place_update_block(parent)
{
	if (place_spawn && !place_selection && place_tl.type = e_tl_type.BLOCK)
		return false

	var data = null;
	if ((place_snap || place_block_source = null) && !place_view_air &&
		(place_target_tl_root = null || type_is_block(place_target_tl_root.type)))
	{
		if (place_block_source = null)
		{
			// Newly created models without block data can face the viewer
			if (!place_selection && place_tl.type = e_tl_type.SPECIAL_BLOCK)
			{
				var model = mc_assets.model_name_map[?place_tl.model_name];
				if (!is_undefined(model) && model.build_facing = "view_inverted")
				{
					var matrix, look, rotation, angle;
					matrix = matrix_create(vec3(0), place_rot, vec3(1))
					look = vec3_mul_matrix(place_view_direction, matrix_inverse_ext(matrix))
					rotation = 90 + snap(point_direction(0, 0, -look[X], -look[Y]), 90)
					angle = matrix_angle(matrix_multiply(matrix_create(vec3(0), vec3(0, 0, rotation), vec3(1)), matrix))
					place_rot = vec3(radtodeg(angle[X]), radtodeg(angle[Y]), radtodeg(angle[Z]))
				}
			}
			return false
		}

		var block = block_objs[place_block_source[0]];
		if (block.build_map = null && block.set_script < 0 && place_tl.type = e_tl_type.BLOCK)
			return false

		var target, grid, blockpos;
		target = null
		if (parent != null && parent != app && type_is_structure(parent.type))
		{
			if (place_block_structure != parent)
				with (parent)
					if (tl_scenery_load_blocks())
						app.place_block_structure = id

			if (place_block_structure = parent)
				target = parent
		}

		if (target != null)
		{
			grid = target.matrix_render
			if (target = place_target_tl && place_block_pos != null)
				blockpos = vec3_add(place_block_pos, place_view_normal)
			else
			{
				var localpos = point3D_mul_matrix(place_pos, matrix_inverse_ext(grid));
				blockpos = vec3(floor(localpos[X] / block_size), floor(localpos[Y] / block_size), floor(localpos[Z] / block_size))
			}
		}
		else
		{
			grid = matrix_create(place_pos, place_rot, place_sca)
			grid = matrix_multiply(matrix_create(vec3(-block_half_size, -block_half_size, 0), vec3(0), vec3(1)), grid)
			blockpos = vec3(0)
		}

		var changes = block_build_place(block, place_block_source[1], target, blockpos, grid, true);
		if (changes != null)
		{
			var stateid, offset, frame, angle;
			block = block_objs[changes[0][1]]
			stateid = changes[0][2]
			if (target != null && !block.timeline && block.set_script >= 0)
				with (target)
					stateid = block_meshes_update_place(blockpos[X], blockpos[Y], blockpos[Z], block.block_id, stateid)

			data = [ block.block_id, stateid ]
			offset = vec3(0)
			frame = array_copy_1d(grid)
			matrix_remove_scale(frame)
			angle = matrix_angle(frame)
			place_rot = vec3(radtodeg(angle[X]), radtodeg(angle[Y]), radtodeg(angle[Z]))

			// Use the build tool's position and rotation for blocks with timeline transforms
			if (block.timeline && (place_tl.type = e_tl_type.SPECIAL_BLOCK ||
				(block.tl_model_name = "" && !place_tl.block_repeat_enable)))
			{
				var viewdir, localmatrix;
				viewdir = vec3_mul_matrix(place_view_direction, matrix_inverse_ext(grid))
				localmatrix = block_get_timeline_matrix(block, stateid, null, viewdir)
				offset = vec3_sub(matrix_position(localmatrix), vec3(block_half_size, block_half_size, 0))
				angle = matrix_angle(matrix_multiply(localmatrix, frame))
			}
			else if (block.type = "bed")
			{
				var pos = block_get_timeline_position(block, stateid);
				offset = vec3(pos[Y] - block_half_size, block_half_size - pos[X], pos[Z])
			}

			place_pos = point3D_mul_matrix(offset, matrix_create(place_pos, place_rot, place_sca))
			place_rot = vec3(radtodeg(angle[X]), radtodeg(angle[Y]), radtodeg(angle[Z]))
		}
	}

	// Restore the source block when placement is no longer resolved
	if (data = null)
	{
		if (place_block_data = null)
			return false
		
		with (place_tl)
			tl_apply_place_block(app.place_block_source, app.place_hobj, false)
	}
	else
	{
		if (place_block_data != null && array_equals(place_block_data, data))
			return false
		
		with (place_tl)
			tl_apply_place_block(data, app.place_hobj, true)
	}
	
	place_block_data = data

	return true
}
