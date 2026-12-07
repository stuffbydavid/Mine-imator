#include "Generated/Scripts.hpp"

#include <QStandardPaths>

namespace CppProject
{
	// Add an existing directory once, including when accessed through a symbolic link
	static void MinecraftJavaDirectoryAdd(QStringList& dirs, const QString& path)
	{
		if (path.isEmpty() || !QFileInfo(path).isDir())
			return;

		QString dir = QFileInfo(path).canonicalFilePath();
		if (!dir.isEmpty() && !dirs.contains(dir))
			dirs.append(dir);
	}

	// Find the default game and launcher roots without searching unrelated folders
	static QStringList MinecraftJavaDirectories()
	{
		QString home = QDir::homePath();
		QString localData = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
		QString data = localData;
#if OS_WINDOWS
		data = QFileInfo(minecraft_java_directory_get()).path();
#endif
		QStringList roots;
		MinecraftJavaDirectoryAdd(roots, minecraft_java_directory_get());
		for (const QString& name : { "PrismLauncher", "MultiMC", "multimc", "PolyMC", "ModrinthApp", "com.modrinth.theseus", "ATLauncher" })
			MinecraftJavaDirectoryAdd(roots, data + "/" + name);

		MinecraftJavaDirectoryAdd(roots, home + "/scoop/persist/prismlauncher");
		MinecraftJavaDirectoryAdd(roots, localData + "/ATLauncher");
		MinecraftJavaDirectoryAdd(roots, home + "/curseforge/minecraft");
		MinecraftJavaDirectoryAdd(roots, QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation) + "/curseforge/minecraft");

		// FTB stores its shared installation in bin and its worlds in instances
		MinecraftJavaDirectoryAdd(roots, home + "/.ftba");
		MinecraftJavaDirectoryAdd(roots, localData + "/.ftba");
		MinecraftJavaDirectoryAdd(roots, data + "/.ftba");

		// GDLauncher keeps its default runtime in the app data folder
		for (const QString& name : { "gdlauncher_carbon", "gdlauncher_next" })
		{
			MinecraftJavaDirectoryAdd(roots, data + "/" + name);
			MinecraftJavaDirectoryAdd(roots, data + "/" + name + "/data");
		}

		// Flatpak launchers have separate application data directories
		for (const QString& path : {
			"org.prismlauncher.PrismLauncher/data/PrismLauncher",
			"org.polymc.PolyMC/data/PolyMC",
			"com.modrinth.ModrinthApp/data/ModrinthApp",
			"com.modrinth.ModrinthApp/data/com.modrinth.theseus",
			"com.atlauncher.ATLauncher/data/ATLauncher" })
			MinecraftJavaDirectoryAdd(roots, home + "/.var/app/" + path);

#if OS_MAC
		// MultiMC can keep its data inside the application bundle
		MinecraftJavaDirectoryAdd(roots, "/Applications/MultiMC.app/Data");
		MinecraftJavaDirectoryAdd(roots, home + "/Applications/MultiMC.app/Data");
#endif

		QStringList dirs;
		for (const QString& root : roots)
		{
			MinecraftJavaDirectoryAdd(dirs, root);
			MinecraftJavaDirectoryAdd(dirs, root + "/Install");
			MinecraftJavaDirectoryAdd(dirs, root + "/bin");

			// Instance folders keep their own saves while sharing the launcher's assets
			for (const QString& name : { "instances", "Instances", "profiles" })
			{
				QString container = root + "/" + name;
				if (!QDir(container).exists())
					continue;

				for (const QFileInfo& instance : QDir(container).entryInfoList(QDir::Dirs | QDir::NoDotAndDotDot))
				{
					MinecraftJavaDirectoryAdd(dirs, instance.filePath());
					MinecraftJavaDirectoryAdd(dirs, instance.filePath() + "/.minecraft");
					MinecraftJavaDirectoryAdd(dirs, instance.filePath() + "/minecraft");
					MinecraftJavaDirectoryAdd(dirs, instance.filePath() + "/instance");
				}
			}
		}

		return dirs;
	}

	// Return the shared asset caches from installed launchers
	ArrType minecraft_java_assets_directory_get()
	{
		QStringList dirs;
		for (const QString& root : MinecraftJavaDirectories())
		{
			MinecraftJavaDirectoryAdd(dirs, root + "/assets");
			MinecraftJavaDirectoryAdd(dirs, root + "/meta/assets");
		}

		ArrType result;
		for (const QString& dir : dirs)
			result.Append(StringType(dir));
		
		return result;
	}

	// Return the saves folders from the default game directory and launcher instances
	ArrType minecraft_java_world_directory_get()
	{
		QStringList dirs;
		for (const QString& root : MinecraftJavaDirectories())
			MinecraftJavaDirectoryAdd(dirs, root + "/saves");

		ArrType result;
		for (const QString& dir : dirs)
			result.Append(StringType(dir));
		
		return result;
	}
}
