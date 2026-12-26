function app_place_cancel()
{
	if (place_selection)
	{
		app_place_stop_selection(false)
		return 0
	}

	if (place_block && place_block_data != null)
	{
		with (place_tl)
			tl_apply_place_block(app.place_block_source, app.place_hobj, false)

		place_block_data = null
	}

	if (place_tl.parent != place_tl_parent)
	{
		with (place_tl)
			tl_set_parent(app.place_tl_parent, app.place_tl_parent_index, true)
		tl_update_list()
	}

	with (place_hobj)
	{
		tl_value_set_vec3(e_value.POS_X, vec3(0), true)
		tl_value_set_vec3(e_value.ROT_X, vec3(0), true)
		tl_value_set_vec3(e_value.SCA_X, vec3(1), true)
	}

	with (place_tl)
	{
		tl_value_set_vec3(e_value.POS_X, vec3(0))
		tl_value_set_vec3(e_value.POS_X, vec3(0), true)
		tl_value_set_vec3(e_value.ROT_X, vec3(0))
		tl_value_set_vec3(e_value.ROT_X, vec3(0), true)
		tl_value_set_vec3(e_value.SCA_X, vec3(1))
		tl_value_set_vec3(e_value.SCA_X, vec3(1), true)
		update_matrix = true
	}

	tl_update_matrix()
	
	render_samples = -1
	view_changed()
	
	app_place_stop()
}
