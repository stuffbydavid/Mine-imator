/// @desc Releases the resource's model texture maps and their sprites.

function res_clear_model_textures()
{
	var maps = [ model_texture_map, model_texture_material_map, model_texture_normal_map ];
	for (var i = 0; i < array_length(maps); i++)
	{
		var map = maps[i];
		if (map = null)
			continue

		var key = ds_map_find_first(map);
		while (!is_undefined(key))
		{
			var tex = map[?key];
			if (tex != null && sprite_exists(tex))
				texture_free(tex)

			key = ds_map_find_next(map, key)
		}

		ds_map_destroy(map)
	}

	model_texture_map = null
	model_texture_material_map = null
	model_texture_normal_map = null
}
