function popup_download_skin_show(script)
{
	with (popup_download_skin)
	{
		if (texture != null) // Free old texture
			texture_free(texture)
		
		value_script = script
		texture = null
		username = ""
		fail_message = ""
		tbx_username.text = ""
	}
	
	file_delete_lib(download_image_file)
	window_focus = string(popup_download_skin.tbx_username)
	
	popup_show(popup_download_skin)
}
