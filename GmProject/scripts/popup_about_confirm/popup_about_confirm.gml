/// @desc Opens the upgrade popup or donation page.

function popup_about_confirm()
{
	if (trial_version)
	{
		popup_switch(popup_upgrade)
		popup_upgrade.page = 0
	}
	else
		open_url(link_donate)
}
