/// @desc Loads assets from an archive.

function minecraft_assets_load()
{
	with (mc_assets)
	{
		switch (load_assets_stage)
		{
			// Unzip archive
			case "unzip":
			{
				// Present the loading window before extracting resources
				if (current_step < 2)
					break
				
				// Check already unzipped
				var exists = directory_exists_lib(load_assets_dir + mc_assets_directory);
				if (array_length(file_find(load_assets_dir + mc_character_directory, ".mimodel")) = 0 ||
					array_length(file_find(load_assets_dir + mc_block_directory, ".json")) = 0 ||
					array_length(file_find(load_assets_dir + mc_textures_directory + "block/", ".png")) = 0)
					exists = false
				
				if (!exists)
				{
					debug_timer_start()
					if (!unzip(load_assets_zip_file, load_assets_dir))
					{
						log("Could not unzip archive")
						directory_delete_lib(load_assets_dir)
						access_error()
						return false
					}
					debug_timer_stop("Unzip archive")
				}
				else
					log("Archive already unzipped, re-using", load_assets_dir + mc_assets_directory)
				
				load_assets_stage = "biomes"
				load_assets_progress = 0.3
				file_copy_temp = false
				break
			}
			
			// Load biomes
			case "biomes":
			{
				with (mc_res)
				{
					var biomemap, dimensionkey;
					biomemap = load_assets_map[?"biomes"]
					if (ds_map_valid(biomemap))
					{
						minecraft_assets_load_biomes(biome_list, biomemap[?"overworld"], "overworld")
						dimensionkey = ds_map_find_first(biomemap)
						while (!is_undefined(dimensionkey))
						{
							if (dimensionkey != "overworld")
								minecraft_assets_load_biomes(biome_list, biomemap[?dimensionkey], dimensionkey)
							dimensionkey = ds_map_find_next(biomemap, dimensionkey)
						}
					}
					else if (ds_list_valid(biomemap))
						minecraft_assets_load_biomes(biome_list, biomemap, "legacy")
				}
				
				if (find_biome(overworld_biome))
					app.env_biome = overworld_biome
				else
					app.env_biome = biome_list[|1].name
				
				app.env_color_list = [
					c_plains_biome_grass,
					c_plains_biome_foliage,
					c_plains_biome_dry_foliage,
					c_plains_biome_water,
					c_plains_biome_foliage,
					c_plains_biome_foliage_2,
					c_plains_biome_foliage_2,
					c_plains_biome_foliage,
					c_plains_biome_foliage,
					c_plains_biome_foliage,
					c_plains_biome_foliage
				]
				
				load_assets_stage = "textures"
				load_assets_progress = 0.4
				break
			}
			
			// Load textures
			case "textures":
			{
				// Model textures
				var modeltextureslist = load_assets_map[?"model_textures"];
				if (!ds_list_valid(modeltextureslist))
				{
					log("No model textures found")
					return false
				}
				
				ds_list_copy(model_texture_list, modeltextureslist)
				
				// Block textures
				var blocksheetsizekeylist = [ "block_sheet_size", "block_32_sheet_size", "block_64_sheet_size" ];
				var blocktexturekeylist = [ "block_textures", "block_32_textures", "block_64_textures" ];
				for (var size = 0; size < e_block_sheet.static_amount; size++)
				{
					var sheetsize = load_assets_map[?blocksheetsizekeylist[size]];
					if (!ds_list_valid(sheetsize) || ds_list_size(sheetsize) < 2)
					{
						if (size = e_block_sheet.STATIC16)
						{
							log("No block sheet size found, defaulting to [32,32]")
							minecraft_block_sheet_size[size] = vec2(32, 32)
						}
					}
					else
						minecraft_block_sheet_size[size] = vec2(sheetsize[|0], sheetsize[|1])

					var textureslist = load_assets_map[?blocktexturekeylist[size]];
					if (!ds_list_valid(textureslist))
					{
						if (size = e_block_sheet.STATIC16)
						{
							log("No block textures found")
							return false
						}
						ds_list_clear(block_texture_list[size])
					}
					else
						ds_list_copy(block_texture_list[size], textureslist)
				}
				
				// Animated block textures
				var blockanimatedsheetsize = load_assets_map[?"block_animated_sheet_size"];
				if (!ds_list_valid(blockanimatedsheetsize) || ds_list_size(blockanimatedsheetsize) < 3)
				{
					log("No animated block sheet size found, defaulting to [32,2,64]")
					minecraft_block_sheet_size[e_block_sheet.ANIMATED] = vec2(32, 2)
					minecraft_block_animated_sheet_frame_count = 64
				}
				else
				{
					minecraft_block_sheet_size[e_block_sheet.ANIMATED] = vec2(blockanimatedsheetsize[|0], blockanimatedsheetsize[|1])
					minecraft_block_animated_sheet_frame_count = blockanimatedsheetsize[|2]
				}
				
				var blocktexturesanimatedlist = load_assets_map[?"block_textures_animated"];
				if (!ds_list_valid(blocktexturesanimatedlist))
				{
					log("No animated block textures found")
					return false
				}
				
				ds_list_copy(block_texture_ani_list, blocktexturesanimatedlist)
				minecraft_assets_build_block_texture_slot_maps()
				
				// Block texture colors
				var blocktexturescolormap = load_assets_map[?"block_textures_color"];
				if (!ds_map_valid(blocktexturescolormap))
				{
					log("No block texture colors found")
					return false
				}
				
				ds_map_copy(block_texture_color_map, blocktexturescolormap)
				
				// Reserve indices for custom colors from block_textures_color
				ds_list_clear(block_texture_color_list)
				var key = ds_map_find_first(block_texture_color_map);
				while (!is_undefined(key))
				{
					if (string_char_at(block_texture_color_map[?key], 1) = "#")
						block_texture_color_map[?key] = hex_to_color(block_texture_color_map[?key])

					var col = block_texture_color_map[?key];
					if (is_real(col) && ds_list_find_index(block_texture_color_list, col) = -1)
					{
						if (e_color_palette.amount + ds_list_size(block_texture_color_list) >= 255)
						{
							log("Too many block texture colors")
							return false
						}

						ds_list_add(block_texture_color_list, col)
					}

					key = ds_map_find_next(block_texture_color_map, key)
				}
				
				// Block texture preview settings
				var blocktexturepreviewmap = load_assets_map[?"block_textures_preview"];
				if (ds_map_valid(blocktexturepreviewmap))
					ds_map_copy(block_texture_preview_map, blocktexturepreviewmap)
				
				// Item textures
				var itemsheetsizekeylist = [ "item_sheet_size", "item_32_sheet_size" ];
				var itemtexturekeylist = [ "item_textures", "item_32_textures" ];
				for (var size = 0; size < e_item_sheet.amount; size++)
				{
					var itemsheetsize = load_assets_map[?itemsheetsizekeylist[size]];
					if (!ds_list_valid(itemsheetsize) || ds_list_size(itemsheetsize) < 2)
					{
						if (size = e_item_sheet.SIZE16)
						{
							log("No item sheet size found, defaulting to [32,32]")
							minecraft_item_sheet_size[size] = vec2(32, 32)
						}
					}
					else
						minecraft_item_sheet_size[size] = vec2(itemsheetsize[|0], itemsheetsize[|1])

					var itemtextureslist = load_assets_map[?itemtexturekeylist[size]];
					if (!ds_list_valid(itemtextureslist))
					{
						if (size = e_item_sheet.SIZE16)
						{
							log("No item textures found")
							return false
						}
						ds_list_clear(item_texture_list[size])
					}
					else
						ds_list_copy(item_texture_list[size], itemtextureslist)
				}
				with (mc_res)
					item_sheet_size = vec2(minecraft_item_sheet_size[e_item_sheet.SIZE16][X], minecraft_item_sheet_size[e_item_sheet.SIZE16][Y])
					
				// Item place targets
				minecraft_assets_load_item_place_target(load_assets_map[?"item_place_target"])
				
				// Particle textures
				var particletextureslist = load_assets_map[?"particle_textures"];
				if (!ds_list_valid(particletextureslist))
				{
					log("No particle textures found")
					return false
				}
				
				var particleslist = load_assets_map[?"particles"];
				if (!ds_list_valid(particleslist))
				{
					log("No particles found")
					return false
				}
				
				ds_list_copy(particle_texture_list, particletextureslist)
				
				// Create sheets and texture depth
				with (mc_res)
				{
					texture_page_set_current(pack_texture_page)
					res_load_pack_render_textures()
					
					var cachefile = file_directory_get() + app.setting_minecraft_assets_version + ".zip.packcache";
					pack_cache_loaded = file_exists_lib(cachefile) && res_load_pack_cache(cachefile)
					if (pack_cache_loaded)
					{
						// Restore preview buffers from cached sheets
						res_load_pack_block_preview_buffers()
					}
					else
					{
						// Build sheets from extracted textures
						res_load_pack_model_textures()
						res_load_pack_block_textures()
						res_load_pack_item_textures("diffuse", "")
						
						for (var size = 0; size < e_item_sheet.amount; size++)
						{
							if (item_sheet_texture[size] != null)
							{
								if (item_sheet_texture_material[size] != null)
									texture_free(item_sheet_texture_material[size])
								if (item_sheet_texture_normal[size] != null)
									texture_free(item_sheet_texture_normal[size])
								item_sheet_texture_material[size] = null
								item_sheet_texture_normal[size] = null
							}
						}
					}
					
					minecraft_assets_load_particles(particleslist)
					
					if (!pack_cache_loaded)
					{
						res_load_pack_particle_textures()
						res_load_pack_misc()
						
						if (is_cpp())
							res_load_pack_block_jsons(load_assets_dir)
						
						res_save_pack_cache(cachefile)
					}
					
					if (block_state_id_model_map = null)
						block_state_id_model_map = ds_int_map_create()
					
					res_update_colors(biome_list[|1].name)
					
					texture_page_reset()
				}
				
				load_assets_stage = "misc"
				load_assets_progress = 0.45
				break
			}
			
			// Misc. assets
			case "misc":
			{	
				// Snowy blocks
				var snowylist = load_assets_map[?"blocks_snowy"];
				ds_list_clear(block_snowy_list)
				if (ds_list_valid(snowylist))
					ds_list_copy(block_snowy_list, snowylist)
				
				// Waterlogged blocks
				var waterloggedlist = load_assets_map[?"blocks_waterlogged"];
				ds_list_clear(block_waterlogged_list)
				if (ds_list_valid(waterloggedlist))
					ds_list_copy(block_waterlogged_list, waterloggedlist)
					
				// Block timeline types enabled
				var timelinelist = load_assets_map[?"blocks_timeline_enabled"];
				ds_list_clear(block_timeline_enabled_list)
				if (ds_list_valid(timelinelist))
					ds_list_copy(block_timeline_enabled_list, timelinelist)

				// Build tool blocks
				var buildmap = load_assets_map[?"blocks_build"];
				if (ds_map_valid(buildmap))
				{
					ds_map_destroy(block_build_map)
					block_build_map = buildmap
					ds_map_delete(load_assets_map, "blocks_build")
				}

				// Index IDs for display names, including item aliases
				var buildaliases = block_build_map[?"ids"];
				ds_map_clear(block_build_id_map)
				for (var c = 0; c < array_length(block_build_lists); c++)
				{
					var buildlist = block_build_map[?block_build_lists[c]];
					if (!ds_list_valid(buildlist))
						continue

					for (var b = 0; b < ds_list_size(buildlist); b++)
					{
						var buildkey = buildlist[|b];
						if (!is_string(buildkey))
							continue
						
						if (ds_map_valid(buildaliases) && ds_map_exists(buildaliases, buildkey))
							buildkey = buildaliases[?buildkey]
						
						if (is_string(buildkey))
							block_build_id_map[?buildkey] = true
					}
				}
				
				
				// State picker
				var pickerlist = load_assets_map[?"state_picker"];
				ds_list_clear(state_picker_list)
				if (ds_list_valid(pickerlist))
					ds_list_copy(state_picker_list, pickerlist)
				
				// Build tool states
				var buildstates = load_assets_map[?"build_states"];
				ds_list_clear(build_state_list)
				if (ds_list_valid(buildstates))
					ds_list_copy(build_state_list, buildstates)

				// Pattern designs
				var patternlist = load_assets_map[?"patterns"];
				if (!ds_list_valid(patternlist))
				{
					log("No pattern designs list found")
					return false
				}
				
				for (var i = 0; i < ds_list_size(patternlist); i++)
				{
					var pattern = patternlist[|i];
					ds_list_add(minecraft_pattern_list, pattern[|0])
					ds_list_add(minecraft_pattern_short_list, pattern[|1])
				}
				
				// Sherds
				var sherdsmap = load_assets_map[?"sherds"];
				if (!ds_map_valid(sherdsmap))
				{
					log("No sherd keys found")
					return false
				}
				else
					ds_map_copy(minecraft_sherd_map, sherdsmap)
				
				// Armor trims
				var armormap = load_assets_map[?"armor_trims"];
				if (!ds_map_valid(armormap))
					armormap = load_assets_map[?"armor"]
				if (!ds_map_valid(armormap))
				{
					log("No armor data found")
					return false
				}
				else
				{
					ds_list_copy(minecraft_armor_trim_pattern_list, armormap[?"pattern"])
					ds_list_copy(minecraft_armor_trim_material_list, armormap[?"material"])
				}
				
				// Map colors
				var colors = load_assets_map[?"map_colors"];
				if (!ds_list_valid(colors))
				{
					log("No map colors found")
					return false
				}
				
				var size, col, s1, s2, s3;
				size = ds_list_size(colors)
				s1 = make_color_rgb(180, 180, 180)
				s2 = make_color_rgb(220, 220, 220)
				s3 = make_color_rgb(135, 135, 135)
				minecraft_map_color_array = array_create(size * 4)
				
				for (var i = 0; i < ds_list_size(colors); i++)
				{
					col = hex_to_color(colors[|i])
					minecraft_map_color_array[i * 4 + 0] = color_multiply(col, s1)
					minecraft_map_color_array[i * 4 + 1] = color_multiply(col, s2)
					minecraft_map_color_array[i * 4 + 2] = col
					minecraft_map_color_array[i * 4 + 3] = color_multiply(col, s3)
				}
				
				load_assets_stage = "models"
				load_assets_progress = 0.5
				
				// Swatches
				var swatches = load_assets_map[?"swatches"];
				
				if (!ds_list_valid(swatches))
				{
					log("No swatches found")
					return false
				}
				
				for (var i = 0; i < ds_list_size(swatches); i++)
				{
					var swatch = swatches[|i];
					var s = new_obj(obj_swatch);
					array_add(minecraft_swatch_array, s)
					s.name = swatch[?"name"]
					s.colors = []
					s.color_names = []
					s.map = ds_map_create()
					
					colors = swatch[?"colors"]
					
					for (var j = 0; j < ds_list_size(colors); j++)
					{
						var c = colors[|j];
						array_add(s.color_names, c[?"name"])
						array_add(s.colors, hex_to_color(c[?"value"]))
						ds_map_add(s.map, c[?"name"], hex_to_color(c[?"value"]))
						ds_map_add(minecraft_swatch_color_map, swatch[?"name"] + ":" + c[?"name"], hex_to_color(c[?"value"]))
					}
					
					s.size = array_length(s.colors)
				}
				
				// Dyes?
				minecraft_swatch_dyes = minecraft_get_swatch("dye")
				
				if (minecraft_swatch_dyes = null)
				{
					log("No dyes found")
					return false
				}
				
				break
			}
			
			// Load models
			case "models":
			{
				// Characters
				var charlist = load_assets_map[?"characters"];
				if (!ds_list_valid(charlist))
				{
					log("No character list found")
					return false
				}
				
				debug_timer_start()
				for (var i = 0; i < ds_list_size(charlist); i++)
				{
					var model = model_load(charlist[|i], load_assets_dir + mc_character_directory);
					if (!model) // Something went wrong!
					{
						log("Could not load model")
						continue
					}
					
					model_name_map[?model.name] = model
					
					ds_list_add(char_list, model)
				}
				debug_timer_stop("Load characters")

				// Equipment
				var equiplist = load_assets_map[?"equipment"];
				if (ds_list_valid(equiplist))
				{
					debug_timer_start()
					for (var i = 0; i < ds_list_size(equiplist); i++)
					{
						var model = model_load(equiplist[|i], load_assets_dir + mc_equipment_directory);
						if (!model) // Something went wrong!
						{
							log("Could not load model")
							continue
						}

						model_name_map[?model.name] = model
						ds_list_add(equipment_list, model)
					}
					debug_timer_stop("Load equipment")
				}
				
				// Special blocks
				var spblocklist = load_assets_map[?"special_blocks"];
				if (!ds_list_valid(spblocklist))
				{
					log("No special block list found")
					return false
				}
				
				debug_timer_start()
				for (var i = 0; i < ds_list_size(spblocklist); i++)
				{
					var model, entity;
					model = model_load(spblocklist[|i], load_assets_dir + mc_special_block_directory)
					if (!model) // Something went wrong!
					{
						log("Could not load model")
						continue
					}
					
					model_name_map[?model.name] = model
					
					ds_list_add(special_block_list, model)

					entity = spblocklist[|i][?"entity"]
					if (is_string(entity))
						entity_model_map[?string_lower(string_replace(entity, "minecraft:", ""))] = model
				}
				debug_timer_stop("Load special blocks")
				
				debug_timer_start()
				load_assets_stage = "blocks"
				load_assets_progress = 0.6
				break
			}
			
			// Load blocks
			case "blocks":
			{
				// Blocks
				var blocklist = load_assets_map[?"blocks"];
				if (!ds_list_valid(blocklist))
				{
					log("No block list found")
					return false
				}
				
				// Load in batches of ~0.2 seconds to stay responsive
				var batchtimer = get_timer();
				while (get_timer() - batchtimer < 200000)
				{
					if (load_assets_block_index = ds_list_size(blocklist))
					{
						load_assets_stage = "done"
						break
					}
					
					var blockmap, block;
					blockmap = blocklist[|load_assets_block_index]
					block = block_load(blockmap, load_assets_type_map)
					if (!block)
					{
						log("Could not load block")
						continue
					}
					
					// Save name in load_assets_map
					block_name_map[?block.name] = block
					
					ds_list_add(block_list, block)
					
					load_assets_block_index++
				}
				
				load_assets_progress = 0.6 + 0.4 * (load_assets_block_index / ds_list_size(blocklist))
				
				if (debug_skip_blocks && load_assets_block_index >= debug_max_blocks)
					load_assets_stage = "done"
				
				// Skip to the last 10 blocks to debug newer blocks
				//if (debug_skip_blocks && load_assets_stage != "done")
				//	load_assets_block_index = (ds_list_size(blocklist) - 10)
				
				if (load_assets_stage = "done")
				{
					// Flowing Water/Lava
					block_name_map[?"flowing_water"] = block_name_map[?"water"]
					block_name_map[?"flowing_lava"] = block_name_map[?"lava"]
					block_liquid_slot_map[?"water"] = ds_list_find_index(block_texture_ani_list, "block/water_still")
					block_liquid_slot_map[?"lava"] = ds_list_find_index(block_texture_ani_list, "block/lava_still")
					block_liquid_slot_map[?"flowing_water"] = ds_list_find_index(block_texture_ani_list, "block/water_flow")
					block_liquid_slot_map[?"flowing_lava"] = ds_list_find_index(block_texture_ani_list, "block/lava_flow")
					
					// Grass paths renamed to dirt path in 1.17
					if (!debug_skip_blocks)
						block_id_map[?"minecraft:grass_path"] = block_id_map[?"minecraft:dirt_path"]
					
					// Legacy block ID mapping
					var key = ds_map_find_first(legacy_block_id);
					while (!is_undefined(key))
					{
						var curid, curmap;
						curid = string_get_real(key)
						curmap = ds_map_find_value(legacy_block_id, key)
						legacy_block_set[curid] = true
						
						// Look for block object from ID
						var newid, newidnomc, block, statevars;
						newid = curmap[?"id"]
						if (!is_undefined(newid))
							newidnomc = string_replace(curmap[?"id"], "minecraft:", "")
						else
							newidnomc = ""
						block = null
						statevars = null
						if (is_string(newid) && ds_map_exists(block_id_map, newid))
						{
							block = block_id_map[?newid]
							if (ds_map_valid(block.id_state_vars_map) && ds_map_exists(block.id_state_vars_map, newid))
								statevars = block.id_state_vars_map[?newid]
						}
						
						for (var d = 0; d < 16; d++)
						{
							legacy_block_mc_id[curid, d] = newidnomc
							legacy_block_obj[curid, d] = block
							if (statevars != null)
								legacy_block_state_vars[curid, d] = array_copy_1d(statevars)
							else
								legacy_block_state_vars[curid, d] = null
							legacy_block_state_id[curid, d] = 0
						}
						
						// Look for block states
						if (ds_map_valid(curmap[?"data"]))
							minecraft_assets_load_legacy_block_data(curid, curmap[?"data"], 0, 1)
						
						// Get block-specific state IDs
						for (var d = 0; d < 16; d++)
							if (legacy_block_obj[curid, d] != null && legacy_block_state_vars[curid, d] != null)
								legacy_block_state_id[curid, d] = block_get_state_id(legacy_block_obj[curid, d], legacy_block_state_vars[curid, d])
						
						key = ds_map_find_next(legacy_block_id, key)
					}
					
					debug_timer_stop("Load blocks")
					
					// Dev mode: Look for newly added block states and model files
					if (debug_unused && !debug_skip_blocks)
					{
						// Blockstates
						var filesarr = file_find(load_assets_dir + mc_blockstates_directory, ".json");
						var unusedlist = ds_list_create();
						
						for (var f = 0; f < array_length(filesarr); f++)
							if (!ds_map_exists(load_assets_state_file_map, filename_name(filesarr[f])))
								ds_list_add(unusedlist, filesarr[f])
						
						if (ds_list_size(unusedlist) > 0)
						{
							ds_list_sort(unusedlist, true)
							var str = "The following blockstates were unused:\n";
							for (var i = 0; i < ds_list_size(unusedlist); i++)
								str += "  " + filename_name(unusedlist[|i]) + "\n"
							log(str)
						}
						
						// Block models
						filesarr = file_find(load_assets_dir + mc_models_directory + "block/", ".json")
						ds_list_clear(unusedlist)
						
						for (var f = 0; f < array_length(filesarr); f++)
							if (!ds_map_exists(mc_res.block_model_file_map, mc_models_directory + "block/" + filename_name(filesarr[f])))
								ds_list_add(unusedlist, filesarr[f])
						
						if (ds_list_size(unusedlist) > 0)
						{
							ds_list_sort(unusedlist, true)
							var str = "The following block models were unused:\n";
							for (var i = 0; i < ds_list_size(unusedlist); i++)
								str += "  " + filename_name(unusedlist[|i]) + "\n"
							log(str)
						}
						
						ds_list_destroy(unusedlist)
					}
					
					file_copy_temp = !is_cpp()
					
					ds_map_destroy(load_assets_state_file_map)
					ds_map_destroy(load_assets_map)
					ds_map_destroy(load_assets_type_map)
					for (var size = 0; size < e_block_sheet.static_amount; size++)
						if (load_assets_block_preview_buffer[size] != null)
							buffer_delete(load_assets_block_preview_buffer[size])
					buffer_delete(load_assets_block_preview_ani_buffer)
					
					log("Loaded assets successfully")
					move_all_to_texture_page()
				}
				
				break
			}
		}
		
		window_taskbar_progress_value_set(load_assets_progress)
		return true
	}
}
