function minecraft_game_startup()
{
	globalvar minecraft_game_found, minecraft_game_assets_latest, minecraft_game_assets_directories, minecraft_sound_filter_list, minecraft_music_filter_list;
	
	// Find the shared asset caches independently of game versions and saves
	minecraft_game_found = false 
	minecraft_game_assets_latest = ""
	minecraft_game_assets_directories = minecraft_java_assets_directory_get()
	
	minecraft_sound_filter_list = ds_list_create()
	
	minecraft_music_filter_list = ds_list_create()
	
	// Shared caches need not have a corresponding versions folder
	var latestid = -1;
	for (var i = 0; i < array_length(minecraft_game_assets_directories); i++)
	{
		var dir, fn;
		dir = minecraft_game_assets_directories[i] + "/indexes/"
		fn = file_find_first(dir + "*.json", 0)
		
		while (fn != "")
		{
			// Compare both numbered indexes and older dotted version IDs
			var parts, assetid;
			parts = string_split_escaped(filename_new_ext(fn, ""), ".")
			assetid = 0
			for (var p = 0; p < 3; p++)
			{
				assetid *= 1000
				if (p < array_length(parts))
					assetid += eval(parts[p], 0)
			}

			if (filename_ext(fn) = ".json" && assetid > latestid)
			{
				var map = json_load(dir + fn);
				if (ds_map_valid(map))
				{
					var objects = map[?"objects"];
					if (ds_map_valid(objects) && ds_map_size(objects) > 0)
					{
						minecraft_game_assets_latest = dir + fn
						minecraft_game_found = true
						latestid = assetid
					}
					ds_map_destroy(map)
				}
			}

			fn = file_find_next()
		}
		
		file_find_close()
	}
}
