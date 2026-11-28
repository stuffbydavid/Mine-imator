function minecraft_assets_event_create()
{
	version = ""
	format = e_minecraft_assets.FORMAT_110_PRE_1
	
	model_name_map = ds_map_create()
	entity_model_map = ds_map_create()
	
	char_list = ds_list_create()
	special_block_list = ds_list_create()
	equipment_list = ds_list_create()
	
	block_list = ds_list_create()
	block_name_map = ds_map_create()
	block_id_map = ds_map_create()
	block_build_map = ds_map_create()
	block_build_id_map = ds_map_create()
	block_liquid_slot_map = ds_map_create()
	block_tl_type_list = ds_list_create()
	block_tl_required_map = ds_map_create()
	block_snowy_list = ds_list_create()
	block_waterlogged_list = ds_list_create()
	block_timeline_enabled_list = ds_list_create()
	
	state_picker_list = ds_list_create()
	build_state_list = ds_list_create()
	
	model_texture_list = ds_list_create()
	
	block_texture_list = array_create(e_block_sheet.static_amount)
	for (var size = 0; size < e_block_sheet.static_amount; size++)
		block_texture_list[size] = ds_list_create()
	
	block_texture_ani_list = ds_list_create()
	block_texture_slot_map = ds_string_map_create()
	block_texture_opaque_slot_map = ds_string_map_create()
	block_texture_color_map = ds_map_create()
	block_texture_color_list = ds_list_create()
	
	item_texture_list = array_create(e_item_sheet.amount)
	for (var size = 0; size < e_item_sheet.amount; size++)
		item_texture_list[size] = ds_list_create()
	
	particle_texture_list = ds_list_create()
	block_texture_preview_map = ds_map_create()
}
