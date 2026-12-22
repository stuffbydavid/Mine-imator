function res_load_pack_block_sheet(type, suffix)
{
	var blocksize, blockscale, texlist, anifiles, surf, anisurf, fileslist;
	blocksize = block_size
	blockscale = 1
	texlist = array_create(e_block_sheet.amount, null)
	surf = array_create(e_block_sheet.amount, null)
	fileslist = null
	anifiles = []
	
	debug_timer_start()
	
	// Used to figure out what new files have been added
	if (debug_unused)
	{
		var filesarr = file_find(load_assets_dir + mc_textures_directory + "block/", ".png");
		fileslist = ds_list_create()
		
		// Convert array to modifyable list
		for (var i = 0; i < array_length(filesarr); i++)
			ds_list_add(fileslist, filesarr[i])
	}
	
	// Load the images for each sheet in slot order
	var anibasecount, animate;
	anibasecount = 0
	animate = (type = "diffuse")
	
	for (var size = 0; size < e_block_sheet.amount; size++)
	{
		var animated, blocktexlist, customlist, basecount, count, missing;
		animated = (size = e_block_sheet.ANIMATED)
		customlist = null
		if (animated)
		{
			blocktexlist = mc_assets.block_texture_ani_list
			customlist = block_texture_ani_custom_list
			missing = "Animated block texture not found"
		}
		else
		{
			blocktexlist = mc_assets.block_texture_list[size]
			if (size = e_block_sheet.STATIC16)
				customlist = block_texture_custom_list
			missing = "Block texture not found"
		}

		basecount = ds_list_size(blocktexlist)
		count = basecount
		if (customlist != null)
			count += ds_list_size(customlist)

		if (animated)
		{
			anibasecount = basecount
			log("Block textures", type, "load animated")
		}
		else
		{
			if (count = 0 || minecraft_block_sheet_size[size][X] <= 0 || minecraft_block_sheet_size[size][Y] <= 0)
				continue

			log("Block textures", type, "load static " + string(block_size_list[size]))
		}

		texlist[size] = ds_list_create()
		for (var t = 0; t < count; t++)
		{
			var name, path, fname;
			if (t >= basecount)
			{
				name = customlist[|t - basecount]
				path = load_assets_dir + name
			}
			else
			{
				name = blocktexlist[|t]
				
				if (animated || size = e_block_sheet.STATIC16)
					name = string_replace(name, " opaque", "")
				
				if (size = e_block_sheet.STATIC16)
				{
					name = string_replace(name, " nocull", "")
					name = string_replace(name, " noalpha", "")
				}

				path = load_assets_dir + mc_textures_directory + name

				// Legacy mapping
				if ((animated || size = e_block_sheet.STATIC16) &&
					!file_exists_lib(path + suffix + ".png") && ds_map_exists(legacy_block_texture_name_map, name))
					path = load_assets_dir + mc_textures_directory + legacy_block_texture_name_map[?name]
			}

			fname = path + suffix + ".png"
			if (animated)
				anifiles[t] = path

			if (!file_exists_lib(fname))
			{
				if (debug_mode)
					log(missing, name + suffix)
				ds_list_add(texlist[size], null)
				continue
			}

			var tex = texture_create(fname);

			// Single-frame material and normal sheets can share one texture
			if (animated && !animate &&
				(texture_height(tex) >= 2 * texture_width(tex) ||
				file_exists_lib(fname + ".mcmeta") ||
				file_exists_lib(path + ".png.mcmeta")))
				animate = true

			// Pack size is determined by the maximum width of the first 10 block textures
			// Packs with custom models can mix resolutions, let the remaining textures raise it up to 32
			if (size = e_block_sheet.STATIC16)
			{
				if (t < 10)
					blocksize = max(blocksize, texture_width(tex))
				else if (id != mc_res && block_json_map != null)
					blocksize = max(blocksize, min(texture_width(tex), 32))
			}

			ds_list_add(texlist[size], tex)
			if (fileslist != null)
				ds_list_delete_value(fileslist, fname)

			if (type = "material")
				pack_has_materials = true
			else if (type = "normal")
				pack_has_normals = true
		}
	}
	var texanilist = texlist[e_block_sheet.ANIMATED];

	if (fileslist != null)
	{
		ds_list_sort(fileslist, true)
		if (ds_list_size(fileslist) > 0 && !debug_skip_blocks)
		{
			var str = "The following block textures were unused:\n";
			for (var i = 0; i < ds_list_size(fileslist); i++)
				str += "  " + filename_name(fileslist[|i]) + "\n"
			log(str)
		}
		ds_list_destroy(fileslist)
	}
	
	// Limit sheets to the maximum surface size
	for (var size = 0; size < e_block_sheet.amount; size++)
	{
		if (texlist[size] = null)
			continue
		
		var sheetscale, sheetsize;
		sheetscale = (size = e_block_sheet.ANIMATED ? 1 : block_size_list[size] / block_size)
		sheetsize = max(minecraft_block_sheet_size[size][X], minecraft_block_sheet_size[size][Y]) * sheetscale
		blocksize = min(blocksize, floor(surface_get_max_size() / sheetsize))
	}
	
	blockscale = blocksize / block_size
	
	log("Block textures, blocksize, blockscale", type, blocksize, blockscale)
	
	// Create static block sheets.
	for (var size = 0; size < e_block_sheet.static_amount; size++)
	{
		if (texlist[size] = null)
			continue
	
		var texturelist, basecount;
		texturelist = mc_assets.block_texture_list[size]
		basecount = ds_list_size(texturelist)

		var staticblocksize = blockscale * block_size_list[size];
		surf[size] = surface_create_ext2(minecraft_block_sheet_size[size][X] * staticblocksize,
			minecraft_block_sheet_size[size][Y] * staticblocksize, surface_rgba8unorm, false, false)
		
		draw_texture_start()
		log("Block textures", "static " + string(block_size_list[size]) + " block surface")
		surface_set_target(surf[size])
		{
			gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha)
			draw_clear_alpha(c_black, 0)
			
			for (var t = 0; t < ds_list_size(texlist[size]); t++)
			{
				var tex, dx, dy, name;
				tex = texlist[size][|t]
				name = (t < basecount ? texturelist[|t] : "")
				dx = (t mod minecraft_block_sheet_size[size][X]) * staticblocksize
				dy = (t div minecraft_block_sheet_size[size][X]) * staticblocksize

				if (tex != null)
				{
					var texwid, texhei, scalex, scaley;
					texwid = texture_width(tex)
					texhei = texwid
					if (t >= basecount)
						texhei = texture_height(tex)

					scalex = staticblocksize / texwid
					scaley = staticblocksize / texhei
				
					if (string_contains(name, " opaque"))
						draw_box(dx, dy, staticblocksize, staticblocksize, false, c_black, 1)
				
					draw_texture_part(tex, dx, dy, 0, 0, texwid, texhei, scalex, scaley)
				
					if (type = "normal" || string_contains(name, " noalpha"))
					{
						gpu_set_blendmode_ext_sepalpha(bm_src_color, bm_one, bm_one, bm_one)
						draw_texture_part(tex, dx, dy, 0, 0, texwid, texhei, scalex, scaley, c_black, 1)
						gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha)
					}
				}
				else if (type = "diffuse" && t < basecount && id != mc_res && mc_res.block_sheet_texture[size] != null)
				{
					var sourceblocksize = block_size_list[size];
					draw_texture_part(mc_res.block_sheet_texture[size], dx, dy,
						(t mod minecraft_block_sheet_size[size][X]) * sourceblocksize, (t div minecraft_block_sheet_size[size][X]) * sourceblocksize,
						sourceblocksize, sourceblocksize, staticblocksize / sourceblocksize, staticblocksize / sourceblocksize)
				}
				else if (type = "diffuse")
					draw_missing(dx, dy, staticblocksize, staticblocksize)
				else if (type = "material")
					draw_box(dx, dy, staticblocksize, staticblocksize, false, c_black, 1)
				else if (type = "normal")
					draw_box(dx, dy, staticblocksize, staticblocksize, false, c_normal, 1)
			}
		
			gpu_set_blendmode(bm_normal)
		}
		surface_reset_target()
		draw_texture_done()
		
		if (id = mc_res)
		{
			var previewsurf = surface_create(minecraft_block_sheet_size[size][X], minecraft_block_sheet_size[size][Y]);
			log("Block textures", "static " + string(block_size_list[size]) + " block preview")
			surface_set_target(previewsurf)
			{
				gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha)
				gpu_set_tex_filter(true)
				draw_clear_alpha(c_black, 0)
				draw_surface_ext(surf[size], 0, 0, 1 / block_size_list[size], 1 / block_size_list[size], 0, c_white, 1)
				gpu_set_tex_filter(false)
				gpu_set_blendmode(bm_normal)
			}
			surface_reset_target()
	
			load_assets_block_preview_buffer[size] = buffer_create(minecraft_block_sheet_size[size][X] * minecraft_block_sheet_size[size][Y] * 4, buffer_fixed, 4)
			buffer_get_surface(load_assets_block_preview_buffer[size], previewsurf, 0)
		}
	
		if (type = "diffuse")
		{
			block_sheet_texture[size] = texture_surface(surf[size])
			
			if (is_cpp() && size = e_block_sheet.STATIC16)
			{
				var staticlist, staticcount;
				block_sheet_depth_list = ds_list_create()
				for (var slot = 0; slot < ds_list_size(texlist[size]); slot++)
					ds_list_add(block_sheet_depth_list, e_block_depth.DEPTH0)

				res_load_pack_block_sheet_depths(block_sheet_texture[size], blocksize, block_sheet_depth_list)

				// Keep leaves and nocull slots in the cutout group
				staticlist = mc_assets.block_texture_list[size]
				staticcount = ds_list_size(staticlist)
				for (var slot = 0; slot < staticcount; slot++)
				{
					var name = staticlist[|slot];
					if (string_contains(name, "leaves") || string_contains(name, " nocull"))
						block_sheet_depth_list[|slot] = e_block_depth.DEPTH1
				}
			}
		}
		else if (type = "material")
			block_sheet_texture_material[size] = texture_surface(surf[size])
		else if (type = "normal")
			block_sheet_texture_normal[size] = texture_surface(surf[size])

		if (is_cpp() || type != "diffuse" || size != e_block_sheet.STATIC16)
		{
			surface_free(surf[size])
			surf[size] = null
		}
	}
	
	// Create surfaces for animated blocks
	log("Block textures", type, "animated block surfaces")
	
	var framecount = 1;
	if (animate)
		framecount = minecraft_block_animated_sheet_frame_count

	anisurf = array_create(framecount)
	for (var f = 0; f < framecount; f++)
		anisurf[f] = surface_create_ext2(minecraft_block_sheet_size[e_block_sheet.ANIMATED][X] * blocksize,
			minecraft_block_sheet_size[e_block_sheet.ANIMATED][Y] * blocksize, surface_rgba8unorm, false, false)
	
	draw_texture_start()
	gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha)
	log("Block textures", type, "animated frames")
	for (var t = 0; t < ds_list_size(texanilist); t++)
	{
		var tex, dx, dy, aniname;
		tex = texanilist[|t]
		dx = (t mod minecraft_block_sheet_size[e_block_sheet.ANIMATED][X]) * blocksize
		dy = (t div minecraft_block_sheet_size[e_block_sheet.ANIMATED][X]) * blocksize
		aniname = ""
		if (t < anibasecount)
			aniname = mc_assets.block_texture_ani_list[|t]
		
		// Read animation data if available
		var framefade, frametime, framelist, opaque;
		var fname, map, framesize, samplesize, images, aniframes, anilength, aniloops;
		framefade = false
		frametime = 1
		framelist = null
		opaque = string_contains(aniname, " opaque")
		map = null
		
		// Load JSON
		fname = anifiles[t] + suffix + ".png.mcmeta"
		if (suffix != "" && !file_exists_lib(fname))
			fname = anifiles[t] + ".png.mcmeta"

		if (tex != null && file_exists_lib(fname))
		{
			map = json_load(fname)
			if (ds_map_valid(map))
			{
				var animation = map[?"animation"];
				if (ds_map_valid(animation))
				{
					// Interpolate
					if (!is_undefined(animation[?"interpolate"]))
						framefade = animation[?"interpolate"]
					
					// Frametime
					if (is_real(animation[?"frametime"]))
						frametime = max(1, animation[?"frametime"])
					
					// Frames
					if (ds_list_valid(animation[?"frames"]) && ds_list_size(animation[?"frames"]) > 0)
						framelist = animation[?"frames"]
				}
			}
		}
		
		// Images in the texture
		if (tex != null)
		{
			framesize = texture_width(tex)
			images = max(1, floor(texture_height(tex) / framesize))
		}
		else
		{
			framesize = blocksize
			images = 1
		}
		
		// Flowing liquids use one quadrant of each frame
		samplesize = framesize
		if (aniname = "block/water_flow" || aniname = "block/lava_flow")
			samplesize *= 0.5

		// Total animation time (in frames)
		if (framelist != null)
			aniframes = ds_list_size(framelist)
		else
			aniframes = images
		anilength = aniframes * frametime
		
		// More than 150% of max frames, no animation
		if (anilength > minecraft_block_animated_sheet_frame_count * 1.5)
		{
			aniframes = 1
			anilength = 1
		}
		
		// Number of loops
		aniloops = max(1, round(minecraft_block_animated_sheet_frame_count / anilength))
		
		for (var f = 0; f < framecount; f++)
		{
			var aniprogress = snap(frac(f / (minecraft_block_animated_sheet_frame_count / aniloops)), 1 / minecraft_block_animated_sheet_frame_count);
			
			surface_set_target(anisurf[f])
			{
				if (t = 0)
					draw_clear_alpha(c_black, 0)
				
				if (tex != null)
				{
					// Set current and next image
					var image, nextimage;
					image = aniprogress * aniframes
					nextimage = floor(image) + 1
					if (framelist != null)
					{
						var frame, framenext, framelistcount, framepos, nextpos;
						framelistcount = ds_list_size(framelist)
						framepos = floor(image) mod framelistcount
						nextpos = nextimage mod framelistcount
						frame = framelist[|framepos]
						framenext = framelist[|nextpos]
						
						if (ds_list_is_map(framelist, framepos))
							frame = frame[?"index"]
						
						if (ds_list_is_map(framelist, nextpos))
							framenext = framenext[?"index"]

						if (is_real(frame) && is_real(framenext))
						{
							image = frame + frac(image)
							nextimage = framenext 
						}
					}
					
					image = image mod images
					nextimage = nextimage mod images
					
					// Draw part
					if (opaque)
						draw_box(dx, dy, blocksize, blocksize, false, c_black, 1)
					//else if (type = "normal")
					//	draw_box(dx, dy, blocksize, blocksize, false, c_normal, 1)
					
					var scale = blocksize / samplesize;
					draw_texture_part(tex, dx, dy, 0, floor(image) * framesize, samplesize, samplesize, scale, scale)
					
					if (opaque)
					{
						gpu_set_blendmode_ext_sepalpha(bm_src_color, bm_one, bm_one, bm_one)
						draw_texture_part(tex, dx, dy, 0, floor(image) * framesize, samplesize, samplesize, scale, scale, c_black, 1)
						gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha)
					}
					
					// Interpolate with next
					if (framefade)
					{
						gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_one, bm_inv_src_alpha) // Windows only
						draw_texture_part(tex, dx, dy, 0, nextimage * framesize, samplesize, samplesize, scale, scale, c_white, frac(image))
						gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha)
					}
				}
				
				// Missing
				else
				{
					if (type = "diffuse")
					{
						if (t < anibasecount && id != mc_res)
						{
							draw_texture_part(mc_res.block_sheet_texture[e_block_sheet.ANIMATED][f], dx, dy,
												(t mod minecraft_block_sheet_size[e_block_sheet.ANIMATED][X]) * block_size, (t div minecraft_block_sheet_size[e_block_sheet.ANIMATED][X]) * block_size,
												block_size, block_size, blocksize / block_size, blocksize / block_size)
						}
						else
							draw_missing(dx, dy, blocksize, blocksize)
					}
					else if (type = "material")
						draw_box(dx, dy, blocksize, blocksize, false, c_black, 1)
					else if (type = "normal" && t >= anibasecount)
						draw_box(dx, dy, blocksize, blocksize, false, c_normal, 1)
				}
			}
			surface_reset_target()
		}

		if (ds_map_valid(map))
			ds_map_destroy(map)
	}
	
	gpu_set_blendmode(bm_normal)
	draw_texture_done()
	
	//for (var f = 0; f < minecraft_block_animated_sheet_frame_count; f++)
	//	surface_save(anisurf[f], "aniframe" + string(f) + ".png")
	
	// Create preview surface and get buffer
	if (id = mc_res)
	{
		log("Block textures", "animated block preview")
		var previewanisurf = surface_create(minecraft_block_sheet_size[e_block_sheet.ANIMATED][X], minecraft_block_sheet_size[e_block_sheet.ANIMATED][Y]);
		surface_set_target(previewanisurf)
		{
			draw_clear_alpha(c_black, 0)
			draw_surface_ext(anisurf[0], 0, 0, 1 / block_size, 1 / block_size, 0, c_white, 1)
		}
		surface_reset_target()
		
		load_assets_block_preview_ani_buffer = buffer_create(minecraft_block_sheet_size[e_block_sheet.ANIMATED][X] * minecraft_block_sheet_size[e_block_sheet.ANIMATED][Y] * 4, buffer_fixed, 4)
		buffer_get_surface(load_assets_block_preview_ani_buffer, previewanisurf, 0)
		//surface_save(previewanisurf, "previewanisurf.png")
		//surface_free(previewanisurf)
	}
	
	if (type = "diffuse")
	{
		if (is_cpp())
		{
			// A slot must stay opaque throughout the entire animation
			block_sheet_ani_depth_list = ds_list_create()
			for (var slot = 0; slot < ds_list_size(texanilist); slot++)
				ds_list_add(block_sheet_ani_depth_list, e_block_depth.DEPTH0)
		}
		else
		{
			// Setup texture sample positions
			var samplepos, sampleposamount;
			samplepos = [
				point2D(blocksize / 2, blocksize / 2),
				point2D(0, blocksize / 2),
				point2D(blocksize / 2, 0),
				point2D(blocksize - 1, blocksize / 2),
				point2D(blocksize / 2, blocksize - 1),
				point2D(blocksize / 4, blocksize / 4),
				point2D(0, 0),
				point2D(blocksize- 1, blocksize - 1)
			]
			sampleposamount = 8
	
			// Find block depths (static)
			log("Block textures", "find static block depths")
			block_sheet_depth_list = ds_list_create()
		
			buffer_current = buffer_create(surface_get_width(surf[e_block_sheet.STATIC16]) * surface_get_height(surf[e_block_sheet.STATIC16]) * 4, buffer_fixed, 4)
			buffer_get_surface(buffer_current, surf[e_block_sheet.STATIC16], 0)
		
			var wid, staticlist, staticbasecount;
			wid = surface_get_width(surf[e_block_sheet.STATIC16])
			staticlist = mc_assets.block_texture_list[e_block_sheet.STATIC16]
			staticbasecount = ds_list_size(staticlist)

			for (var t = 0; t < ds_list_size(texlist[e_block_sheet.STATIC16]); t++)
			{
				if (texlist[e_block_sheet.STATIC16][|t] = null)
				{
					ds_list_add(block_sheet_depth_list, e_block_depth.DEPTH0)
					continue
				}
		
				// Leaves are always treated as transparent (opaque or not) to fix wind issues
				var opaque = (t < staticbasecount && string_contains(staticlist[|t], "leaves"));
				if (opaque)
				{
					ds_list_add(block_sheet_depth_list, e_block_depth.DEPTH1)
					continue
				}
			
				// 'nocull' tag to prevent culling of blocks in case alpha sampling fails for transparent textures
				var nocull = (t < staticbasecount && string_contains(staticlist[|t], " nocull"));
				if (nocull)
				{
					ds_list_add(block_sheet_depth_list, e_block_depth.DEPTH1)
					continue
				}
		
				var bx, by, dep;
				bx = (t mod minecraft_block_sheet_size[e_block_sheet.STATIC16][X]) * blocksize
				by = (t div minecraft_block_sheet_size[e_block_sheet.STATIC16][X]) * blocksize
				dep = e_block_depth.DEPTH0
		
				// Sample pixels
				for (var s = 0; s < sampleposamount; s++)
				{
					var spos, alpha;
					spos = samplepos[s]
					alpha = buffer_read_alpha(bx + spos[@ X], by + spos[@ Y], wid)
			
					if (alpha < 1) // Transparent
						dep = e_block_depth.DEPTH1
			
					if (alpha > 0 && alpha < 1) // Semi-transparent
					{
						dep = e_block_depth.DEPTH2
						break
					}
				}
		
				ds_list_add(block_sheet_depth_list, dep)
			}
			buffer_delete(buffer_current)
	
			// Find block depths (animated)
			log("Block textures", "find animated block depths")
			buffer_current = buffer_create(surface_get_width(anisurf[0]) * surface_get_height(anisurf[0]) * 4, buffer_fixed, 4)
			buffer_get_surface(buffer_current, anisurf[0], 0)
			wid = surface_get_width(anisurf[0])
	
			block_sheet_ani_depth_list = ds_list_create()
			for (var t = 0; t < ds_list_size(texanilist); t++)
			{
				if (texanilist[|t] = null)
				{
					ds_list_add(block_sheet_ani_depth_list, e_block_depth.DEPTH0)
					continue
				}
		
				var bx, by, dep;
				bx = (t mod minecraft_block_sheet_size[e_block_sheet.ANIMATED][X]) * blocksize
				by = (t div minecraft_block_sheet_size[e_block_sheet.ANIMATED][X]) * blocksize
				dep = e_block_depth.DEPTH0
		
				// Sample
				for (var s = 0; s < sampleposamount; s++)
				{
					var spos, alpha;
					spos = samplepos[s]
					alpha = buffer_read_alpha(bx + spos[@ X], by + spos[@ Y], wid)
			
					if (alpha < 1) // Transparent
						dep = e_block_depth.DEPTH1
			
					if (alpha > 0 && alpha < 1) // Semi-transparent
					{
						dep = e_block_depth.DEPTH2
						break
					}
				}
		
				ds_list_add(block_sheet_ani_depth_list, dep)
			}
			buffer_delete(buffer_current)
		}
	}
	
	// Store the animated frames, sharing the texture when all frames are identical
	var frames = array_create(framecount);
	for (var f = 0; f < framecount; f++)
	{
		frames[f] = texture_surface(anisurf[f])
		
		if (type = "diffuse" && is_cpp())
			res_load_pack_block_sheet_depths(frames[f], blocksize, block_sheet_ani_depth_list)

		surface_free(anisurf[f])
	}
	
	if (!animate)
		frames = array_create(minecraft_block_animated_sheet_frame_count, frames[0])

	if (type = "diffuse")
	{
		block_sheet_texture[e_block_sheet.ANIMATED] = frames
		block_sheet_animated_diffuse = true
	}
	else if (type = "material")
	{
		block_sheet_texture_material[e_block_sheet.ANIMATED] = frames
		block_sheet_animated_material = true
	}
	else if (type = "normal")
	{
		block_sheet_texture_normal[e_block_sheet.ANIMATED] = frames
		block_sheet_animated_normal = true
	}

	for (var size = 0; size < e_block_sheet.amount; size++)
	{
		if (texlist[size] != null)
		{
			for (var t = 0; t < ds_list_size(texlist[size]); t++)
				if (texlist[size][|t] != null)
					texture_free(texlist[size][|t])
			ds_list_destroy(texlist[size])
		}
		if (surf[size] != null)
			surface_free(surf[size])
	}
	
	log("Block textures", type, "done")
	debug_timer_stop("Block textures: " + type)
}
