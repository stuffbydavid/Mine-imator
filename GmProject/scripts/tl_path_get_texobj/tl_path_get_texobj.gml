/// @desc Returns the object whose texture to use when rendering a path, or null if default or none.
/// @arg value

function tl_path_get_texobj(val)
{
	if (val = null || val = 0 || val = project_pack_res)
		return null
	
	return val
}
