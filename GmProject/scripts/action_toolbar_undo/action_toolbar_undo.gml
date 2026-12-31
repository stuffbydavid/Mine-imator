function action_toolbar_undo()
{
	if (history_pos = history_amount)
		return 0
	
	if (settings_menu_name = "colorpicker")
	{
		settings_menu_ani_type = "hide"
		window_busy = window_busy_base()
		window_focus = ""
	}
	
	action_tl_play_break()
	
	var oldtemp = temp_edit;
	
	history_data = history[history_pos]
	temp_edit = save_id_find(history_data.save_temp_edit)
	obj_edit = save_id_find(history_data.save_obj_edit)
	ptype_edit = save_id_find(history_data.save_ptype_edit)
	tl_edit = save_id_find(history_data.save_tl_edit)
	res_edit = save_id_find(history_data.save_res_edit)
	axis_edit = history_data.save_axis_edit
	biome_color_edit = history_data.save_biome_color_edit
	renderer_edit = history_data.save_renderer_edit
	render_preset_edit = history_data.save_render_preset_edit
	save_id_seed = history_data.save_save_id_seed
	
	log("Undo", script_get_name(history_data.script))
	
	history_undo = true
	
	if (history_data.save_set_var)
		script_execute(history_data.script, history_data.old_value, false)
	else
		script_execute(history_data.script)

	if (obj_edit = null)
		obj_edit = save_id_find(history_data.save_obj_edit)
	
	if (temp_edit != null && (!instance_exists(temp_edit) || temp_edit.object_index = obj_timeline))
		temp_edit = instance_exists(oldtemp) ? oldtemp : null
	
	history_undo = false
	
	history_pos++
	history_resource_update = true
	
	render_samples = -1
	render_world_changed()
	
	project_update_counts()
}
