/// @desc Create event of a resource.
/// CppGen int block_json_hash

function res_event_create()
{
	save_id = ""
	save_id = save_id_create()
	loaded = false
	creator = res_creator
	
	replaced = false
	ready = true
	
	type = null
	filename = ""
	display_name = ""
	minecraft_hash = ""
	count = 0
	copied = false
	pattern_type = ""
	
	model_file = null
	model_format = null
	model_texture = null
	
	model_texture_map = null
	model_texture_material_map = null
	model_texture_normal_map = null
	
	model_block_map = null
	
	model_texture_name_map = null
	model_texture_material_name_map = null
	model_texture_normal_name_map = null
	
	model_shape_texture_name_map = null
	model_shape_texture_material_name_map = null
	model_shape_texture_normal_name_map = null
	
	model_color_name_map = null
	model_color_map = null
	
	model_shape_hide_list = null
	model_shape_vbuffer_map = null
	model_shape_alpha_map = null
	
	player_skin = false
	
	pack_texture_page = -1
	pack_sprite_texture_map = null
	pack_res_texture_map = null
	pack_format = e_minecraft_pack.LATEST
	pack_cache_loaded = false
	pack_has_materials = false
	pack_has_normals = false
	load_reload = false
	
	block_sheet_texture = array_create(e_block_sheet.amount, null)
	block_sheet_texture_material = array_create(e_block_sheet.amount, null)
	block_sheet_texture_normal = array_create(e_block_sheet.amount, null)
	block_sheet_animated_diffuse = false
	block_sheet_animated_material = false
	block_sheet_animated_normal = false
	
	block_sheet_depth_list = null
	block_sheet_ani_depth_list = null
	block_preview_texture = null
	block_texture_custom_list = null
	block_texture_ani_custom_list = null
	block_texture_slot_map = null
	block_json_map = null
	block_json_hash_map = null
	block_json_hash = 0
	block_json_affected = null
	block_model_file_map = null
	block_model_load_list = null
	block_state_id_model_map = null
	block_state_file_list = null
	
	asset_picker_texture_map = null
	
	colormap_grass_texture = null
	colormap_foliage_texture = null
	colormap_dry_foliage_texture = null
	
	color_biome_start_name = ""
	color_biome_end_name = ""
	color_biome_start_frame = null
	color_biome_end_frame = null
	color_biome_start_colors = null
	color_biome_end_colors = null
	color_list = []
	block_colors = []
	block_colors_fast = []
	
	sun_texture = null
	moon_textures = [ null, null, null, null, null, null, null, null ]
	//moonphases_texture = null
	//moon_texture[0] = null
	clouds_texture = null
	glint_armor_texture = null
	glint_item_texture = null
	
	item_sheet_texture = array_create(e_item_sheet.amount, null)
	item_sheet_texture_material = array_create(e_item_sheet.amount, null)
	item_sheet_texture_normal = array_create(e_item_sheet.amount, null)
	item_sheet_size = vec2(32, 32)
	
	particles_texture[0] = null
	particles_texture[1] = null
	
	particle_texture_map = null
	particle_texture_atlas_map = null
	particle_texture_uvs_map = null
	particle_texture_pixeluvs_map = null
	
	block_meshes = []
	block_meshes_num = vec3(1)
	block_meshes_active = []
	block_meshes_transparent = false

	world_regions_dir = ""
	world_name = ""
	world_reload = false
	world_box_start = null
	world_box_end = null
	world_box_start_load = null
	world_box_end_load = null

	scenery_size = vec3(0)
	scenery_instant = false
	scenery_models_reload = false
	scenery_legacy = false
	scenery_source = ""
	scenery_import_hobj = null
	scenery_block_map = ds_map_create()
	
	scenery_tl_set = false
	scenery_tl_list = null
	scenery_tl_all_types = false
	scenery_tl_types = []
	scenery_tl_types_count_map = ds_map_create()
	scenery_tl_types_count_ready = false
	
	scenery_filter_enabled = false
	scenery_filter_mode = e_block_filter.REMOVE
	scenery_filter_array = []
	scenery_filter_mask = []
	
	scenery_download_skins = true
	scenery_snapshot_save = true
	
	scenery_structure = false
	scenery_integrity = 1
	scenery_palette = 0
	scenery_palette_size = 0
	scenery_randomize = true
	
	texture = null
	
	font = null
	font_preview = null
	font_no_aa = null
	font_minecraft = false
	
	sound_buffer = null
	sound_index = null
	sound_samples = 0
	sound_max_sample = []
	sound_min_sample = []
	
	load_stage = ""
	load_directory = ""
	load_audio_sample = 0
	
	material_format = e_material.FORMAT_LABPBR
}
