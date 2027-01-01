function tab_timeline_editor_block()
{
	if (!tl_edit.value_type[e_value_type.BLOCK])
		return 0
	
	var oldtemp = temp_edit;
	temp_edit = tl_edit.has_temp ? tl_edit.temp : tl_edit
	
	if (temp_edit.type = e_tl_type.BLOCK)
		tab_properties_library_block(tab.block)
	else // Special block model
		tab_properties_library_character()
		
	temp_edit = oldtemp
}
