/// @desc Returns the block's state IDs that match every condition, in ascending order, without testing each state ID.
/// @arg block
/// @arg conditions

function block_get_matching_state_ids(block, conds)
{	
	// Blocks without states only have state ID 0, which matches when there are no conditions
	if (block.states_map = null)
	{
		for (var c = 0; c < array_length(conds); c++)
			if (is_array(conds[c]) && array_length(conds[c]) > 0)
				return []
		
		return [ 0 ]
	}
	
	// Sort the states by value_id, the multiplier of each state in the state ID
	var statearr, statecount, key;
	statearr = []
	statecount = 0
	key = ds_map_find_first(block.states_map)
	
	while (!is_undefined(key))
	{
		var state, pos;
		state = block.states_map[?key]
		pos = statecount
		while (pos > 0 && statearr[pos - 1].value_id > state.value_id)
		{
			statearr[pos] = statearr[pos - 1]
			pos--
		}
		statearr[pos] = state
		statecount++
		
		key = ds_map_find_next(block.states_map, key)
	}
	
	// Mark which values of each state pass the conditions, states without conditions allow every value
	var allowed = array_create(statecount, null);
	
	for (var c = 0; c < array_length(conds); c++)
	{
		var vars = conds[c];
		if (!is_array(vars))
			continue
		
		for (var i = 0; i < array_length(vars); i += 2)
		{
			var state, val, mask, index;
			state = block.states_map[?vars[i]]
			if (is_undefined(state))
				return []
			
			val = vars[i + 1]
			mask = array_create(state.value_amount, false)
			
			if (is_array(val)) // Any of these values
			{
				for (var j = 0; j < array_length(val); j++)
				{
					index = state.value_map[?val[j]]
					if (!is_undefined(index))
						mask[index] = true
				}
			}
			else
			{
				index = state.value_map[?val]
				if (!is_undefined(index))
					mask[index] = true
			}
			
			for (var s = 0; s < statecount; s++)
			{
				if (statearr[s] != state)
					continue
				
				if (is_array(allowed[s]))
					for (var v = 0; v < state.value_amount; v++)
						mask[v] = (mask[v] && allowed[s][v])
				
				allowed[s] = mask
				break
			}
		}
	}
	
	// Combine the allowed values into state IDs, starting with the smallest value_id so the result stays sorted
	var ids, idcount;
	ids = [ 0 ]
	idcount = 1
	
	for (var s = 0; s < statecount; s++)
	{
		var state, mask, newids, newcount;
		state = statearr[s]
		mask = allowed[s]
		newids = []
		newcount = 0
		
		for (var v = 0; v < state.value_amount; v++)
		{
			if (is_array(mask) && !mask[v])
				continue
			
			var offset = v * state.value_id;
			for (var i = 0; i < idcount; i++)
				newids[newcount++] = ids[i] + offset
		}
		
		ids = newids
		idcount = newcount
		
		if (idcount = 0)
			break
	}
	
	return ids
}
