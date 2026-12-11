/// @desc Adds a button to a popup.

function popup_add_button(popup, name, icon = null, script = null, type = e_button.FILLED, disabled = false, visible = true)
{
	array_add(popup.button_data, [ name, icon, script, type, disabled, visible ], false)
}
