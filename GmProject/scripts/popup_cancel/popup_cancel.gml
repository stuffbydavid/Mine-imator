/// @desc Cancels the popup or returns to the previous one.

function popup_cancel()
{
	if (popup_current.revert && popup_current.revert_to != null)
		popup_switch(popup_current.revert_to)
	else
		popup_close()
}
