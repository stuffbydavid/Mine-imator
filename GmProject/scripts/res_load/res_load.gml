/// @desc Loads the file for the resource.

function res_load(reload = false)
{
	var fn, res;
	fn = load_folder + "/" + filename
	res = id
	
	if (type != e_res_type.SCHEMATIC)
		debug("Loading " + res_type_name_list[|type], fn)
	
	res_clear_asset_picker_textures()

	// Load from file
	switch (type)
	{
		case e_res_type.PACK:
		case e_res_type.PACK_UNZIPPED:
		{
			ready = false
			load_reload = reload
			pack_cache_loaded = false
			pack_has_materials = false
			pack_has_normals = false
			
			with (app)
			{
				ds_priority_add(load_queue, other.id, 2)
				load_start(other.id, res_load_start)
			}
			
			break
		}
		
		case e_res_type.SKIN:
		case e_res_type.DOWNLOADED_SKIN:
		{
			if (model_texture)
				texture_free(model_texture)
			
			if (player_skin)
				model_texture = res_load_player_skin(fn)
			else
				model_texture = texture_create_square(fn)
			
			break
		}
		
		case e_res_type.ITEM_SHEET:
		{
			for (var size = 0; size < e_item_sheet.amount; size++)
			{
				if (item_sheet_texture[size] != null)
					texture_free(item_sheet_texture[size])
				item_sheet_texture[size] = null
			}
			
			item_sheet_texture[e_item_sheet.SIZE16] = texture_create(fn)
			
			break
		}
		
		case e_res_type.LEGACY_BLOCK_SHEET:
		case e_res_type.BLOCK_SHEET:
		{
			for (var size = 0; size < e_block_sheet.static_amount; size++)
			{
				if (block_sheet_texture[size] != null)
					texture_free(block_sheet_texture[size])
				
				if (block_sheet_texture_material[size] != null)
					texture_free(block_sheet_texture_material[size])
				
				if (block_sheet_texture_normal[size] != null)
					texture_free(block_sheet_texture_normal[size])

				block_sheet_texture[size] = null
				block_sheet_texture_material[size] = null
				block_sheet_texture_normal[size] = null
			}
			
			if (type = e_res_type.LEGACY_BLOCK_SHEET)
			{
				block_sheet_texture[e_block_sheet.STATIC16] = res_load_legacy_block_sheet(fn, load_format)
				if (load_folder = save_folder)
					filename = filename_new_ext(filename_name(fn), "_converted" + filename_ext(fn))
				
				texture_export(block_sheet_texture[e_block_sheet.STATIC16], save_folder + "/" + filename)
				
				type = e_res_type.BLOCK_SHEET
			}
			else
				block_sheet_texture[e_block_sheet.STATIC16] = texture_create(fn)
			
			block_sheet_texture_material[e_block_sheet.STATIC16] = texture_duplicate(block_sheet_texture[e_block_sheet.STATIC16])
			block_sheet_texture_normal[e_block_sheet.STATIC16] = texture_duplicate(block_sheet_texture[e_block_sheet.STATIC16])
			
			colormap_grass_texture = texture_duplicate(mc_res.colormap_grass_texture)
			colormap_foliage_texture = texture_duplicate(mc_res.colormap_foliage_texture)
			colormap_dry_foliage_texture = texture_duplicate(mc_res.colormap_dry_foliage_texture)
			
			res_update_colors()
			res_update_block_preview()
			
			break
		}
		
		case e_res_type.SCHEMATIC:
		case e_res_type.FROM_WORLD:
		{
			res_update_display_name()

			var hassource, packready;
			hassource = file_exists_lib(fn)
			packready = (!is_cpp() || app.project_pack = mc_res || (app.project_pack.ready && app.project_pack.block_json_map != null))

			scenery_instant = false
			if (packready && type = e_res_type.SCHEMATIC && hassource)
				scenery_instant = (file_get_size(fn) < scenery_instant_threshold)
			
			// Load from cached mesh
			var cachefn, loadcache;
			cachefn = fn + ".meshcache"
			loadcache = (packready || !hassource)

			// Missing cache
			if (!file_exists_lib(cachefn))
				loadcache = false

			// Skip cache on manual reload
			else if (reload || world_reload)
				loadcache = false
				
			// Legacy .nbt without metadata
			else if (hassource && filename_ext(fn) = ".nbt" && !scenery_structure)
				loadcache = false

			// Rebuild missing metadata from the source
			else if (hassource && (ds_map_size(scenery_block_map) = 0 || !scenery_tl_types_count_ready))
				loadcache = false

			if (loadcache && res_load_block_cache(cachefn, hassource))
			{
				res_load_scenery_filter_mask()

				if (type = e_res_type.SCHEMATIC)
					debug("Loaded schematic cache", cachefn)

				break
			}

			ready = false
			if (scenery_instant)
			{
				load_stage = "open"
				while (!ready && load_stage != "" && scenery_instant)
					res_load_scenery()
			}
			else
			{
				with (app)
				{
					ds_priority_add(load_queue, other.id, 1)
					load_start(other.id, res_load_start)
				}
			}
			
			break
		}
		
		case e_res_type.PARTICLE_SHEET:
		{
			if (particles_texture[0])
				texture_free(particles_texture[0])
			
			if (particles_texture[1])
				texture_free(particles_texture[1])
			
			particles_texture[0] = texture_create_square(fn)
			particles_texture[1] = particles_texture[0]
			
			break
		}
		
		case e_res_type.TEXTURE:
		{
			if (texture)
				texture_free(texture)
			
			texture = null
			
			if (filename_ext(fn) = ".dat")
			{
				var map = new_minecraft_map(fn);
				
				if (!map)
				{
					error("error/load_map")
					break
				}
				else
					texture = new_minecraft_map(fn)
			}
			else
				texture = texture_create(fn)
			
			break
		}
		
		case e_res_type.FONT:
		{
			if (font_exists(font))
				font_delete(font)
			
			if (font_exists(font_preview))
				font_delete(font_preview)
			
			if (font_exists(font_no_aa))
				font_delete(font_no_aa)
			
			font = font_add_lib(fn, 48, false, false)
			font_no_aa = font_add_lib(fn, 48, false, false, false)
			font_preview = font_add_lib(fn, 12, false, false)
			
			if (!font)
			{
				font = new_minecraft_font()
				font_preview = new_minecraft_font()
				font_no_aa = new_minecraft_font()
				font_minecraft = true
			}
			
			break
		}
		
		case e_res_type.SOUND:
		{
			tl_audio_stop()
			if (app.bench_settings.music_res = res)
				bench_music_stop(false)
			
			with (obj_preview)
				if (select = res)
					preview_sound_stop()
			
			ready = false
			load_stage = "open"
			
			while (!ready && load_stage != "")
				res_load_audio()
			
			break
		}
		
		case e_res_type.MODEL:
		{
			instance_activate_object(model_file)
			with (model_file)
				instance_destroy()
			
			// Clear old block model map
			if (model_block_map != null)
			{
				var key = ds_map_find_first(model_block_map);
				while (!is_undefined(key))
				{
					vbuffer_destroy(model_block_map[?key])
					key = ds_map_find_next(model_block_map, key)
				}
				ds_map_destroy(model_block_map)
				model_block_map = null
			}
			
			// Create texture map (file.png/jpg->texture)
			if (model_texture_map != null)
			{
				var key = ds_map_find_first(model_texture_map);
				while (!is_undefined(key))
				{
					texture_free(model_texture_map[?key])
					key = ds_map_find_next(model_texture_map, key)
				}
				ds_map_destroy(model_texture_map)
				model_texture_map = null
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
				model_texture_material_map = null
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
				model_texture_normal_map = null
			}
			
			// Load model from .mimodel or block .json
			if (filename_ext(fn) = ".mimodel")
			{
				model_format = e_model_format.MIMODEL
				model_file = model_file_load(fn, id) // model_file will be null if unsuccessful
				
				if (model_file = null)
					error("error/load_model")
				
				// Create texture name maps
				if (model_texture_name_map != null)
					ds_map_clear(model_texture_name_map)
				else
					model_texture_name_map = ds_map_create()
				
				if (model_file != null)
					model_texture_name_map[?""] = model_file.texture_name
				
				if (model_texture_material_name_map != null)
					ds_map_clear(model_texture_material_name_map)
				else
					model_texture_material_name_map = ds_map_create()
				
				if (model_file != null)
					model_texture_material_name_map[?""] = model_file.texture_material_name
				
				if (model_texture_normal_name_map != null)
					ds_map_clear(model_texture_normal_name_map)
				else
					model_texture_normal_name_map = ds_map_create()
				
				if (model_file != null)
					model_texture_normal_name_map[?""] = model_file.texture_normal_name
				
				// Create color name map
				if (model_color_name_map != null)
					ds_map_clear(model_color_name_map)
				else
					model_color_name_map = ds_map_create()
				
				res_update_model_shape()
				model_shape_update_color()
			}
			else
			{
				model_format = e_model_format.BLOCK
				model_file = null
				// Load model file
				var blockmodel = block_load_model_file(fn, id);
				if (blockmodel = null)
				{
					error("error/load_model")
					break
				}
				
				model_block_map = ds_map_create()
				
				// Create render model
				var rendermodel = block_load_render_model(blockmodel, vec3(0), false, false, 0, id);
				
				// Generate triangles from render model
				block_meshes_num = vec3(1)
				block_meshes_start()
				with (mc_builder)
				{
					build_size = vec3(1)
					build_randomize = other.scenery_randomize
					build_transform = false
					
					builder_start()
					builder_spawn_threads(1)
					with (thread_list[|0])
					{
						builder_thread_set_pos(0)
						block_render_model_generate(rendermodel)
					}
					builder_combine_threads()
					builder_done()
					
					build_randomize = false
				}
				block_meshes_done()
				
				// Freeze block vbuffer map
				var key = ds_map_find_first(model_block_map);
				while (!is_undefined(key))
				{
					vertex_end(model_block_map[?key])
					model_block_map[?key] = vbuffer_generate_tangents(model_block_map[?key])
					vertex_freeze(model_block_map[?key])
					key = ds_map_find_next(model_block_map, key)
				}
				
				with (blockmodel)
					instance_destroy()
			}
			break
		}
	}
	
	if (load_folder != save_folder && type != e_res_type.LEGACY_BLOCK_SHEET)
		res_save()
	
	res_update_display_name()
}
