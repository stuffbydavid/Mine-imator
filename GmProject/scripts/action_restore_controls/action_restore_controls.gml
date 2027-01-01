function action_restore_controls()
{
	if (!question(text_get("question/restore_controls")))
		return 0
	
	keybinds_reset_default()
	
	setting_move_speed = 1
	setting_first_person_move_speed = 0.8
	setting_look_sensitivity = 1
	setting_fast_modifier = 3
	setting_slow_modifier = 0.25

	setting_first_person_minecraft_keybinds = false
	build_first_person_fast = false
}
