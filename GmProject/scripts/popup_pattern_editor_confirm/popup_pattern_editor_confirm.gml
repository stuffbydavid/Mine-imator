/// @desc Applies the pattern editor changes.

function popup_pattern_editor_confirm()
{
	if (popup_current.pattern_edit.object_index = obj_bench_settings)
	{
		popup_current.pattern_edit.pattern_pattern_list = ds_list_create_array(popup_current.pattern_list_edit)
		popup_current.pattern_edit.pattern_color_list = ds_list_create_array(popup_current.pattern_color_list_edit)
		popup_current.pattern_edit.pattern_base_color = popup_current.pattern_edit_preview.pattern_base_color

		array_add(pattern_update, popup_current.pattern_edit)

		bench_settings.preview.update = true
	}
	else
		action_lib_model_pattern(popup_current.pattern_edit_preview.pattern_base_color, ds_list_create_array(popup_current.pattern_list_edit), ds_list_create_array(popup_current.pattern_color_list_edit))

	popup_close()
}
