/// @desc Creates a new project from the saveas dialog settings.

function project_save_as()
{
	var dirname = setting_project_folder + popup_save_as.folder;
	
	directory_create_lib(setting_project_folder)
	directory_create_lib(dirname)
	
	if (!directory_exists_lib(dirname))
	{
		error("error/new_project_access")
		return 0
	}
	
	log("Saving project as new", dirname)
	
	project_name = popup_save_as.tbx_name.text
	project_author = popup_save_as.tbx_author.text
	project_description = popup_save_as.tbx_description.text
	
	load_folder = project_folder
	project_folder = dirname
	project_file = project_folder + "/" + filename_get_valid(project_name) + ".miproject"
	save_folder = project_folder
	
	with (obj_resource)
		if (id != mc_res)
			res_save()
	
	popup_close()
	
	project_save()
	
	toast_new(e_toast.POSITIVE, text_get("alert/project_created"))
	toast_add_action("alert/project_created_view", open_url, project_folder)
}
