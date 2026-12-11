function bench_draw_settings_world()
{
	bench_buttons_hidden = true

	draw_tooltip_label("bench/world_tip_1", icons.INFO, e_toast.INFO)
	dy += 8
	draw_tooltip_label("bench/world_tip_2", null, e_toast.INFO)
	dy += ui_large_height

	// Import from world
	tab_control(48)
	if (draw_button_label("bench/import_from_world", dx + dw / 2, dy, 200, icons.SCENERY_IMPORT, e_button.FILLED_BIG, null, e_anchor.CENTER))
		world_import_begin(false)
	tab_next()
}
