/// @desc Returns the effective default asset path for a blockstate file.
/// @arg filename

function block_get_state_path(fn)
{
	var addedfn = mc_blockstates_added_directory + fn;
	if (mc_res.block_json_map != null)
	{
		if (ds_map_exists(mc_res.block_json_map, addedfn))
			return addedfn
	}
	else if (file_exists_lib(load_assets_startup_dir + addedfn))
		return addedfn

	return mc_blockstates_directory + fn
}
