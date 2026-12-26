function action_toolbar_exit()
{
	if (app_event_game_end())
	{
		window_state = "exit"
		game_end()
	}
}
