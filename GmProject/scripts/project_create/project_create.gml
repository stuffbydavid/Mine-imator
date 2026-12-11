/// @desc Creates a new project from the newproject dialog settings.

function project_create()
{
	var dirname = setting_project_folder + popup_new_project.folder;
	
	directory_create_lib(setting_project_folder)
	directory_create_lib(dirname)
	
	if (!directory_exists_lib(dirname))
	{
		error("error/new_project_access")
		return 0
	}
	
	log("Creating project", dirname)
	
	project_reset()
	
	project_name = popup_new_project.tbx_name.text
	project_author = popup_new_project.tbx_author.text
	project_description = popup_new_project.tbx_description.text
	
	project_folder = dirname
	project_file = project_folder + "/" + filename_get_valid(project_name) + ".miproject"
	
	popup_close()
	
	// Add the selected resource pack to the new project
	if (popup_current = popup_new_project && setting_project_pack != "")
	{
		var packfn = packs_directory_get() + setting_project_pack;
		if (file_exists_lib(packfn))
		{
			var packres = new_res(packfn, e_res_type.PACK);
			packres.loaded = true
			with (packres)
				res_load()
		
			action_project_pack(packres)
		}
	}
	project_save()
	
	toast_new(e_toast.POSITIVE, text_get("alert/project_created"))
	toast_add_action("alert/project_created_view", open_url, project_folder)
	toast_last.dismiss_time = 10
}
