/// @desc Captures the initial scale values in the selected control space.

function view_control_scale_begin()
{
	with (tl_edit)
		app.view_control_value_scale = tl_value_get_vec3(e_value.SCA_X)
	
	if (transform_space = e_transform_space.GLOBAL)
	{
		var mat = tl_edit.matrix;
		for (var i = X; i <= Z; i++)
			view_control_value_scale[i] = sqrt(sqr(mat[i]) + sqr(mat[4 + i]) + sqr(mat[8 + i]))
	}

	ds_map_clear(view_control_scale_values)
	
	view_control_history_started = false
}
