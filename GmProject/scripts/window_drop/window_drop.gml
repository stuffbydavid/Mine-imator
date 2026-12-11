/// @desc Imports the accepted files dropped on the window.

function window_drop(files)
{
	for (var i = 0; i < array_length(files); i++)
		asset_load(files[i])
}
