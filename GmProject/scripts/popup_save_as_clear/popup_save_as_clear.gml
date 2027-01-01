function popup_save_as_clear()
{
	popup_save_as.tbx_name.text = text_get("save_as/copy", project_name)
	popup_save_as.folder = text_get("save_as/copy", filename_name(project_folder))
	popup_save_as.description = ""
}
