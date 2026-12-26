/// @desc Finds a sound or music file by its hash in the Minecraft Java asset caches.

function minecraft_game_asset_file_get(hash)
{
	var path = "/objects/" + string_copy(hash, 1, 2) + "/" + hash;
	for (var i = 0; i < array_length(minecraft_game_assets_directories); i++)
	{
		var fn = minecraft_game_assets_directories[i] + path;
		if (file_exists_lib(fn))
			return fn
	}

	return ""
}
