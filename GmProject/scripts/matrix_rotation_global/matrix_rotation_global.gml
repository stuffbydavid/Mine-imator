/// @desc Returns the rotation of the matrix in degrees, ignoring scale.
/// @arg matrix

function matrix_rotation_global(mat)
{
	var rotmat, angle;
	rotmat = matrix_copy(mat)
	matrix_remove_scale(rotmat)
	angle = matrix_angle(rotmat)
	
	return vec3(radtodeg(angle[X]), radtodeg(angle[Y]), radtodeg(angle[Z]))
}
