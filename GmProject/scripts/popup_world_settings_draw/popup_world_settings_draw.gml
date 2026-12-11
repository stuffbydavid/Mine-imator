function popup_world_settings_draw()
{
	dw = dw / 2 - 10
	
	// Unload far away regions
	tab_control_switch()
	draw_switch("world_settings/unload_regions", dx, dy, popup_world_settings.unload_regions, popup_world_settings_unload_regions, "world_settings/unload_regions_tip")
	tab_next()
	
	// Filter settings
	draw_block_filter()

	dy += 12
}
