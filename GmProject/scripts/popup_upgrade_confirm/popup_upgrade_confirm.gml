/// @desc Validates and applies the upgrade key.

function popup_upgrade_confirm()
{
	var key = popup_upgrade.tbx_key.text;

	if (key_valid(key))
	{
		if (key = key_current && key_expired)
			popup_upgrade.warntext = "error/key_expired"

		else if (key = key_current && key_current_date_invalid)
			popup_upgrade.warntext = "error/upgrade"
		else
		{
			popup_upgrade.warntext = ""

			trial_upgrade(key)

			if (popup_current.revert_to != null)
				popup_switch(popup_current.revert_to)
			else
			{
				// Open "Advanced mode" popup
				if (popup_current.open_advanced)
				{
					popup_switch(popup_advanced)
					popup_upgrade.open_advanced = false
				}
				else
					popup_close()
			}
		}
	}
	else
		popup_upgrade.warntext = "error/upgrade"
}
