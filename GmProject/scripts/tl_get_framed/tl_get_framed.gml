/// @desc Returns whether the item or block is attached to an item frame.

function tl_get_framed()
{
	if (type != e_tl_type.ITEM && !type_is_block(type))
		return false

	if (parent = null || parent = app || parent.type != e_tl_type.MODEL_PART || parent.model_part_name != "item_frame")
		return false

	var frame = parent.part_of;
	return (frame != null && frame.type = e_tl_type.SPECIAL_BLOCK && frame.temp != null && frame.temp.model_name = "item_frame")
}
