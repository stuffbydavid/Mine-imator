/// @arg name

function micro_animation(name) constructor
{
	ds_list_add(microani_list, self)
	ds_map_add(microanis, name, self)
	
	key = name
	time_hidden = 0
	
	active = new value_animation()
	hover = new value_animation()
	holding = new value_animation()
	disable = new value_animation()
	custom = new value_animation()
	focus = new value_animation()
	active_press = new value_animation()
	
	goal_value = 0
	goal_ease = 0
	
	static update = function(elapsedms)
	{
		var amount, pressamount;
		amount = elapsedms / 120
		pressamount = (holding.value ? (amount * 2) : amount)
		active.update(amount)
		hover.update(amount)
		holding.update(pressamount)
		disable.update(amount)
		custom.update(amount)
		
		focus.value = (active.value || holding.value)
		focus.update(pressamount)
		
		// Keep the pressed color while turning inactive
		if (active.value)
			active_press.value = holding.value
		else if (focus.value_ani_ease = 0)
			active_press.init(0)
		active_press.update(pressamount)
		
		if (goal_ease != goal_value)
		{
			goal_ease = lerp(goal_value, goal_ease, power(0.5, elapsedms / 25))
			
			if (app.setting_reduced_motion || abs(goal_value - goal_ease) < 0.01)
				goal_ease = goal_value
		}
	}
}
