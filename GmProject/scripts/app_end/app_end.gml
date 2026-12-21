function app_end()
{
	if (app_event_game_end())
	{
		project_changed = false // Prevent save warning from appearing twice
		game_end()
	}
}
