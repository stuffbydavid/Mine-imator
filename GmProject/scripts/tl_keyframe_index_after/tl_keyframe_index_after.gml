function tl_keyframe_index_after(keyframes, marker)
{
	var left = 0;
	var right = ds_list_size(keyframes);

	while (left < right)
	{
		var middle = floor((left + right) / 2);

		if (keyframes[|middle].position > marker)
			right = middle
		else
			left = middle + 1
	}

	return left
}
