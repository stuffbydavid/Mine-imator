/// @desc Dismisses the expired upgrade key warning.

function popup_upgrade_dismiss()
{
	key_expired_dismissed = true
	key_save()
	popup_cancel()
}
