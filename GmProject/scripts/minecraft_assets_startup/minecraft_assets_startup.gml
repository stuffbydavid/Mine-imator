/// @desc Checks for new Minecraft assets.

function minecraft_assets_startup()
{
	globalvar block_objs, block_rendermodels, block_rendermodels_free_index, player_head_vbuffer;
	block_objs = []
	block_rendermodels = []
	block_rendermodels_free_index = ds_stack_create()
	player_head_vbuffer = null
	
	// Air
	block_rendermodels[0] = null
	block_objs[0] = null
	
	// New assets found
	if (setting_minecraft_assets_new_version != "")
	{
		new_assets_version = setting_minecraft_assets_new_version
		new_assets_format = setting_minecraft_assets_new_format
		new_assets_changes = setting_minecraft_assets_new_changes
		new_assets_changes_lines = string_split_escaped(new_assets_changes, "\n")
		new_assets_image = setting_minecraft_assets_new_image
		new_assets_scroll = new_obj(obj_scrollbar)
		
		if (new_assets_image != "" && file_exists_lib(new_assets_image))
			new_assets_image_texture = texture_create(new_assets_image, false)
		else
			new_assets_image_texture = null
		
		window_state = "new_assets"
		new_assets_stage = ""
		new_assets_download_progress = 0
		window_set_size(540, 480)
		window_set_caption("Mine-imator")
		alarm[0] = 1
	}
	
	// Load current
	else if (!minecraft_assets_load_startup())
	{
		error("error/load_assets")
		return false
	}
	
	return true
}
