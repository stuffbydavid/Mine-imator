/// @desc Adds a new resource or replaces an existing one. Returns the new resource instance.
/// @arg filename
/// @arg type

function new_res(fn, type)
{
	var res, newfn, replaced, packfn, snapshot;
	
	if (filename_ext(fn) = ".zip" && type != e_res_type.PACK_UNZIPPED)
		type = e_res_type.PACK
	
	if (type = e_res_type.PACK || type = e_res_type.PACK_UNZIPPED)
	{
		directory_create_lib(packs_directory_get())
		
		// Copy to Packs/ directory
		packfn = packs_directory_get() + filename_name(fn)
		if (fn != packfn)
			if (file_copy_lib(fn, packfn))
				fn = packfn
	}

	res = null
	replaced = false
	snapshot = false
	newfn = project_folder + "/" + filename_name(fn)

	if (type = e_res_type.PACK || type = e_res_type.PACK_UNZIPPED)
		newfn = packs_directory_get() + filename_name(fn)
	
	// Check replace
	with (obj_resource)
	{
		if (string_lower(filename) != string_lower(filename_name(fn)))
			continue

		if (self.type = type && res = null)
			res = id

		if (type = e_res_type.SCHEMATIC && self.type = e_res_type.FROM_WORLD)
			snapshot = true
	}
	
	var copied = false;
	if (snapshot) // Keep world snapshots separate from imported schematics
	{
		res = null
		copied = true
	}
	else if (res != null) // Existing resource found
	{
		if (question(text_get("question/replace", filename_name(fn))))
			replaced = true
		else
		{
			res = null
			copied = true
		}
	}

	if (copied)
	{
		if (type = e_res_type.SCHEMATIC)
			newfn = project_folder + "/" + res_get_world_filename(filename_new_ext(filename_name(fn), ""), filename_ext(fn))
		else
			newfn = filename_get_unique(newfn)

		file_copy_lib(fn, newfn)
	}
	
	// Add new
	if (res = null)
	{
		res = new_obj(obj_resource)
		res.type = type
		res.copied = copied
		with (res)
			res_add_lists()
	}
	
	res.filename = filename_name(newfn)
	res.replaced = replaced
	if (copied)
		load_folder = filename_dir(newfn)
	else
		load_folder = filename_dir(fn)
	save_folder = project_folder
	
	log("Add resource", res_type_name_list[|type])
	log("filename", res.filename)
	
	return res
}
