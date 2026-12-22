function tab_frame_editor_texture_normal()
{
	var tex, texobj;
	content_name = ""
	tex = null
	
	// Get material texture
	if (tl_edit.value_type[e_value_type.MATERIAL_TEXTURE] && (tl_edit.temp != null || tl_edit.type = e_tl_type.STRUCTURE))
	{
		switch (tl_edit.type)
		{
			case e_tl_type.CHARACTER:
			case e_tl_type.EQUIPMENT:
			case e_tl_type.SPECIAL_BLOCK:
			case e_tl_type.MODEL:
			case e_tl_type.MODEL_PART:
			{
				content_name = "frame_editor/" + tl_type_name_list[|tl_edit.type] + "_tex_normal"
				
				var modelfile = tl_edit.temp.model_file;
				if (tl_edit.type = e_temp_type.MODEL_PART)
					modelfile = tl_edit.model_part
				
				with (tl_edit.temp)
				{
					texobj = temp_get_model_tex_normal_obj(tl_edit.value[e_value.TEXTURE_NORMAL_OBJ])
					tex = temp_get_model_tex_normal_preview(texobj, modelfile)
				}
				
				break
			}
			
			case e_tl_type.BLOCK:
			case e_tl_type.SCENERY:
			case e_tl_type.STRUCTURE:
			{
				content_name = "frame_editor/block_tex_normal"
				
				var texsource = tl_edit.temp;
				if (tl_edit.type = e_tl_type.STRUCTURE)
					texsource = tl_edit

				with (texsource)
					texobj = temp_get_block_tex_normal_obj(tl_edit.value[e_value.TEXTURE_NORMAL_OBJ])
				
				tex = texobj.block_preview_texture
				
				break
			}
			
			case e_tl_type.ITEM:
			{
				content_name = "frame_editor/item_tex_normal"
				
				texobj = tl_edit.value[e_value.TEXTURE_NORMAL_OBJ]
				
				if (texobj = null)
					texobj = tl_edit.temp.item_tex_normal
				
				texobj = res_eval(texobj)
				tex = texobj.block_preview_texture
				
				if (tex = null)
					tex = texobj.texture
				
				break
			}
			
			case e_tl_type.TEXT:
				break // Text doesn't use textures
			
			default: // Shapes
			{
				content_name = "frame_editor/shape_tex_normal"
				
				with (tl_edit.temp)
					texobj = temp_get_shape_tex_normal_obj(tl_edit.value[e_value.TEXTURE_NORMAL_OBJ])
				
				if (texobj != null) // Don't preview cameras
					tex = texobj.texture
				
				break
			}
		}
	}
	else if (tl_edit.type = e_tl_type.PATH)
	{
		// Paths don't use templates
		content_name = "frame_editor/shape_tex_normal"
		texobj = tl_path_get_texobj(tl_edit.value[e_value.TEXTURE_NORMAL_OBJ])
		
		if (texobj != null)
			tex = texobj.texture
	}
	else
		return 0
	
	if (content_name = "")
		return 0
	
	// Text to display
	if (texobj != null)
		content_text = texobj.display_name
	else
		content_text = text_get("list/none")
	
	if (tl_edit.value[e_value.TEXTURE_NORMAL_OBJ] = null || tl_edit.value[e_value.TEXTURE_NORMAL_OBJ] = project_pack_res)
		content_text = text_get("list/default", content_text)
	
	tab_control_menu(ui_large_height)
	draw_button_menu(content_name, e_menu.LIST, dx, dy, dw, ui_large_height, tl_edit.value[e_value.TEXTURE_NORMAL_OBJ], content_text, action_tl_frame_texture_normal_obj, false, tex)
	tab_next()
	
	if (tl_edit.value[e_value.TEXTURE_NORMAL_OBJ] != null)
	{
		// Strength
		tab_control_dragger()
		draw_dragger("frame_editor/normal_strength", dx, dy, dragger_width, round(tl_edit.value[e_value.NORMAL_STRENGTH] * 100), .1, -no_limit, no_limit, 100, 1, tab.material.tbx_normal_strength, action_tl_frame_normal_strength)
		tab_next()
	}
}
