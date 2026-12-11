function popup_armor_editor_draw()
{
	popup_current.preview.select = popup_current.armor_edit_preview
	popup_current.preview.last_select = popup_current.armor_edit_preview
	popup_current.preview.update = true
	preview_draw(popup_current.preview, dx, dy, 300, max(0, dh - 8))
	
	// Settings
	dx += 316
	dw = 310
	
	content_capwid = 128
	
	popup_armor_editor_draw_piece("helmet", 0)
	
	draw_divide(dx, dy, dw)
	dy += 8
	
	popup_armor_editor_draw_piece("chestplate", 4)
	
	draw_divide(dx, dy, dw)
	dy += 8
	
	popup_armor_editor_draw_piece("leggings", 8)
	
	draw_divide(dx, dy, dw)
	dy += 8
	
	popup_armor_editor_draw_piece("boots", 12)
	
	dy += 20
}
