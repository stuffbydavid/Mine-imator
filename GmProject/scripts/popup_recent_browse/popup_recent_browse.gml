/// @desc Opens a project from the recent projects popup.

function popup_recent_browse()
{
	if (action_toolbar_open())
	{
		window_state = ""
		popup_close()
	}
}
