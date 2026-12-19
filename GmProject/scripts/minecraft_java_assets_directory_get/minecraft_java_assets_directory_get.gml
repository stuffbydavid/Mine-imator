/// CppSeparate ArrType minecraft_java_assets_directory_get()
/// @desc Returns an array of Minecraft Java asset cache directories.

function minecraft_java_assets_directory_get()
{
	return [ minecraft_java_directory_get() + "/assets" ]
}
