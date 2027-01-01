/// @desc Frees the pattern preview after the popup finishes closing.

function popup_pattern_editor_close()
{
	if (popup_current.pattern_edit_preview = null)
		return 0

	if (sprite_exists(popup_current.pattern_edit_preview.pattern_skin))
		texture_free(popup_current.pattern_edit_preview.pattern_skin)

	instance_destroy(popup_current.pattern_edit_preview, false)
	popup_current.pattern_edit_preview = null
}
