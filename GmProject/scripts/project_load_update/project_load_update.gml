/// @desc Update program after reading a file.

function project_load_update()
{
	// Load resources
	with (obj_resource)
		if (loaded)
			res_load()
	
	with (mc_res)
		res_update_colors()
	
	if (ds_priority_size(load_queue) > 0)
		load_start(ds_priority_find_max(load_queue), res_load_start)
	
	else if (popup_current != null)
		popup_close()
	
	// Legacy cameras
	if (load_format < e_project.FORMAT_210)
		with (obj_timeline)
			if (loaded && type = e_tl_type.CAMERA && is_array(legacy_camera_effect_available))
				project_load_legacy_camera()
	
	// Update sky
	if (env_loaded)
	{
		env_sky_update_clouds()
		env_ground_update_texture()
		env_ground_update_texture_material()
		env_ground_update_texture_normal()
	}
	
	// Update scenery parts
	with (obj_timeline)
		if (loaded && (part_of != null ||
			(!has_temp && (type = e_tl_type.BLOCK || type = e_tl_type.SPECIAL_BLOCK))))
			tl_update_scenery_part()

	// Update templates and timelines
	with (obj_template)
	{
		if (!loaded)
			continue
		
		temp_update()
		
		if (type = e_temp_type.CHARACTER || type = e_temp_type.EQUIPMENT || type = e_temp_type.SPECIAL_BLOCK || type = e_temp_type.MODEL || type = e_temp_type.MODEL_PART)
		{
			if (load_format >= e_project.FORMAT_110_PRE_1 && !load_update_tree)
				temp_update_model_timeline_parts()
			else
				temp_update_model_timeline_tree()
		}
		
		if (pattern_type != "")
			array_add(pattern_update, id)
		
		temp_update_armor(id)
	}

	tl_update_list()
	
	with (obj_timeline)
	{
		if (!loaded)
			continue

		// Restore model part tool defaults after binding the loaded model
		if (type = e_tl_type.MODEL_PART && part_of != null && model_part != null)
			show_tool_position = model_part.show_position
		
		// Restore custom depth where legacy timelines used it for transparency
		if (load_format < e_project.FORMAT_210)
		{
			render_depth_custom = (render_depth != 0)
			
			if (!render_depth_custom)
			{
				for (var i = 0; i < ds_list_size(keyframe_list); i++)
				{
					if (keyframe_list[|i].value[e_value.ALPHA] < 1)
					{
						render_depth_custom = true
						break
					}
				}
			}
		}

		// Convert legacy bending
		if (load_format < e_project.FORMAT_113 && model_part != null && model_part.bend_part != null)
		{
			var legacyaxis;
			for (legacyaxis = X; legacyaxis <= Z; legacyaxis++)
				if (model_part.bend_axis[legacyaxis])
					break
			
			for (var i = 0; i < ds_list_size(keyframe_list); i++)
			{
				with (keyframe_list[|i])
				{
					value[e_value.BEND_ANGLE_X + legacyaxis] = value[e_value.BEND_ANGLE_LEGACY]
					value[e_value.BEND_ANGLE_LEGACY] = 0
				}
			}
		}
		
		// Set item slot if item name is set
		if (type = e_tl_type.ITEM)
		{
			for (var i = 0; i < ds_list_size(keyframe_list); i++)
			{
				with (keyframe_list[|i])
				{
					if (value[e_value.ITEM_NAME] != "")
						value[e_value.ITEM_SLOT] = minecraft_assets_texture_picker_slot_find(value[e_value.ITEM_NAME], mc_assets.item_texture_list)
					
					if (value[e_value.ITEM_SLOT] < 0)
						value[e_value.ITEM_SLOT] = minecraft_assets_texture_picker_slot_find(default_item, mc_assets.item_texture_list)
				}
			}
		}
		
		// Update
		tl_update()
		tl_update_values()
		
		// Animate scenery
		if (type = e_tl_type.SCENERY && temp.scenery != null && load_format < e_project.FORMAT_110_PRE_1)
		{
			if (temp.scenery.ready)
				tl_scenery_animate()
			else
				scenery_animate = true
		}
		
		if (pattern_type != "")
			array_add(pattern_update, id)
	}
	
	// Update paths
	with (obj_timeline)
	{
		if (type = e_tl_type.PATH)
			tl_update_path()
	}
	
	with (obj_particle_type)
		if (loaded)
			ptype_update_sprite_vbuffers()
	
	app.update_matrix = true
	tl_update_length()
	tl_update_matrix()
	
	project_update_counts()
}
