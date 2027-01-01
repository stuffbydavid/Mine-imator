/// @desc Returns the control basis for the selected transformation space.

function view_control_get_matrix(scale = false)
{
	var mat;
	if (transform_space = e_transform_space.GLOBAL)
		mat = matrix_copy(MAT_IDENTITY)
	else if (transform_space = e_transform_space.LOCAL)
		mat = matrix_copy(tl_edit.matrix_rotation)
	else if (scale && tl_edit.scale_resize)
		mat = matrix_copy(tl_edit.matrix_rotation)
	else if (!tl_edit.inherit_position)
		mat = matrix_copy(MAT_IDENTITY)
	else
		mat = matrix_copy(tl_edit.matrix_parent_rotation)

	mat[MAT_X] = tl_edit.matrix[MAT_X]
	mat[MAT_Y] = tl_edit.matrix[MAT_Y]
	mat[MAT_Z] = tl_edit.matrix[MAT_Z]

	return mat
}
