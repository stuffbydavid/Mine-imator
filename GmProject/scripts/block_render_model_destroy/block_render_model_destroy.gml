/// @desc Destroys a render model and pushes its builder index to the free list.

function block_render_model_destroy(model)
{
	with (model)
	{
		if (opaque != null)
			block_render_model_destroy(opaque)

		for (var e = 0; e < element_amount; e++)
			instance_destroy(element[e])

		block_rendermodels[@rendermodel_id] = null
		ds_stack_push(block_rendermodels_free_index, rendermodel_id)
		
		instance_destroy()
	}
}
