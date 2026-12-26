function file_lib_startup()
{
	globalvar buffer_current;
	
	// GameMaker needs the save directory before the file library copies temporary files
	if (!is_cpp())
	{
		var dir = file_directory_get();
		directory_create_lib(dir)
		if (!directory_exists_lib(dir))
		{
			log("Couldn't create directory", dir)
			return false
		}

		return true
	}
	
	// Define directories
	log("working_directory", working_directory)
	if (!directory_exists_lib(working_directory))
	{
		log("directory broken")
		access_error()
		return false
	}
	
	// Write access
	var surf, tmpfile1, tmpfile2;
	surf = surface_create(32, 32)
	tmpfile1 = file_directory_get() + "tmp.png" // Can I write to file bundle?
	tmpfile2 = data_directory + "tmp.png" // Can I copy to installation folder?
	
	log("Trying to save files")
	file_delete_lib(tmpfile1)
	file_delete_lib(tmpfile2)
	surface_save(surf, tmpfile1)
	file_copy_lib(tmpfile1, tmpfile2)
	
	surface_free(surf)
	
	if (!file_exists_lib(tmpfile1))
	{
		log("Couldn't save to file_directory")
		access_error()
		return false
	}
	
	if (!file_exists_lib(tmpfile2))
	{
		log("Couldn't save to data_directory")
		access_error()
		return false
	}
	
	log("surface_save OK")
	
	var tex1, tex2;
	tex1 = texture_create(tmpfile1, false) // Can I load textures from file bundle?
	tex2 = texture_create(tmpfile2, false) // Can I load textures from installation folder?
	
	if (tex1 < 0 || texture_width(tex1) != 32 || texture_height(tex1) != 32)
	{
		log("Couldn't load texture from file_directory")
		access_error()
		return false
	}
	
	if (tex2 < 0 || texture_width(tex2) != 32 || texture_height(tex2) != 32)
	{
		log("Couldn't load texture from data_directory")
		access_error()
		return false
	}
	
	log("texture_create OK")
	
	file_delete_lib(tmpfile1) // Can I delete from file bundle?
	file_delete_lib(tmpfile2) // Can I delete from installation folder?
	
	if (file_exists_lib(tmpfile1))
	{
		log("Couldn't delete from file_directory")
		access_error()
		return false
	}
	
	if (file_exists_lib(tmpfile1))
	{
		log("Couldn't delete from data_directory")
		access_error()
		return false
	}
	
	log("file_delete_lib OK")
	
	return true
}
