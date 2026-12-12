/// @desc Saves the initial settings and opens the home screen.

function popup_welcome_continue()
{
	settings_save()

	if (setting_home_screen_fullscreen)
		popup_close()
	else
		popup_switch(popup_startup)
}
