/// CppSeparate BoolType ds_list_valid(VarType)

function ds_list_valid(list)
{
	return (is_handle(list) && ds_exists(list, ds_type_list))
}
