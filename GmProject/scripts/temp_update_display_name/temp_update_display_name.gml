/// @desc Updates the display name of the template.

function temp_update_display_name()
{
	if (name = "")
	{
		display_name = text_get("type/" + temp_type_name_list[|type])
		
		switch (type)
		{
			case e_temp_type.CHARACTER:
			case e_temp_type.EQUIPMENT:
			case e_temp_type.SPECIAL_BLOCK:
			{
				if (type = e_temp_type.SPECIAL_BLOCK && !is_undefined(mc_assets.model_name_map[?model_name]))
					display_name = minecraft_asset_get_display_name(mc_assets.model_name_map[?model_name], model_state)
				else if (model_file != null)
					display_name = minecraft_asset_get_name("model", model_file.name)
				break
			}
			
			case e_temp_type.SCENERY:
			{
				if (scenery != null)
					display_name = scenery.display_name
				break
			}
			
			case e_temp_type.BLOCK:
			{
				if (!is_undefined(mc_assets.block_name_map[?block_name]))
					display_name = minecraft_asset_get_display_name(mc_assets.block_name_map[?block_name], block_state)
				break
			}
			
			case e_temp_type.MODEL_PART:
			{
				if (model_part != null)
					display_name = text_get("library/model_part_of", minecraft_asset_get_name("model/part", model_part.name), minecraft_asset_get_name("model", model_file.name))
				else
					display_name = text_get("library/model_part_unknown")
				break
			}
			
			case e_temp_type.MODEL:
			{
				if (model_file != null)
					display_name = model_file.name
				else if (model != null)
					display_name = model.display_name
				break
			}
		}
	}
	else
		display_name = name
	
	with (obj_timeline)
	{
		if (temp = other.id && part_of = null)
		{
			tl_update_type_name()
			tl_update_display_name()
		}
	}
}
