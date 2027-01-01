/// @desc Registering history for a generic action.
/// @arg script
/// @arg [saveidseed]

function history_set(script, saveidseed = null)
{
	history_pop()
	history_push()
	
	//log("Action", script_get_name(script))
	
	var hobj = new_history(script);
	history[0] = hobj
	
	if (saveidseed != null)
		hobj.save_save_id_seed = saveidseed
	
	return hobj
}
