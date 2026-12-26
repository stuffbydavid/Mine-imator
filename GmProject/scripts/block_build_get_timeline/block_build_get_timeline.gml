/// @desc Finds the block timeline and state occupying a structure cell.
/// @arg target
/// @arg blockposition
/// @arg [sources]

function block_build_get_timeline(target, blockpos, sources = false)
{
	if (target = null || ds_list_size(target.tree_list) = 0)
		return null

	var inverse = matrix_inverse_ext(target.matrix_render);
	for (var i = 0; i < ds_list_size(target.tree_list); i++)
	{
		var tl = target.tree_list[|i];
		if (tl.placed || (!sources && (tl.block_timeline || tl.block_build_name = "")))
			continue

		var current;
		with (tl)
			current = tl_get_block_build()

		if (current = null)
			continue

		var block, stateid, origin, pos;
		block = block_objs[current[0]]
		stateid = current[1]
		
		if (block.type = "chest" && block_get_state_id_value(block, stateid, "type") = "legacy")
		{
			var half = (block_get_state_id_value(block, stateid, "double") = "true") ? "right" : "single";
			stateid = block_set_state_id_value(block, stateid, "type", half)
		}

		pos = block_get_timeline_position(block, stateid)
		origin = point3D_mul_matrix(matrix_position(tl.matrix), inverse)
		origin = vec3_sub(origin, vec3(pos[Y], block_size - pos[X], pos[Z]))
		origin = vec3(floor(origin[X] / block_size + 0.001), floor(origin[Y] / block_size + 0.001), floor(origin[Z] / block_size + 0.001))

		var occupied = block_build_get_connect(block, stateid, origin);
		for (var c = 0; c < array_length(occupied); c++)
			if (vec3_equals(occupied[c][0], blockpos))
				return [ tl, occupied[c][1], occupied[c][2] ]
	}

	return null
}
