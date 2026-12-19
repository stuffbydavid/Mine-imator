/// @desc Returns the normalized vector area normal of a quad, or the fallback for a zero-area quad.
/// @arg a
/// @arg b
/// @arg c
/// @arg d
/// @arg fallback

function model_shape_quad_normal(a, b, c, d, fallback)
{
	var normal = vec3_cross(vec3_sub(c, a), vec3_sub(d, b));
	if (vec3_length(normal) < 0.000001)
		return fallback
	
	return vec3_normalize(normal)
}
