/// @desc Discards the pattern editor changes.

function popup_pattern_editor_cancel()
{
	array_add(pattern_update, popup_current.pattern_edit)
	popup_close()
}
