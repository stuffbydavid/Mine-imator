/// @arg object

function popup_armor_editor_show(obj)
{
	if (obj != bench_settings)
		obj_edit = obj

	with (popup_armor_editor)
	{
		with (preview)
		{
			preview_reset_view()
			fov = 25
			xy_lock = true
			zoom = 0.5
			goalzoom = 0.5
		}
		
		armor_edit = obj

		// Reuse a private copy without sharing generated armor textures
		if (!instance_exists(armor_edit_preview))
		{
			temp_creator = id
			armor_edit_preview = new_obj(obj_template)
			temp_creator = app
		}

		with (armor_edit_preview)
		{
			for (var i = 0; i < 4; i++)
				texture_free(armor_skin_array[i])
			armor_skin_array = [ null, null, null, null ]
		}

		with (obj)
			temp_copy(other.armor_edit_preview, false)

		with (armor_edit_preview)
		{
			creator = other.id
			armor_array = array_copy_1d(obj.armor_array)
			temp_update_model()
			temp_update_model_part()
			temp_update_model_shape()
		}
		
		preview.select = armor_edit_preview
		preview.last_select = armor_edit_preview
	}
	
	popup_show(popup_armor_editor)
}
