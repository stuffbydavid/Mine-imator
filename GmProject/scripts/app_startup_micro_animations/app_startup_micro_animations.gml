/// @desc Sets up micro animations for use with components.

function app_startup_micro_animations()
{
	globalvar microani_arr, current_microani, microani_offscreen, microani_list, microani_delete_list;
	globalvar microanis, microani_prefix;
	
	microani_arr = [ 0, 0, 0, 0, 0, 0, 0, 0 ]
	
	microani_list = ds_list_create()
	microani_delete_list = ds_list_create()
	
	microanis = ds_map_create()
	microani_prefix = ""
	
	// Used by components that aren't drawn
	microani_offscreen = new micro_animation("")
	ds_list_delete_value(microani_list, microani_offscreen)
	ds_map_delete(microanis, "")
	current_microani = microani_offscreen
}
