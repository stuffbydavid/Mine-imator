function value_animation() constructor
{
	self.init(0)
	
	static init = function(val)
	{
		value = val
		value_prev = val
		value_start = val
		value_ani_ease = val
		progress = 1.0
	}
	
	static update = function(amount, func = "easeoutquad")
	{
		if (value = value_prev && progress = 1)
			return 0
		
		if (value != value_prev)
		{
			value_start = value_ani_ease
			value_prev = value
			progress = 0
		}
		
		progress += amount
		
		if (app.setting_reduced_motion || progress >= 1)
		{
			self.init(value)
			return 0
		}
		
		value_ani_ease = lerp(value_start, value, ease(func, progress))
	}
}
