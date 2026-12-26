/// @desc Releases the blockstate variants and render models for the resource.

function res_clear_pack_block_models()
{
	if (block_state_id_model_map != null)
	{
		ds_map_destroy(block_state_id_model_map)
		block_state_id_model_map = null
	}

	if (block_state_file_list = null)
		return 0

	for (var i = 0; i < ds_list_size(block_state_file_list); i++)
	{
		with (block_state_file_list[|i])
		{
			for (var v = 0; v < array_length(state_file_variants); v++)
			{
				with (state_file_variants[v])
				{
					for (var m = 0; m < model_amount; m++)
						block_render_model_destroy(model[m])
					
					instance_destroy()
				}
			}

			ds_map_destroy(state_id_map)
			
			instance_destroy()
		}
	}

	ds_list_destroy(block_state_file_list)
	block_state_file_list = null
}
