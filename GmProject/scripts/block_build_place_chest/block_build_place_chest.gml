/// @desc Resolves double chest placement or an in-place timeline merge.
/// @arg block
/// @arg stateid
/// @arg target
/// @arg blockposition
/// @arg timeline

function block_build_place_chest(block, stateid, target, blockpos, timeline)
{
	var changes = [ [ blockpos, block.block_id, stateid ] ];
	if (block_get_state_id_value(block, stateid, "double") = "true")
	{
		stateid = block_set_state_id_value(block, stateid, "type", "right")
		return [ block_build_get_connect(block, stateid, blockpos), null ]
	}

	if (keyboard_check(vk_shift))
		return [ changes, null ]

	var variant = block_get_state_id_value(block, stateid, "variant");

	// Merge a side click on a chest timeline outside a structure
	var tl = place_target_tl;
	if (timeline && !build_structure_custom && tl != null && instance_exists(tl))
	{
		if (tl.type = e_tl_type.MODEL_PART && tl.part_of != null)
			tl = tl.part_of

		var parent, data;
		parent = tl.parent
		data = null
		while (parent != null && parent != app && !type_is_structure(parent.type))
			parent = parent.parent

		if (!tl.has_temp && (parent = null || parent = app))
			with (tl)
				data = tl_get_block_build()

		if (data != null && data[0] = block.block_id &&
			block_get_state_id_value(block, data[1], "double") != "true" &&
			block_get_state_id_value(block, data[1], "variant") = variant)
		{
			var type = block_get_state_id_value(block, data[1], "type");
			if (type = "single" || type = "legacy")
			{
				var rightstate, pair;
				rightstate = block_set_state_id_value(block, data[1], "type", "right")
				rightstate = block_set_state_id_value(block, rightstate, "double", "true")
				pair = block_build_get_connect(block, rightstate, vec3(0))
				
				if (array_length(pair) = 2)
				{
					var world, normal, side, offset;
					world = matrix_multiply(matrix_inverse_ext(block_get_timeline_matrix(block, data[1])), tl.matrix)
					normal = vec3_mul_matrix(place_view_world_normal, matrix_transpose(world))
					side = dir_get_vec3(vec3_get_dir(normal))
					if (vec3_equals(side, pair[1][0]))
						return [ changes, [ tl, rightstate, vec3(0) ] ]

					offset = vec3_mul(pair[1][0], -1)
					if (vec3_equals(side, offset))
					{
						offset = vec3_mul_matrix(vec3_mul(offset, block_size), world)
						if (tl.parent != app)
						{
							var parentmatrix = tl.inherit_rot_point ? tl.parent.matrix_render : tl.parent.matrix;
							offset = vec3_mul_matrix(offset, matrix_inverse_ext(parentmatrix))
						}

						return [ changes, [ tl, rightstate, offset ] ]
					}
				}
			}
		}
	}

	if (target = null)
		return [ changes, null ]

	for (var d = XP; d <= YN; d++)
	{
		var pos, entry, otherstate;
		pos = vec3_add(blockpos, dir_get_vec3(d))
		entry = block_build_get_timeline(target, pos, true)
		
		if (timeline)
		{
			if (entry = null || entry[0].has_temp || entry[1] != block.block_id)
				continue

			otherstate = entry[2]
		}
		else
		{
			if (entry != null)
				continue

			var data;
			with (target)
				data = block_meshes_get_block(pos[X], pos[Y], pos[Z])
			if (data[0] != block.block_id)
				continue

			otherstate = data[1]
			if (block_get_state_id_value(block, otherstate, "type") = "legacy")
				with (target)
					otherstate = block_meshes_get_block(pos[X], pos[Y], pos[Z], false, true)[1]
		}

		if (block_get_state_id_value(block, otherstate, "type") != "single" ||
			block_get_state_id_value(block, otherstate, "variant") != variant)
			continue

		// Keep the existing facing and anchor the double model at the right half
		var rightstate, pair;
		rightstate = block_set_state_id_value(block, otherstate, "type", "right")
		rightstate = block_set_state_id_value(block, rightstate, "double", "true")
		pair = block_build_get_connect(block, rightstate, pos)
		
		if (array_length(pair) != 2)
			continue

		var offset = vec3(0);
		if (!vec3_equals(pair[1][0], blockpos))
		{
			offset = vec3_sub(blockpos, pos)
			if (!vec3_equals(vec3_add(pair[1][0], offset), pos))
				continue

			pair[0][0] = blockpos
			pair[1][0] = pos
		}

		if (timeline)
			return [ pair, [ entry[0], rightstate, vec3_mul(offset, block_size) ] ]

		return [ pair, null ]
	}

	return [ changes, null ]
}
