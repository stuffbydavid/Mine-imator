/// @desc Changes the first-person movement speed modifier.

function action_setting_first_person_move_speed(value, add)
{
	setting_first_person_move_speed = setting_first_person_move_speed * add + value
}
