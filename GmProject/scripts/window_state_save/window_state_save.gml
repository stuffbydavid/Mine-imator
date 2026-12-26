/// CppSeparate void window_state_save(IntType)
/// @desc Saves the window state to the current JSON file.

function window_state_save(window)
{
	if (window = e_window.MAIN)
		json_save_var_bool("fullscreen", window_get_fullscreen())
}
