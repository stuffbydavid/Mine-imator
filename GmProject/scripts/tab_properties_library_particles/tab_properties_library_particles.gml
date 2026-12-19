function tab_properties_library_particles()
{
	// Advanced mode only
	if (!setting_advanced_mode)
		return 0
	
	tab_control_button_label()
			
	if (draw_button_label("library/particle_editor_open", dx + dw / 2, dy, null, null, e_button.NORMAL, null, e_anchor.CENTER))
	{
		if (object_editor.show && obj_edit = temp_edit)
			tab_close(object_editor)
		else
		{
			obj_edit = temp_edit
			tab_object_editor_update_ptype_list()
			tab_show(object_editor, true)
		}
	}
			
	if (object_editor.show && obj_edit = temp_edit)
		current_microani.active.value = true
			
	tab_next()
}
