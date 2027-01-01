/// @desc Discards block settings or cancels the pending scenery import.

function action_block_settings_cancel()
{
	var popup, res, hobj, loading, created, replaced, groundshow;
	popup = popup_block_settings

	// Keep the contents available until the close animation finishes
	if (popup_ani_type != "hide" || popup_ani > 0)
	{
		popup.close_script = action_block_settings_cancel
		popup_switch_to = null
		popup_switch_from = null
		
		window_busy = ""
		window_focus = ""
		
		popup_ani_type = "hide"
		app_mouse_clear()
		
		return 0
	}

	res = popup.resource
	hobj = popup.create_hobj
	loading = (popup.during_load && res != null && !res.ready)
	created = (popup.create_tl != null)
	replaced = (loading && res.replaced)
	groundshow = env_ground_show

	// Only cancel the import action attached to this pending load
	if (loading && hobj = null)
		hobj = res.scenery_import_hobj

	// Keep existing project scenery when loading without a new import action
	if (loading && hobj = null)
	{
		popup.tl_all_types = res.scenery_tl_all_types
		popup.tl_types = array_copy_1d(res.scenery_tl_types)
		action_block_settings_confirm()
		return 0
	}

	// Prevent creation callbacks from starting placement after cancellation
	popup.close_script = null
	popup.create_tl = null
	popup.create_hobj = null
	popup.create_place = false
	
	place_tl_render = true

	if (loading && !replaced)
	{
		with (mc_builder)
		{
			builder_done()
			block_tl_list = null
			block_tl_types = null
		}
	}

	// Reuse the creation action's cleanup and remove its history entry
	if (hobj != null)
	{
		if (!replaced)
			popup.resource = null
		popup_loading.close_script = null

		if (created || (loading && !replaced))
		{
			file_delete_lib(project_folder + "/" + res.filename)
			file_delete_lib(project_folder + "/" + res.filename + ".meshcache")
		}

		history_data = hobj
		history_undo = true
		
		script_execute(hobj.script)
		
		history_undo = false
		history_data = null
		
		if (loading)
			env_ground_show = groundshow

		for (var h = history_pos; h < history_amount; h++)
		{
			if (history[h] != hobj)
				continue

			for (var i = h; i < history_amount - 1; i++)
				history[i] = history[i + 1]
			
			history_amount--
			
			break
		}

		with (hobj)
		{
			with (obj_history_save)
				if (self.hobj = other.id)
					instance_destroy()

			instance_destroy()
		}

		tl_update_list()
		tl_update_matrix()
		
		app_update_tl_edit()
		project_update_counts()
		
		history_resource_update = true
	}

	// Continue loading the remaining imports instead of resuming the cancelled one
	if (loading)
	{
		if (replaced)
		{
			// Finish the replacement without keeping the additional template and timeline
			popup.tl_all_types = res.scenery_tl_all_types
			popup.tl_types = array_copy_1d(res.scenery_tl_types)
			action_block_settings_confirm()
		}
		else
		{
			popup_current = null
			load_next(res)
		}
	}
	else if (created)
		action_bench_schematic_select(bench_settings.schematic_selected)

	view_changed()
}
