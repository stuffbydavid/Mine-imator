/// @desc Creates the project from the popup settings.

function popup_new_project_create()
{
	if (window_state = "startup")
		window_state = ""

	popup_switch_to = null
	project_create()
}
