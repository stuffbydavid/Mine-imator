/// @desc Updates an armor setting in the editor's private copy.

function action_armor_editor(value)
{
	var temp = popup_armor_editor.armor_edit_preview;
	temp.armor_array[menu_armor_piece + menu_armor_piece_data] = value

	if (menu_armor_piece_data = 0)
	{
		state_vars_set_value(temp.model_state, armor_parts[menu_armor_piece div 4], value)
		
		with (temp)
		{
			temp_update_model()
			temp_update_model_part()
			temp_update_model_shape()
		}
	}
	else
		array_add(armor_update, temp)

	popup_armor_editor.preview.update = true
}
