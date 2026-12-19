/// @desc Returns block data at a structure position, including placed block timelines.
/// @arg target
/// @arg position

function block_build_get_block(target, blockpos)
{
	if (target = null)
		return [ 0, 0, false ]

	var data = [ 0, 0, false ];
	with (target)
		data = block_meshes_get_block(blockpos[X], blockpos[Y], blockpos[Z])
	
	if (data[0] != 0)
		return data

	var entry = block_build_get_timeline(target, blockpos);
	if (entry != null)
		return [ entry[1], entry[2], false ]

	return data
}
