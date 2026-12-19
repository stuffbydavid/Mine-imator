/// @desc Loads a block model and its parent chain.
/// @arg filename
/// @arg [resource]
/// @arg [packresource]

function block_load_model_file(fn, res = null, packres = null)
{
	if (fn = "")
		return null

	var files, typemap, map, jsonstr;
	files = null
	map = -1
	jsonstr = undefined

	if (res = null)
	{
		files = mc_res.block_model_file_map
		if (packres != null && ds_map_exists(packres.block_json_affected, fn))
		{
			files = packres.block_model_file_map
			jsonstr = packres.block_json_map[?fn]
		}
		else
			packres = null

		if (ds_map_exists(files, fn))
			return files[?fn]

		// Mark the file before following its parent to stop cycles
		files[?fn] = null
		if (is_undefined(jsonstr) && mc_res.block_json_map != null)
			jsonstr = mc_res.block_json_map[?fn]
	}

	typemap = ds_int_map_create()

	if (is_string(jsonstr))
		map = json_load_from_string(jsonstr, typemap)
	else
	{
		var path = fn;
		if (res = null)
			path = load_assets_startup_dir + fn

		if (!file_exists_lib(path))
		{
			log("Could not find model file", path)
			ds_map_destroy(typemap)
			return null
		}

		map = json_load(path, typemap)
	}

	if (!ds_map_valid(map))
	{
		log("Could not parse model file", fn)
		ds_map_destroy(typemap)
		return null
	}
	
	// Resolve the parent before creating the model
	var parentmodel = null;
	if (res = null && is_string(map[?"parent"]))
	{
		parentmodel = block_load_model_file(block_get_model_path(map[?"parent"], packres), null, packres)
		if (packres != null && parentmodel = null)
		{
			ds_map_destroy(map)
			ds_map_destroy(typemap)
			return null
		}
	}

	with (new_obj(obj_block_load_model_file))
	{
		name = filename_new_ext(filename_name(fn), "")
		parent = parentmodel

		// Textures
		var texmap = map[?"textures"];
		texture_map = null
		if (ds_list_valid(texmap) || ds_map_valid(texmap))
		{
			texture_map = ds_map_create()
			
			// Array of models, fill map with the string IDs
			if (ds_map_find_value(typemap[?map], "textures") = e_json_type.ARRAY && ds_list_valid(texmap))
			{
				for (var i = 0; i < ds_list_size(texmap); i++)
				{
					var entry = texmap[|i];
					if (ds_map_valid(entry))
						entry = entry[?"sprite"]

					if (is_string(entry))
						texture_map[?string(i)] = block_load_model_file_texture(entry, res)
				}
			}
			
			// Regular map, copy keys and values
			else if (ds_map_valid(texmap))
			{
				var key = ds_map_find_first(texmap);
				while (!is_undefined(key))
				{
					var texname;
					if (ds_map_valid(texmap[?key]))
						texname = ds_map_find_value(texmap[?key], "sprite")
					else
						texname = ds_map_find_value(texmap, key)
					if (is_string(texname))
					{
						// Fix snowy grass block top
						if (res = null && name = "grass_block_snow" && key = "top")
							texname = "block/snow"

						texture_map[?key] = block_load_model_file_texture(texname, res)
					}
					key = ds_map_find_next(texmap, key)
				}
			}
		}
		
		// Element list
		element_amount = 0
		var elementslist = map[?"elements"];
		if (ds_list_valid(elementslist))
		{
			var sortsize, sizelist;
			
			if (ds_list_size(elementslist) > 0)
			{
				sortsize = true
				sizelist = ds_list_create()
			}
			else
			{
				sortsize = false
				sizelist = null
			}
			
			for (var i = 0; i < ds_list_size(elementslist); i++)
			{
				var elementmap = elementslist[|i];
				if (!ds_map_valid(elementmap) || !ds_map_valid(elementmap[?"faces"]))
					continue

				with (new_obj(obj_block_load_element))
				{
					// From/To
					from = value_get_point3D(elementmap[?"from"])
					to = value_get_point3D(elementmap[?"to"])
					size = point3D_sub(to, from)
					volume = size[X] * size[Y] * size[Z]
					light_emission = value_get_real(elementmap[?"light_emission"], 0)
					
					// Rotation
					var rotationmap = elementmap[?"rotation"];
					if (ds_map_valid(rotationmap))
					{
						var origin, rot, scale;
						origin = value_get_point3D(rotationmap[?"origin"], point3D(8, 8, 8))
						rot = vec3(0)
						scale = vec3(1)
						
						if (is_string(rotationmap[?"axis"]) && is_real(rotationmap[?"angle"])) // Legacy single axis rotation
						{
							var angle = 0;
							angle = rotationmap[?"angle"] //snap(clamp(rotationmap[?"angle"], -45, 45), 22.5)
							
							if (is_bool(rotationmap[?"rescale"]) && rotationmap[?"rescale"])
								scale = vec3(1 / dcos(abs(angle)))
							
							switch (rotationmap[?"axis"])
							{
								case "x": rot[X] = angle; scale[X] = 1; break
								case "z": rot[Y] = angle; scale[Y] = 1; break
								case "y": rot[Z] = angle; scale[Z] = 1; break
							}
						}
						else if (is_real(rotationmap[?"x"]) || is_real(rotationmap[?"y"]) || is_real(rotationmap[?"z"])) // New free rotation
						{
							var angles = vec3(0, 0, 0);
							
							if (is_real(rotationmap[?"x"]))
								angles[X] = rotationmap[?"x"]
							if (is_real(rotationmap[?"y"]))
								angles[Z] = rotationmap[?"y"]
							if (is_real(rotationmap[?"z"]))
								angles[Y] = rotationmap[?"z"]
							
							if (is_bool(rotationmap[?"rescale"]) && rotationmap[?"rescale"])
							{
								// TODO fix me
								scale[X] = (1 / dcos(abs(angles[Y]))) * (1 / dcos(abs(angles[Z])))
								scale[Y] = (1 / dcos(abs(angles[X]))) * (1 / dcos(abs(angles[Z])))
								scale[Z] = (1 / dcos(abs(angles[X]))) * (1 / dcos(abs(angles[Y])))
							}
							
							rot = angles
						}
						
						matrix = matrix_create(point3D_mul(origin, -1), vec3(0), vec3(1))
						matrix = matrix_multiply(matrix, matrix_create(point3D(0), vec3(0), scale))
						matrix = matrix_multiply(matrix, matrix_create(point3D(0), [ rot[X], 0, 0 ], vec3(1)))
						matrix = matrix_multiply(matrix, matrix_create(point3D(0), [ 0, 0, rot[Z] ], vec3(1)))
						matrix = matrix_multiply(matrix, matrix_create(point3D(0), [ 0, rot[Y], 0 ], vec3(1)))
						matrix = matrix_multiply(matrix, matrix_create(origin, vec3(0), vec3(1)))
						rotated = true
					}
					else
						rotated = false
					
					// Faces
					var facesmap = elementmap[?"faces"];
					for (var f = 0; f < block_faces; f++)
					{
						var curmap = facesmap[?dir_names[f]];
						if (ds_map_valid(curmap))
						{
							face_render[f] = true
							
							// UV
							face_has_uv[f] = false
							if (ds_list_valid(curmap[?"uv"]))
							{
								var uvlist = curmap[?"uv"];
								face_uv_from[f] = point2D(uvlist[|0], uvlist[|1])
								face_uv_to[f] = point2D(uvlist[|2], uvlist[|3])
								face_has_uv[f] = true
								
								// Limit to between 0 and 16
								var uvfrom, uvto;
								uvfrom = face_uv_from[f]
								uvto = face_uv_to[f]
								face_uv_from[f] = vec2(mod_fix(uvfrom[X], block_size + 0.1), mod_fix(uvfrom[Y], block_size + 0.1))
								face_uv_to[f] = vec2(mod_fix(uvto[X], block_size + 0.1), mod_fix(uvto[Y], block_size + 0.1))
							}
							
							// Texture
							face_texture[f] = curmap[?"texture"]
							if (res = null && is_string(face_texture[f]) && string_char_at(face_texture[f], 1) != "#")
								face_texture[f] = block_load_model_file_texture(face_texture[f], null)
							
							face_tint_index[f] = value_get_real(curmap[?"tintindex"], -1)
							
							// Rotation
							face_rotation[f] = 0
							if (is_real(curmap[?"rotation"]))
								face_rotation[f] = curmap[?"rotation"]
						}
						else
							face_render[f] = false
					}
					
					if (sortsize)
					{
						var pos;
						for (pos = 0; pos < ds_list_size(sizelist); pos++)
							if (sizelist[|pos].volume > volume)
								break
						
						ds_list_insert(sizelist, pos, id)
						
						other.element_amount++
					}
					else
					{
						other.element[other.element_amount++] = id
					}
				}
			}
			
			if (sortsize)
			{
				element = ds_list_create_array(sizelist)
				ds_list_destroy(sizelist)
			}
		}
		
		if (files != null)
			files[?fn] = id
		
		ds_map_destroy(map)
		ds_map_destroy(typemap)
		
		return id
	}
}
