/// @desc Returns the normalized vector area normal of a quad, or the fallback for a zero-area quad.
/// @arg point1
/// @arg point2
/// @arg point3
/// @arg point4
/// @arg fallback

function model_shape_quad_normal(a, b, c, d, fallback)
{
	var normal = vec3_cross(vec3_sub(c, a), vec3_sub(d, b));
	if (vec3_length(normal) < 0.000001)
		return fallback
	
	return vec3_normalize(normal)
}
