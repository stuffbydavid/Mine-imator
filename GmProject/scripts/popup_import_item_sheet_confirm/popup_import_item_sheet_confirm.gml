/// @desc Imports the selected item sheet.

function popup_import_item_sheet_confirm()
{
	if (popup_current.value_script != null)
		script_execute(popup_current.value_script, e_option.IMPORT_ITEM_SHEET_DONE)
	else
		action_res_image_load(popup_current.filename, e_res_type.ITEM_SHEET)

	popup_close()
}
