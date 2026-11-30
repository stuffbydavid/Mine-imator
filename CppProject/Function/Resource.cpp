#include "Generated/GmlFunc.hpp"
#include "Generated/Scripts.hpp"

#include "Asset/DataStructure.hpp"
#include "Asset/Object.hpp"

#include <QCryptographicHash>
#include <QDirIterator>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QStringBuilder>
#include <QtEndian>

#define ZIP_STATIC
#include <zip.h>

namespace CppProject
{
	static QString PackModelPath(const QString& name, IntType packId, const Map* defaults = nullptr)
	{
		const int colon = name.indexOf(QLatin1Char(':'));
		const QString vanilla = QStringLiteral("minecraft");
		const QStringRef ns = colon < 0 ? QStringRef(&vanilla) : name.leftRef(colon);
		const QStringRef model = name.midRef(colon + 1);

		if (ns.isEmpty() || model.isEmpty() ||
			ns.contains(QLatin1Char('/')) ||
			name.contains(QLatin1Char('\\')) ||
			model.contains(QLatin1Char(':')) ||
			model.startsWith(QLatin1Char('/')))
			return {};

		if (ns == QLatin1String("..") ||
			model == QLatin1String("..") ||
			model.startsWith(QLatin1String("../")) ||
			model.endsWith(QLatin1String("/..")) ||
			model.contains(QLatin1String("/../")))
			return {};

		const QString path = QLatin1String("assets/") % ns % QLatin1String("/models/") % model % QLatin1String(".json");
		if (ns != QLatin1String("minecraft") || model.contains(QLatin1Char('/')))
			return path;

		// Older blockstates omit the block folder
		const StringType key(path);
		if (packId != null_)
		{
			const obj_resource* pack = ObjType(obj_resource, packId);
			const Map* packJsons = FindMap(pack->block_json_map);
			if (packJsons && packJsons->Contains(key))
				return path;
		}
		
		if (!defaults)
			defaults = FindMap(ObjType(obj_resource, global::mc_res)->block_json_map);
		
		if (defaults && defaults->Contains(key))
			return path;

		return QLatin1String("assets/minecraft/models/block/") % model.toString().toLower() % QLatin1String(".json");
	}

	IntType BlockJsonHash(const Map* hashes)
	{
		if (!hashes || hashes->map.isEmpty())
			return 0;

		QMap<QString, quint64> sorted;
		for (auto it = hashes->map.constBegin(); it != hashes->map.constEnd(); ++it)
			sorted.insert(it.key().ToStr().QStr(), quint64(it.value().value.ToInt()));

		QCryptographicHash hash(QCryptographicHash::Sha256);
		for (auto it = sorted.constBegin(); it != sorted.constEnd(); ++it)
		{
			const QByteArray path = it.key().toUtf8();
			const quint32 length = qToBigEndian(quint32(path.size()));
			const quint64 fileHash = qToBigEndian(it.value());
			hash.addData(reinterpret_cast<const char*>(&length), sizeof(length));
			hash.addData(path);
			hash.addData(reinterpret_cast<const char*>(&fileHash), sizeof(fileHash));
		}

		return qFromBigEndian<quint64>(hash.result().constData());
	}

	static bool BlockJsonPathValid(const QString& path)
	{
		if (!path.startsWith("assets/") || !path.endsWith(".json") || QDir::cleanPath(path) != path)
			return false;

		int separator = path.indexOf('/', 7);
		if (separator <= 7)
			return false;

		const QString asset = path.mid(separator + 1);
		return asset.startsWith("models/") ||
			   asset.startsWith("blockstates/") ||
			   asset.startsWith("blockstates_added/");
	}

	StringType block_get_model_path(StringType model, IntType packId)
	{
		return PackModelPath(model.QStr(), packId);
	}

	IntType res_get_pack_blockstates(Scope<obj_resource> self)
	{
		obj_resource* res = self.object;
		obj_resource* mc = ObjType(obj_resource, global::mc_res);
		const Map* packJsons = FindMap(res->block_json_map);
		const Map* mcJsons = FindMap(mc->block_json_map);

		Map* affected = new Map();
		if (!packJsons || packJsons->map.isEmpty() || !mcJsons)
			return affected->id;

		// Reuse the default parent and blockstate references across pack imports
		static QMultiHash<QString, QString> dependents;
		static quint64 baselineHash = 0;
		if (baselineHash != quint64(mc->block_json_hash))
		{
			dependents.clear();
			baselineHash = quint64(mc->block_json_hash);

			for (auto it = mcJsons->map.constBegin(); it != mcJsons->map.constEnd(); ++it)
			{
				const QString path = it.key().ToStr().QStr();
				const QJsonObject json = QJsonDocument::fromJson(it.value().value.ToStr().ToUtf8()).object();

				auto add = [&](const QString& model)
				{
					const QString modelPath = PackModelPath(model, null_, mcJsons);
					if (!modelPath.isEmpty())
						dependents.insert(modelPath, path);
				};

				auto addVariant = [&](const QJsonValue& variant)
				{
					if (variant.isArray())
						for (const auto& option : variant.toArray())
							add(option.toObject().value("model").toString());
					else
						add(variant.toObject().value("model").toString());
				};

				add(json.value("parent").toString());

				const QJsonObject variants = json.value("variants").toObject();
				for (const auto& variant : variants)
					addVariant(variant);
				
				for (const auto& part : json.value("multipart").toArray())
					addVariant(part.toObject().value("apply"));
			}
		}

		QStringList pending;
		for (auto it = packJsons->map.constBegin(); it != packJsons->map.constEnd(); ++it)
			pending.append(it.key().ToStr().QStr());

		while (!pending.isEmpty())
		{
			QString path = pending.takeLast();
			StringType key(path);
			if (affected->Contains(key))
				continue;

			affected->Set(key, { true, 0 });
			auto range = dependents.equal_range(path);
			for (auto it = range.first; it != range.second; ++it)
				pending.append(it.value());
		}

		return affected->id;
	}

