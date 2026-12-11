/// @desc Returns whether an array of filenames are accepted to be dropped on the window.

function window_drop_enter(files)
{
	if (window_busy != "" || array_length(files) = 0)
		return false
	
	for (var i = 0; i < array_length(files); i++)
		if (!string_contains(asset_exts, "*" + string_lower(filename_ext(files[i])) + ";"))
			return false
	
	return true
}
