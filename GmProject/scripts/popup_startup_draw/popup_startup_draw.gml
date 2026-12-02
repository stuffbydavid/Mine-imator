function popup_startup_draw()
{
	var bannerheight, panelwidth, panelheight, buttonwidth, buttonx;
	bannerheight = 200
	panelwidth = 240
	panelheight = 288
	buttonwidth = panelwidth - (36 * 2)
	buttonx = dx + 36
	
	// Banner
	if (popup_startup.banner != null)
		draw_texture(popup_startup.banner, dx, dy, dw / texture_width(popup_startup.banner), bannerheight / texture_height(popup_startup.banner))
	else
		draw_box(dx, dy, dw, bannerheight, false, c_overlay, a_overlay)
	
	// Logo
	gpu_set_tex_filter(true)
	draw_sprite_ext(spr_logo, 0, dx + dw / 2, dy + bannerheight / 2, 518 / sprite_get_width(spr_logo), 66 / sprite_get_height(spr_logo), 0, c_white, draw_get_alpha())
	gpu_set_tex_filter(false)
	
	// Recent projects
	draw_box(dx + panelwidth, dy + bannerheight, dw - panelwidth, panelheight, false, c_level_middle, 1)
	popup_startup_draw_recent(dx + panelwidth, dy + bannerheight, dw - panelwidth, panelheight)
	
	// Buttons
	dy += bannerheight + 36
	
	if (draw_button_label("startup/new_project", buttonx, dy, buttonwidth, icons.FILE, e_button.PRIMARY))
	{
		popup_newproject_clear()
		popup_switch(popup_newproject)
	}
	dy += 32 + 12
	
	if (draw_button_label("startup/browse", buttonx, dy, buttonwidth, icons.FOLDER, e_button.SECONDARY))
	{
		if (project_load())
		{
			window_state = ""
			popup_close()
		}
	}
	dy += 32 + 12
	
	if (draw_button_label("startup/tutorials", buttonx, dy, buttonwidth, icons.TUTORIALS, e_button.SECONDARY))
		open_url(link_tutorials)
	dy += 32 + 12

	if (trial_version)
	{
		if (draw_button_label("startup/upgrade", buttonx, dy, buttonwidth, icons.STAR, e_button.SECONDARY))
		{
			popup_switch(popup_upgrade)
			popup_upgrade.page = 0
		}
	}

	// Icon buttons
	var iconcount, iconx;
	iconcount = 5
	dy = content_y + content_height - (36 + 24)
	iconx = dx + floor((panelwidth - (iconcount * 24 + (iconcount - 1) * 12)) / 2)
	
	if (draw_button_icon("startup/about", iconx, dy, 24, 24, false, icons.INFO, null, false, "toolbar/help/about"))
		popup_switch(popup_about)
	iconx += 24 + 12
	
	if (draw_button_icon("startup/site", iconx, dy, 24, 24, false, icons.WORLD, null, false, "about/site"))
		open_url(link_website)
	iconx += 24 + 12
	
	if (draw_button_icon("startup/forums", iconx, dy, 24, 24, false, icons.COMMENTS, null, false, "about/forums"))
		open_url(link_forums)
	iconx += 24 + 12
	
	if (draw_button_icon("startup/twitter", iconx, dy, 24, 24, false, icons.TWITTER, null, false, "about/twitter"))
		open_url(link_twitter)
	iconx += 24 + 12
	
	if (draw_button_icon("startup/discord", iconx, dy, 24, 24, false, icons.DISCORD, null, false, "about/discord"))
		open_url(link_discord)
	
	// Version
	var trial = (trial_version ? " " + text_get("startup/trial") : "");
	draw_label("v" + version_get() + trial, content_x + 8, content_y + content_height - 8, fa_left, fa_bottom, c_text_secondary, a_text_secondary, font_caption)

	// Border
	draw_outline(content_x, content_y, content_width, content_height, 1, c_border, a_border, true)
}
