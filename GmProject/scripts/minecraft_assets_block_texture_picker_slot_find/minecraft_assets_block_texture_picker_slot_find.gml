/// @desc Returns the contiguous block picker slot for a texture name, or -1 when absent.
/// @arg texturename

function minecraft_assets_block_texture_picker_slot_find(texname)
{
	var slotoffset = 0;
	for (var sheet = 0; sheet < e_block_sheet.static_amount; sheet++)
	{
		var slot = ds_list_find_index(mc_assets.block_texture_list[sheet], texname);
		if (slot >= 0)
			return slotoffset + slot
		
		slotoffset += ds_list_size(mc_assets.block_texture_list[sheet])
	}

	var slot = ds_list_find_index(mc_assets.block_texture_ani_list, texname);
	return slot >= 0 ? slotoffset + slot : -1
}
