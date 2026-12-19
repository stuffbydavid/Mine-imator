function popup_new_project_clear()
{
	popup_new_project.tbx_name.text = text_get("new_project/name_default")
	popup_new_project.folder = filename_get_valid(popup_new_project.tbx_name.text)
	popup_new_project.description = ""
}
