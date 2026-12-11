#include "Generated/GmlFunc.hpp"
#include "Generated/Scripts.hpp"

#include "Asset/DataStructure.hpp"
#include "Asset/Object.hpp"
#include "Asset/Sprite.hpp"
#include "Render/TexturePage.hpp"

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
	// Resolve a Minecraft model reference to a path inside the asset tree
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

		// Keep model references inside their namespace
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

	// Combine per-file hashes into a cache key for the pack's block JSON files
	IntType BlockJsonHash(const Map* hashes)
	{
		if (!hashes || hashes->map.isEmpty())
			return 0;

		// Use path order for a stable hash regardless of file discovery order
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

	// Accept normalized JSON paths under a namespace's model or blockstate directories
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

				// Index each reference by the model it depends on
				auto addModel = [&](const QString& model)
				{
					const QString modelPath = PackModelPath(model, null_, mcJsons);
					if (!modelPath.isEmpty())
						dependents.insert(modelPath, path);
				};

				auto addVariant = [&](const QJsonValue& variant)
				{
					if (variant.isArray())
						for (const auto& option : variant.toArray())
							addModel(option.toObject().value("model").toString());
					else
						addModel(variant.toObject().value("model").toString());
				};

				addModel(json.value("parent").toString());

				const QJsonObject variants = json.value("variants").toObject();
				for (const auto& variant : variants)
					addVariant(variant);

				for (const auto& part : json.value("multipart").toArray())
					addVariant(part.toObject().value("apply"));
			}
		}

		// Start with overrides and follow their dependents through the default assets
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

		// Load block JSON files and their hashes from the extracted pack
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

				// Skip files whose JSON matches Minecraft apart from formatting whitespace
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

		// Clear previous custom texture slots to rebuild from new models
		if (res->block_texture_custom_list != null_)
		{
			ds_list_destroy(res->block_texture_custom_list);
			res->block_texture_custom_list = null_;
		}

		if (res->block_texture_ani_custom_list != null_)
		{
			ds_list_destroy(res->block_texture_ani_custom_list);
			res->block_texture_ani_custom_list = null_;
		}

		if (res->block_texture_slot_map != null_)
		{
			ds_map_destroy(res->block_texture_slot_map);
			res->block_texture_slot_map = null_;
		}
	}

	void res_load_pack_block_texture_slots(Scope<obj_resource> self, StringType dir)
	{
		obj_resource* res = self.object;
		const List* models = FindList(res->block_model_load_list);
		if (!models || models->vec.isEmpty())
			return;

		const QDir assets(QDir(dir.QStr()).filePath("assets"));

		// Assign pack textures after the default slots in each sheet
		const obj_minecraft_assets* mcAssets = ObjType(obj_minecraft_assets, global::mc_assets);
		const Map* mcSlots = FindMap(mcAssets->block_texture_slot_map);
		if (!mcSlots)
			return;

		QSet<QString> refTextures;

		// Each queued variant starts with its parsed model ID
		QSet<IntType> checkedModels;
		for (const auto& entry : models->vec)
		{
			const IntType modelId = entry.value.Value(0).ToInt();
			if (checkedModels.contains(modelId))
				continue;

			checkedModels.insert(modelId);

			// Child texture keys take precedence and the first model with elements supplies the faces
			QHash<QString, QString> textureNames;
			const obj_block_load_model_file* elementModel = nullptr;
			for (const auto* model = ObjTypeOpt(obj_block_load_model_file, modelId); model;
				model = ObjTypeOpt(obj_block_load_model_file, model->parent))
			{
				if (!elementModel && model->element_amount > 0)
					elementModel = model;

				const Map* textures = FindMap(model->texture_map);
				if (!textures)
					continue;

				for (auto it = textures->map.constBegin(); it != textures->map.constEnd(); ++it)
				{
					const QString key = it.key().ToStr().QStr();
					if (!textureNames.contains(key))
						textureNames.insert(key, it.value().value.ToStr().QStr());
				}
			}

			if (!elementModel)
				continue;

			// Resolve texture references from the faces the model will render
			for (IntType i = 0; i < elementModel->element_amount; i++)
			{
				const auto* element = ObjType(obj_block_load_element, elementModel->element.Value(i));
				for (IntType face = 0; face < block_faces; face++)
				{
					if (!element->face_render.BoolValue(face))
						continue;

					const VarType& texture = element->face_texture.ValueRef(face);
					if (!texture.IsString())
						continue;

					QString name = texture.Str().QStr();

					// Limit reference lookups so circular texture keys terminate
					for (int remaining = textureNames.size(); remaining > 0 && name.startsWith('#'); remaining--)
						name = textureNames.value(name.mid(1));

					if (name == "all")
						name = textureNames.value(name);

					if (!name.isEmpty() && !name.startsWith('#'))
						refTextures.insert(name);
				}
			}
		}

		if (refTextures.isEmpty())
			return;

		// Slot indices follow the sorted texture names within each sheet
		QStringList names = refTextures.values();
		names.sort();

		IntType nextSlot[e_block_sheet_amount] = {};
		nextSlot[e_block_sheet_STATIC16] = FindList(mcAssets->block_texture_list.Value(e_block_sheet_STATIC16))->vec.size();
		nextSlot[e_block_sheet_ANIMATED] = FindList(mcAssets->block_texture_ani_list)->vec.size();

		IntType capacity[e_block_sheet_amount] = {};
		for (IntType page : { e_block_sheet_STATIC16, e_block_sheet_ANIMATED })
		{
			const VarType size = global::minecraft_block_sheet_size.Value(page);
			capacity[page] = size.Value(X_).ToInt() * size.Value(Y_).ToInt();
		}

		List* paths[e_block_sheet_amount] = {};
		Map* slotMap = nullptr;
		bool full = false;

		for (const QString& name : names)
		{
			const StringType key(name);

			// Reuse existing sheet slots for known texture names
			if (mcSlots->Contains(key))
				continue;

			const int colon = name.indexOf(':');
			const QString ns = (colon < 0) ? QStringLiteral("minecraft") : name.left(colon);
			const QString path = name.mid(colon + 1);
			if (ns.isEmpty() ||
				ns == "." ||
				ns == ".." ||
				ns.contains('/') ||
				ns.contains('\\') ||
				path.isEmpty() ||
				path.startsWith('#') ||
				path.startsWith('/') ||
				path.contains('\\') ||
				path.contains(':') ||
				QDir::cleanPath(path) != path ||
				path == ".." ||
				path.startsWith("../"))
				continue;

			const QString prefix = ns + "/textures/";
			QString file = prefix + path;

			// Older Minecraft packs store block textures under textures/blocks
			if (!QFileInfo(assets.filePath(file + ".png")).isFile())
			{
				if (ns != "minecraft" || !path.startsWith("block/"))
					continue;

				file = prefix + "blocks/" + path.mid(6);
				if (!QFileInfo(assets.filePath(file + ".png")).isFile())
					continue;
			}

			// Animation metadata determines which sheet receives the texture
			IntType page = e_block_sheet_STATIC16;
			QFile meta(assets.filePath(file + ".png.mcmeta"));
			if (meta.open(QIODevice::ReadOnly))
			{
				const QJsonObject metadata = QJsonDocument::fromJson(meta.readAll()).object();
				if (metadata.value("animation").isObject())
					page = e_block_sheet_ANIMATED;
			}

			if (nextSlot[page] >= capacity[page])
			{
				full = true;
				continue;
			}

			if (!slotMap)
				slotMap = new Map();
			
			if (!paths[page])
				paths[page] = new List();

			// Encode the sheet and slot together for the render model loader
			const IntType index = nextSlot[page]++ * e_block_sheet_amount + page;
			slotMap->Set(key, { index, 0 });
			paths[page]->vec.append({ StringType("assets/" + file), 0 });
		}

		if (full)
			WARNING("Resource pack exceeds the custom block texture sheet capacity");

		if (paths[e_block_sheet_STATIC16])
			res->block_texture_custom_list = paths[e_block_sheet_STATIC16]->id;
		
		if (paths[e_block_sheet_ANIMATED])
			res->block_texture_ani_custom_list = paths[e_block_sheet_ANIMATED]->id;
		
		if (slotMap)
			res->block_texture_slot_map = slotMap->id;
	}

	void res_load_pack_block_sheet_depths(IntType texture, IntType tileSize, IntType list)
	{
		const Sprite* sprite = FindSprite(texture);
		List* depths = FindList(list);
		if (!sprite || sprite->frames.isEmpty() || !depths)
			return;

		const auto* frame = sprite->frames[0];
		const auto* location = frame->pageLoc;
		const QImage& image = (location && location->page) ? location->page->image : frame->image;
		const QPoint origin = location ? location->rect.topLeft() : QPoint();
		const IntType tilesWide = sprite->size.width() / tileSize;

		for (IntType slot = 0; slot < depths->vec.size(); slot++)
		{
			VarType& value = (*depths)[slot];
			IntType depth = value.ToInt();
			if (depth == e_block_depth_DEPTH2)
				continue;

			const IntType x = origin.x() + slot % tilesWide * tileSize;
			const IntType y = origin.y() + slot / tilesWide * tileSize;
			for (IntType row = y; row < y + tileSize && depth != e_block_depth_DEPTH2; row++)
			{
				const uchar* alpha = image.constScanLine(row) + x * 4 + 3;
				for (IntType col = 0; col < tileSize; col++, alpha += 4)
				{
					if (*alpha == 255)
						continue;

					if (*alpha != 0)
					{
						depth = e_block_depth_DEPTH2;
						break;
					}

					depth = e_block_depth_DEPTH1;
				}
			}

			value = depth;
		}
	}

	IntType res_load_pack_model_texture(StringType filename, IntType sharedTextures)
	{
		Map* textures = FindMap(sharedTextures);
		QFile file(filename.QStr());
		QCryptographicHash hash(QCryptographicHash::Sha256);
		if (!textures || !file.open(QIODevice::ReadOnly) || !hash.addData(&file))
			return texture_create_square(filename);

		file.close();

		// Load byte-identical model textures once per pack
		const StringType key(QString::fromLatin1(hash.result().toHex()));
		const auto existing = textures->map.constFind(key);
		if (existing != textures->map.constEnd())
			return existing.value().value.ToInt();

		const IntType sprite = texture_create_square(filename);
		if (sprite_exists(sprite))
			textures->Set(key, { sprite, 0 });

		return sprite;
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
