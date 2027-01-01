/// @desc Execute scripts in clicked item lists.

function app_update_lists()
{
	var oldtemp, targettemp;
	oldtemp = temp_edit
	targettemp = list_item_temp_edit
	list_item_temp_edit = null

	if (list_item_script = null)
		return 0

	camera_effect_type_edit = list_item_camera_effect_edit_type

	if (targettemp != null)
		temp_edit = targettemp

	if (targettemp != null && !instance_exists(targettemp))
		temp_edit = oldtemp
	else if (is_undefined(list_item_script_value))
		script_execute(list_item_script)
	else
		script_execute(list_item_script, list_item_script_value)

	if (targettemp != null && temp_edit = targettemp)
		temp_edit = oldtemp

	list_item_script = null
	list_item_script_value = null
	list_item_camera_effect_edit_type = null
	list_item_value = null

	camera_effect_type_edit = null
}
