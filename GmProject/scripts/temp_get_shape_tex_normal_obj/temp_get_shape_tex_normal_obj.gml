/// @desc Returns the object whose texture to use when rendering instances of the template.
/// A value (id) is supplied from a keyframe, if none is available then it is null.
/// @arg value

function temp_get_shape_tex_normal_obj(val)
{
	if (val = 0) // None
		return null
	
	if (val = null || val = project_pack_res) // Default
		return shape_tex_normal = project_pack_res ? null : shape_tex_normal
	
	if (val.texture != null)
		return val
	
	return null
}
