/// @desc Applies the armor editor changes.

function popup_armor_editor_confirm()
{
	var copy = popup_current.armor_edit_preview;
	if (popup_current.armor_edit = bench_settings)
	{
		for (var i = 0; i < array_length(copy.model_state); i += 2)
			if (state_vars_get_value(bench_settings.model_state, copy.model_state[i]) != copy.model_state[i + 1])
				asset_picker_set_state(copy.model_state[i], copy.model_state[i + 1])

		asset_picker_state_map[?mc_assets.model_name_map[?copy.model_name]] = array_copy_1d(copy.model_state)

		with (bench_settings)
		{
			model_state = array_copy_1d(copy.model_state)
			armor_array = array_copy_1d(copy.armor_array)
			temp_update_model()
			temp_update_model_part()
			temp_update_model_shape()
			model_shape_update_color()
		}
		
		bench_settings.preview.update = true
	}
	else
	{
		obj_edit = popup_current.armor_edit
		if (obj_edit.type = e_temp_type.MODEL_PART)
			action_lib_model_part_model_state(copy.model_state, copy.armor_array)
		else
			action_lib_model_state(copy.model_state, copy.armor_array)
	}

	popup_close()
}
