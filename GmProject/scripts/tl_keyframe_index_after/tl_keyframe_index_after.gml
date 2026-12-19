/// @arg keyframes
/// @arg marker

function tl_keyframe_index_after(kflist, marker)
{
	var left, right;
	left = 0
	right = ds_list_size(kflist)

	while (left < right)
	{
		var mid = floor((left + right) / 2);

		if (kflist[|mid].position > marker)
			right = mid
		else
			left = mid + 1
	}

	return left
}
