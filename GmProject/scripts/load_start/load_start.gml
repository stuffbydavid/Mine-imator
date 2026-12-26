function load_start(object, script)
{
	// Keep the active resource and its popup until loading finishes or is cancelled
	if (script = res_load_start && popup_loading.load_object != null &&
		popup_loading.load_script != null && popup_loading.load_script != res_load_start)
		return 0

	// Start the highest-priority resource
	if (script = res_load_start)
		object = ds_priority_find_max(load_queue)

	if (popup_current != popup_loading)
	{
		popup_current = popup_loading
		popup_ani = 0
		popup_ani_type = "show"
	}
	
	if (popup_current = popup_loading && popup_ani != 1)
		popup_current.load_amount = ds_priority_size(load_queue)

	window_busy = "popup/" + popup_current.name
	
	with (popup_loading)
	{
		caption = ""
		text = ""
		progress = 0
		load_object = object
		load_script = script
		load_wait = false
	}

	// Show resource name before the first loading frame
	with (object)
	{
		if (type = e_res_type.FROM_WORLD)
			other.popup_loading.caption = world_name
		else
			other.popup_loading.caption = filename

		switch (type)
		{
			case e_res_type.SCHEMATIC:
			case e_res_type.FROM_WORLD:
				other.popup_loading.text = text_get("load_scenery/open")
				break
			
			case e_res_type.SOUND:
				other.popup_loading.text = text_get("load_audio/read")
				break
			
			case e_res_type.PACK:
			{
				if (!load_reload && file_exists_lib(packcache_directory + filename + ".packcache"))
					other.popup_loading.text = text_get("load_pack/cache")
				else
					other.popup_loading.text = text_get("load_pack/unzip")
				break
			}
		
			case e_res_type.PACK_UNZIPPED:
				other.popup_loading.text = text_get("load_pack/unzip")
				break
		}
	}
}
