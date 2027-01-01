/// @arg filename
/// @arg [setname]

function render_preset_load(fn, setname = true)
{
	if (!file_exists_lib(fn))
		return false
		
	log("Loading render preset", fn)
		
	// Decode
	var map = json_load(fn);
	if (!ds_map_valid(map))
	{
		ds_map_destroy(map)
		return false
	}
		
	if (!is_real(map[?"format"]))
	{
		ds_map_destroy(map)
		return false
	}
	
	// Format
	load_format = map[?"format"]
	if (load_format < e_render_settings.FORMAT_210 ||
		load_format > render_settings_format)
	{
		ds_map_destroy(map)
		return false
	}
		
	log("load_format", load_format)
	
	// Use the filename as the preset name
	if (setname)
		name = filename_new_ext(filename_name(fn), "")
		
	// Settings
	if (!render_preset_load_settings(map[?"render"]))
	{
		ds_map_destroy(map)
		return false
	}
	
	ds_map_destroy(map)
	
	return true
}
