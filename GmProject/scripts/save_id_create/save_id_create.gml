/// @desc Creates a new unique save ID.

function save_id_create()
{
	// Hidden objects use their own seed to keep save IDs the same on redo
	var hidden, saveid;
	hidden = (temp_creator != app || res_creator != app)
	random_set_seed(hidden ? save_id_seed_hidden : save_id_seed)
	
	do
	{
		saveid = ""
		repeat (16)
			saveid += chr(choose(
				irandom_range(ord("0"), ord("9")),
				irandom_range(ord("A"), ord("Z"))
			))
	}
	until (save_id_find(saveid) = null)
	
	if (hidden)
		save_id_seed_hidden--
	else
		save_id_seed++
	
	return saveid
}
