/// @desc Applies the downloaded skin.

function popup_download_skin_confirm()
{
	popup_close()
	script_execute(popup_current.value_script, e_option.DOWNLOAD_SKIN_DONE)
}
