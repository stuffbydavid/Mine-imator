/// @desc Called by the destroy event of a resource.

function res_event_destroy()
{
	// Free single model texture
	if (model_texture != null)
		texture_free(model_texture)
	
	// Free multiple model textures
	if (model_texture_map != null)
	{
		var key = ds_map_find_first(model_texture_map);
		while (!is_undefined(key))
		{
			texture_free(model_texture_map[?key])
			key = ds_map_find_next(model_texture_map, key)
		}
		ds_map_destroy(model_texture_map)
	}
	
	if (model_texture_material_map != null)
	{
		var key = ds_map_find_first(model_texture_material_map);
		while (!is_undefined(key))
		{
			texture_free(model_texture_material_map[?key])
			key = ds_map_find_next(model_texture_material_map, key)
		}
		ds_map_destroy(model_texture_material_map)
	}
	
	if (model_texture_normal_map != null)
	{
		var key = ds_map_find_first(model_texture_normal_map);
		while (!is_undefined(key))
		{
			if (model_texture_normal_map[?key] != null)
				texture_free(model_texture_normal_map[?key])
			key = ds_map_find_next(model_texture_normal_map, key)
		}
		ds_map_destroy(model_texture_normal_map)
	}
	
	// Free shape vertex buffers
	if (model_shape_vbuffer_map != null)
	{
		var key = ds_map_find_first(model_shape_vbuffer_map);
		while (!is_undefined(key))
		{
			if (instance_exists(key) && key.vbuffer_default != model_shape_vbuffer_map[?key]) // Don't clear default buffers
				vbuffer_destroy(model_shape_vbuffer_map[?key])
			
			key = ds_map_find_next(model_shape_vbuffer_map, key)
		}
		ds_map_destroy(model_shape_vbuffer_map)
	}
	
	if (model_shape_alpha_map != null)
		ds_map_destroy(model_shape_alpha_map)
	
	// Free block textures
	for (var size = 0; size < e_block_sheet.static_amount; size++)
	{
		if (block_sheet_texture[size] != null)
			texture_free(block_sheet_texture[size])
		if (block_sheet_texture_material[size] != null)
			texture_free(block_sheet_texture_material[size])
		if (block_sheet_texture_normal[size] != null)
			texture_free(block_sheet_texture_normal[size])
	}
	
	if (block_sheet_texture[e_block_sheet.ANIMATED] != null)
		for (var f = 0; f < minecraft_block_animated_sheet_frame_count; f++)
			texture_free(block_sheet_texture[e_block_sheet.ANIMATED][f])
	
	if (block_sheet_texture_material[e_block_sheet.ANIMATED] != null)
		for (var f = 0; f < minecraft_block_animated_sheet_frame_count; f++)
			if (block_sheet_texture_material[e_block_sheet.ANIMATED][f] != null)
				texture_free(block_sheet_texture_material[e_block_sheet.ANIMATED][f])
	
	if (block_sheet_texture_normal[e_block_sheet.ANIMATED] != null)
		for (var f = 0; f < minecraft_block_animated_sheet_frame_count; f++)
			if (block_sheet_texture_normal[e_block_sheet.ANIMATED][f] != null)
				texture_free(block_sheet_texture_normal[e_block_sheet.ANIMATED][f])
	
	if (block_sheet_depth_list != null)
		ds_list_destroy(block_sheet_depth_list)
	
	if (block_sheet_ani_depth_list != null)
		ds_list_destroy(block_sheet_ani_depth_list)
	
	if (block_preview_texture != null)
		texture_free(block_preview_texture)

	if (block_texture_custom_list != null)
		ds_list_destroy(block_texture_custom_list)

	if (block_texture_ani_custom_list != null)
		ds_list_destroy(block_texture_ani_custom_list)

	if (block_texture_slot_map != null)
		ds_map_destroy(block_texture_slot_map)

	if (block_json_map != null)
		ds_map_destroy(block_json_map)

	if (block_json_hash_map != null)
		ds_map_destroy(block_json_hash_map)

	res_clear_pack_block_models()

	if (block_model_file_map != null)
	{
		var path = ds_map_find_first(block_model_file_map);
		while (!is_undefined(path))
		{
			with (block_model_file_map[?path])
				instance_destroy()
			path = ds_map_find_next(block_model_file_map, path)
		}
		ds_map_destroy(block_model_file_map)
	}

	if (block_json_affected != null)
		ds_map_destroy(block_json_affected)
	
	block_meshes_destroy()
	
	// Free items
	for (var size = 0; size < e_item_sheet.amount; size++)
	{
		if (item_sheet_texture[size] != null)
			texture_free(item_sheet_texture[size])

		if (item_sheet_texture_material[size] != null)
			texture_free(item_sheet_texture_material[size])

		if (item_sheet_texture_normal[size] != null)
			texture_free(item_sheet_texture_normal[size])
	}
	
	// Free misc
	if (colormap_grass_texture != null)
		texture_free(colormap_grass_texture)
	
	if (colormap_foliage_texture != null)
		texture_free(colormap_foliage_texture)
	
	if (colormap_dry_foliage_texture != null)
		texture_free(colormap_dry_foliage_texture)
	
	if (particles_texture[0] != null)
		texture_free(particles_texture[0])
	
	if (particles_texture[1] != null)
		texture_free(particles_texture[1])
	
	if (sun_texture != null)
		texture_free(sun_texture)
	
	for (var i = 0; i < 8; i++)
		if (moon_textures[i] != null)
			texture_free(moon_textures[i])
	
	//if (moonphases_texture != null)
	//{
	//	texture_free(moonphases_texture)
	//	for (var t = 0; t < 8; t++)
	//		texture_free(moon_texture[t])
	//}
	
	if (clouds_texture != null)
		texture_free(clouds_texture)
	
	if (glint_armor_texture != null)
		texture_free(glint_armor_texture)
	
	if (glint_item_texture != null)
		texture_free(glint_item_texture)
	
	// Free texture
	if (texture != null)
		texture_free(texture)
	
	// Free font
	if (font_exists(font))
		font_delete(font)
	
	if (font_exists(font_preview))
		font_delete(font_preview)
	
	if (font_exists(font_no_aa))
		font_delete(font_no_aa)
	
	// Free sound
	if (sound_index != null)
		audio_free_buffer_sound(sound_index)
	
	if (sound_buffer != null)
		buffer_delete(sound_buffer)

	if (!is_cpp() && type = e_res_type.SOUND && minecraft_hash != "" && creator = app.bench_settings)
		file_delete_lib(file_directory_get() + filename)
	
	// Free blocks
	if (ds_map_valid(scenery_block_map))
		ds_map_destroy(scenery_block_map)
	
	if (ds_map_valid(scenery_tl_types_count_map))
		ds_map_destroy(scenery_tl_types_count_map)

	if (scenery_tl_list != null)
	{
		for (var i = 0; i < ds_list_size(scenery_tl_list); i++)
			with (scenery_tl_list[|i])
				instance_destroy()
		
		ds_list_destroy(scenery_tl_list)
	}
	
	if (model_block_map != null)
	{
		var key = ds_map_find_first(model_block_map);
		while (!is_undefined(key))
		{
			vbuffer_destroy(model_block_map[?key])
			key = ds_map_find_next(model_block_map, key)
		}
		
		ds_map_destroy(model_block_map)
	}
	
	// Clear references and update counters
	with (obj_template)
	{
		if (model = other.id)
			model = null
		
		if (model_tex = other.id)
			model_tex = project_pack_res
		
		if (model_tex_material = other.id)
			model_tex_material = project_pack_res
		
		if (model_tex_normal = other.id)
			model_tex_normal = project_pack_res
		
		if (item_tex = other.id)
		{
			item_tex = project_pack_res
			render_generate_item()
		}
		
		if (item_tex_material = other.id)
			item_tex_material = project_pack_res
		
		if (item_tex_normal = other.id)
			item_tex_normal = project_pack_res
		
		if (block_tex = other.id)
			block_tex = project_pack_res
		
		if (block_tex_material = other.id)
			block_tex_material = project_pack_res
		
		if (block_tex_normal = other.id)
			block_tex_normal = project_pack_res
		
		if (scenery = other.id) 
			scenery = null
		
		if (shape_tex = other.id)
			shape_tex = null
		
		if (shape_tex_material = other.id)
			shape_tex_material = null
		
		if (shape_tex_normal = other.id)
			shape_tex_normal = null
		
		if (text_font = other.id)
			text_font = project_pack_res
	}
	
	with (app.bench_settings)
	{
		if (model = other.id)
			model = null
		
		if (model_tex = other.id)
			model_tex = project_pack_res
			
		if (model_tex_material = other.id)
			model_tex_material = project_pack_res
			
		if (model_tex_normal = other.id)
			model_tex_normal = project_pack_res
		
		if (item_tex = other.id)
		{
			item_tex = project_pack_res
			render_generate_item()
		}
		
		if (item_tex_material = other.id)
		{
			item_tex_material = project_pack_res
			render_generate_item()
		}
		
		if (item_tex_normal = other.id)
		{
			item_tex_normal = project_pack_res
			render_generate_item()
		}
		
		if (block_tex = other.id)
			block_tex = project_pack_res
		
		if (block_tex_material = other.id)
			block_tex_material = project_pack_res
		
		if (block_tex_normal = other.id)
			block_tex_normal = project_pack_res
		
		if (shape_tex = other.id)
			shape_tex = null
		
		if (shape_tex_material = other.id)
			shape_tex_material = null
		
		if (shape_tex_normal = other.id)
			shape_tex_normal = null
		
		if (text_font = other.id)
			text_font = project_pack_res
		
		if (scenery = other.id)
			scenery = null
	}
	
	with (obj_particle_type)
	{
		if (sprite_tex = other.id)
			sprite_tex = project_pack_res
		
		if (sprite_template_tex = other.id)
			sprite_template_tex = project_pack_res
	}
	
	with (obj_keyframe)
	{
		if (value[e_value.TEXTURE_OBJ] = other.id)
			value[e_value.TEXTURE_OBJ] = null
		
		if (value[e_value.TEXTURE_MATERIAL_OBJ] = other.id)
			value[e_value.TEXTURE_MATERIAL_OBJ] = null
		
		if (value[e_value.TEXTURE_NORMAL_OBJ] = other.id)
			value[e_value.TEXTURE_NORMAL_OBJ] = null
		
		if (value[e_value.SOUND_OBJ] = other.id)
			value[e_value.SOUND_OBJ] = null
		
		if (value[e_value.TEXT_FONT] = other.id)
			value[e_value.TEXT_FONT] = null
	}
	
	with (obj_timeline)
	{
		if (value[e_value.TEXTURE_OBJ] = other.id)
			value[e_value.TEXTURE_OBJ] = null
		
		if (value[e_value.TEXTURE_MATERIAL_OBJ] = other.id)
			value[e_value.TEXTURE_MATERIAL_OBJ] = null
		
		if (value[e_value.TEXTURE_NORMAL_OBJ] = other.id)
			value[e_value.TEXTURE_NORMAL_OBJ] = null
		
		if (value_inherit[e_value.TEXTURE_OBJ] = other.id)
			update_matrix = true
		
		if (value_inherit[e_value.TEXTURE_MATERIAL_OBJ] = other.id)
			update_matrix = true
		
		if (value_inherit[e_value.TEXTURE_NORMAL_OBJ] = other.id)
			update_matrix = true
		
		if (value[e_value.SOUND_OBJ] = other.id)
			value[e_value.SOUND_OBJ] = null
		
		if (value_inherit[e_value.SOUND_OBJ] = other.id)
			update_matrix = true
		
		if (value[e_value.TEXT_FONT] = other.id)
			value[e_value.TEXT_FONT] = null
		
		if (value_inherit[e_value.TEXT_FONT] = other.id)
			update_matrix = true
		
		if (glint_tex = other.id)
			glint_tex = project_pack_res

		if (has_model_tex && part_of = null)
		{
			if (model_tex = other.id)
				model_tex = project_pack_res

			if (model_tex_material = other.id)
				model_tex_material = project_pack_res

			if (model_tex_normal = other.id)
				model_tex_normal = project_pack_res
		}
		else if (has_block_tex && part_of = null)
		{
			if (block_tex = other.id)
				block_tex = project_pack_res

			if (block_tex_material = other.id)
				block_tex_material = project_pack_res

			if (block_tex_normal = other.id)
				block_tex_normal = project_pack_res
		}
		else if (part_of = null && !has_temp && type = e_tl_type.TEXT && text_font = other.id)
			text_font = project_pack_res
	}
	
	with (app)
	{
		if (env_background_image = other.id)
			env_background_image = null
		
		if (env_sky_sun_tex = other.id)
			env_sky_sun_tex = project_pack_res
		
		if (env_sky_moon_tex = other.id)
			env_sky_moon_tex = project_pack_res
		
		if (env_sky_clouds_tex = other.id)
			env_sky_clouds_tex = project_pack_res
		
		if (env_ground_tex = other.id)
		{
			env_ground_tex = project_pack_res
			env_ground_update_texture()
		}
		
		if (env_ground_tex_material = other.id)
		{
			env_ground_tex_material = project_pack_res
			env_ground_update_texture_material()
		}
		
		if (env_ground_tex_normal = other.id)
		{
			env_ground_tex_normal = project_pack_res
			env_ground_update_texture_normal()
		}

	}

	// Remove from resource browser
	if (ds_list_find_index(app.res_list.list, id) >= 0 ||
		ds_list_find_index(app.bench_settings.project_res_list.list, id) >= 0 ||
		ds_list_find_index(app.bench_settings.project_all_list.list, id) >= 0)
	{
		res_remove_lists()

		if (type = e_res_type.SOUND && app.bench_settings.sound_list_current = app.bench_settings.project_sounds_list)
			with (app)
				action_bench_sound_source("project")
	}
	
	// Clear block picker textures
	res_clear_asset_picker_textures()

	// Free texture page
	res_clear_pack_res_textures()
	
	if (pack_res_texture_map != null)
	{
		ds_map_destroy(pack_res_texture_map)
		pack_res_texture_map = null
	}
	
	if (pack_sprite_texture_map != null)
	{
		var key = ds_map_find_first(pack_sprite_texture_map);
		while (!is_undefined(key))
		{
			texture_free(pack_sprite_texture_map[?key])
			key = ds_map_find_next(pack_sprite_texture_map, key)
		}
		
		ds_map_destroy(pack_sprite_texture_map)
	}
	
	if (render_pack_current = id)
		render_pack_current = null
	
	if (pack_texture_page >= 0)
		texture_page_destroy(pack_texture_page)
}