	IntType JsonStringHash(const QByteArray& bytes);

	void res_load_pack_block_jsons(Scope<obj_resource> self, StringType dir)
	{
		obj_resource* res = self.object;

		if (res->block_json_map != null_)
			ds_map_destroy(res->block_json_map);
		if (res->block_json_hash_map != null_)
			ds_map_destroy(res->block_json_hash_map);

		Map* jsonMap = new Map();
		Map* hashMap = new Map();
		res->block_json_map = jsonMap->id;
		res->block_json_hash_map = hashMap->id;

		Map* mcHashMap = nullptr;
		if (res->id != global::mc_res)
		{
			obj_resource* mcRes = ObjType(obj_resource, global::mc_res);
			if (mcRes->block_json_hash_map != null_)
				mcHashMap = FindMap(mcRes->block_json_hash_map);
		}

		const QDir assets(QDir(dir.QStr()).filePath("assets"));
		for (const QString& ns : assets.entryList(QDir::Dirs | QDir::NoDotAndDotDot))
		for (const QString& folder : { QString("blockstates"), QString("blockstates_added"), QString("models") })
		{
			const QString prefix = "assets/" + ns + "/" + folder + "/";
			QDir root(assets.filePath(ns + "/" + folder));
			QDirIterator it(root.path(), { "*.json" }, QDir::Files, QDirIterator::Subdirectories);
			while (it.hasNext())
			{
				QFile file(it.next());
				if (!file.open(QIODevice::ReadOnly))
					continue;

				QString key = prefix + root.relativeFilePath(file.fileName());
				if (!BlockJsonPathValid(key))
					continue;

				QByteArray bytes = file.readAll();
				if (bytes.startsWith("\xEF\xBB\xBF"))
					bytes.remove(0, 3);
				bytes = bytes.trimmed();

				IntType hash = JsonStringHash(bytes);
				StringType relKey(key);
				if (mcHashMap)
				{
					auto found = mcHashMap->map.constFind(relKey);
					if (found != mcHashMap->map.constEnd() && found.value().value.ToInt() == hash)
						continue;
				}

				hashMap->Set(relKey, { hash, 0 });
				jsonMap->Set(relKey, { StringType(QString::fromUtf8(bytes)), 0 });
			}
		}

		res->block_json_hash = BlockJsonHash(hashMap);
	}

	BoolType zip_is_resource_pack(StringType filename)
	{
		int err;
		std::string filenameStd = filename.ToStdString();
		struct zip* archive = zip_open(filenameStd.c_str(), 0, &err);
		if (!archive)
			return false;

		BoolType found = zip_name_locate(archive, "pack.mcmeta", 0) >= 0;
		IntType entries = zip_get_num_entries(archive, 0);
		for (IntType i = 0; !found && i < entries; i++)
		{
			const char* name = zip_get_name(archive, i, 0);
			found = name && QString::fromUtf8(name).startsWith("assets/");
		}

		zip_close(archive);

		return found;
	}

	BoolType zip_extract_file(StringType source, StringType entry, StringType destination)
	{
		int err;
		std::string sourceStd = source.ToStdString();
		struct zip* archive = zip_open(sourceStd.c_str(), 0, &err);
		if (!archive)
			return false;

		std::string entryStd = entry.ToStdString();
		struct zip_file* fileIn = zip_fopen(archive, entryStd.c_str(), 0);
		QFile fileOut(destination);

		BoolType success = fileIn && fileOut.open(QFile::WriteOnly);
		if (success)
		{
			char buffer[4096];
			qint64 read;
			while ((read = zip_fread(fileIn, buffer, sizeof(buffer))) > 0)
			{
				if (fileOut.write(buffer, read) != read)
				{
					success = false;
					break;
				}
			}

			if (read < 0)
				success = false;
		}

		if (fileIn)
			zip_fclose(fileIn);

		zip_close(archive);

		return success;
	}
}
