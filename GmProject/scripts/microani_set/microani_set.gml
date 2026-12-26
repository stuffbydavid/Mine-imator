/// @desc Sets the global micro animation.
/// @arg name
/// @arg script
/// @arg hover
/// @arg click
/// @arg active
/// @arg [disabled]
/// @arg [custom]
/// @arg [goalvalue]

function microani_set(name, script, hover, click, active, disabled = false, custom = false, goalval = 0)
{
	var aniname, animation;
	aniname = microani_prefix + name + string(script)
	animation = microanis[?aniname]
	
	// Create micro animation object if it doesn't already exist
	if (is_undefined(animation))
	{
		animation = new micro_animation(aniname)
		animation.active.init(active)
		animation.hover.init(hover)
		animation.holding.init(click)
		animation.disable.init(disabled)
		animation.custom.init(custom)
		animation.focus.init(active || click)
		animation.active_press.init(active && click)
		
		animation.goal_value = goalval
		animation.goal_ease = goalval
	}
		
	current_microani = animation
	current_microani.time_hidden = 0
		
	microani_arr[e_microani.HOVER] = current_microani.hover.value_ani_ease
	microani_arr[e_microani.PRESS] = current_microani.holding.value_ani_ease
	microani_arr[e_microani.ACTIVE] = current_microani.active.value_ani_ease
	microani_arr[e_microani.DISABLED] = current_microani.disable.value_ani_ease
	microani_arr[e_microani.CUSTOM] = current_microani.custom.value_ani_ease
	microani_arr[e_microani.FOCUS] = current_microani.focus.value_ani_ease
	microani_arr[e_microani.ACTIVE_PRESS] = current_microani.active_press.value_ani_ease
		
	microani_arr[e_microani.GOAL_EASE] = current_microani.goal_ease
}
