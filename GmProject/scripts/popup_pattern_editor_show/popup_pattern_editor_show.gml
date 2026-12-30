/// @arg object

function popup_pattern_editor_show(obj)
{
	if (obj.object_index != obj_bench_settings)
		obj_edit = obj

	with (popup_pattern_editor)
	{
		preview.zoom = .6
		preview.goalzoom = .6
		preview.xyangle = 235
		preview.zangle = 0
		
		pattern_edit = obj
		
		// Copy template
		with (pattern_edit)
		{
			if (instance_exists(other.pattern_edit_preview) || other.pattern_edit_preview != null)
			{
				with (other.pattern_edit_preview)
					temp_event_destroy()
			}
			else
			{
				temp_creator = other.id
				other.pattern_edit_preview = new_obj(obj_template)
				
				with (other.pattern_edit_preview)
					temp_event_create()
				
				temp_creator = app
			}
			
			temp_copy(other.pattern_edit_preview, false)
			
			with (other.pattern_edit_preview)
			{
				temp_update_model(false, false)
				temp_update_model_shape()
			}
		}
		
		preview.select = pattern_edit_preview
		preview.last_select = pattern_edit_preview
		
		ds_list_clear(pattern_list_edit)
		ds_list_clear(pattern_color_list_edit)
		
		for (var i = 0; i < array_length(obj.pattern_pattern_list); i++)
			ds_list_add(pattern_list_edit, obj.pattern_pattern_list[i])
		
		for (var i = 0; i < array_length(obj.pattern_color_list); i++)
			ds_list_add(pattern_color_list_edit, obj.pattern_color_list[i])
		
		var res;
		if (res_eval(pattern_edit.model_tex).type = e_res_type.SKIN)
			res = mc_res
		else
			res = res_eval(pattern_edit.model_tex)
		
		pattern_edit_preview.model_tex = res
		
		// Generate pattern sprites
		if (pattern_resource != res || array_length(pattern_sprites) = 0)
		{
			// Clear previous patterns
			for (var i = 0; i < array_length(pattern_sprites); i++)
				texture_free(pattern_sprites[i])
			
			pattern_sprites = []
			
			// Create new pattern sprites
			res_ratio = ceil(sprite_get_width(res.model_texture_map[?"entity/banner/banner_base"]) / sprite_get_width(mc_res.model_texture_map[?"entity/banner/banner_base"]))
			
			shader_mask = (res.pack_format < e_minecraft_pack.FORMAT_115)
			for (var i = 0; i < ds_list_size(minecraft_pattern_list); i++)
			{
				var bannername = minecraft_pattern_list[|i];
				array_add(pattern_sprites, texture_create_crop(res.model_texture_map[?"entity/banner/" + bannername], res_ratio, res_ratio, 20 * res_ratio, 40 * res_ratio, true, false))
			}
			shader_mask = false
			
			// Crop texture
			array_add(pattern_sprites, texture_create_crop(res.model_texture_map[?"entity/banner/banner_base"], res_ratio, res_ratio, 20 * res_ratio, 40 * res_ratio, true, false))
			
			pattern_resource = res
		}
		
		update = true
		preview.update = true
	}
	
	popup_show(popup_pattern_editor)
}
