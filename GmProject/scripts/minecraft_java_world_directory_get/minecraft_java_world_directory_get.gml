/// CppSeparate ArrType minecraft_java_world_directory_get()
/// @desc Returns an array of Minecraft Java saves directories.

function minecraft_java_world_directory_get()
{
	return [ minecraft_java_directory_get() + "/saves" ]
}
