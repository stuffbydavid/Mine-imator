#include "Generated/Scripts.hpp"

#include <QCryptographicHash>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QtEndian>

namespace CppProject
{
	IntType json_load(VarArgs args)
	{
		QFile file(args[0].ToStr());
		if (!file.open(QFile::ReadOnly))
			return -1;

		IntType typeMap = 0;
		if (args.Size() > 1)
			typeMap = args[1];

		return json_load_from_string(file.readAll(), typeMap);
	}

	IntType json_load_from_string(StringType json, IntType typeMapId)
	{
		if (json.IsEmpty() || (!json.StartsWith("{") && !json.StartsWith("[")))
			return -1;

		IntHashMap* typeMap = FindSubAssetOpt(IntHashMap, Map, typeMapId);
		QJsonParseError jsonError;
		QJsonDocument loadDoc = QJsonDocument::fromJson(json.ToUtf8(), &jsonError);

		if (jsonError.error)
		{
			global::json_error = jsonError.errorString() + " on line " + NumStr(json.Left(jsonError.offset).Count("\n"));
			DEBUG("JSON error: " + global::json_error);
			return -1;
		}

		function<VarType(const QJsonValue&, e_json_type& outType)> loadValue;
		function<IntType(const QJsonArray&)> loadArray;
		function<IntType(const QJsonObject&)> loadObject;

		loadValue = [](const QJsonValue& val, e_json_type& outType)
		{
			if (val.isBool())
			{
				outType = e_json_type_BOOL;
				return VarType(val.toBool());
			}
			else if (val.isDouble())
			{
				outType = e_json_type_NUMBER;
				return VarType((RealType)val.toDouble());
			}
			else if (val.isString())
			{
				outType = e_json_type_STRING;
				return VarType(val.toString());
			}
			else if (val.isNull())
			{
				outType = e_json_type_NULL_;
				return VarType(null_);
			}

			WARNING("Unknown QJsonValue");

			return VarType();
		};

		loadArray = [&loadValue, &loadArray, &loadObject](const QJsonArray& arr)
		{
			List* list = new List;
			list->vec.reserve(arr.size());
			for (const QJsonValue& val : arr)
			{
				e_json_type jsonType;
				if (val.isArray())
					list->vec.append({ loadArray(val.toArray()), ds_type_list });
				else if (val.isObject())
					list->vec.append({ loadObject(val.toObject()), ds_type_map });
				else
					list->vec.append({ loadValue(val, jsonType), 0 });
			}

			return list->id;
		};

		loadObject = [typeMap, &loadValue, &loadArray, &loadObject](const QJsonObject& obj)
		{
			StringHashMap* map = new StringHashMap;
			StringHashMap* mapTypes = nullptr;
			map->hash.reserve(obj.size());

			// Store types
			if (typeMap)
			{
				mapTypes = new StringHashMap;
				mapTypes->hash.reserve(obj.size());
				typeMap->hash[map->id] = { mapTypes->id, ds_type_map };
			}

			for (auto it = obj.constBegin(); it != obj.constEnd(); ++it)
			{
				StringType key = it.key();
				const QJsonValue val = it.value();
				e_json_type jsonType;

				if (val.isArray())
				{
					jsonType = e_json_type_ARRAY;
					map->hash[key] = { loadArray(val.toArray()), ds_type_list };
				}
				else if (val.isObject())
				{
					jsonType = e_json_type_OBJECT;
					map->hash[key] = { loadObject(val.toObject()), ds_type_map };
				}
				else
				{
					VarType var = loadValue(val, jsonType);
					map->hash[key] = { var, 0 };
				}

				if (mapTypes)
					mapTypes->hash[key].value = jsonType;
			}

			return map->id;
		};

		return loadObject(loadDoc.object());
	}

	StringType json_string_encode(StringType arg)
	{
		QString str = arg.QStr();
		IntType newLen = 0;
		for (QChar c : str)
		{
			if (c == '\n' || c == '\t' || c == '"' || c == '\\')
				newLen += 2;
			else if (c.unicode() > 127)
				newLen += 5;
			else
				newLen++;
		}

		if (str.length() == newLen)
			return arg;

		QString nstr;
		nstr.reserve(newLen);
		for (QChar c : str)
		{
			if (c == '\n')
				nstr += "\\n";
			else if (c == '\t')
				nstr += "\\t";
			else if (c == '"')
				nstr += "\\\"";
			else if (c == '\\')
				nstr += "\\\\";
			else if (c.unicode() > 127)
				nstr += "\\u" + QString("%1").arg(c.unicode(), 4, 16, QLatin1Char('0')).toLower();
			else
				nstr += c;
		}

		return nstr;
	}

	// Hash JSON without its BOM or whitespace outside strings
	IntType JsonStringHash(const QByteArray& bytes)
	{
		const int start = bytes.startsWith("\xEF\xBB\xBF") ? 3 : 0;
		QByteArray stripped(bytes.size() - start, Qt::Uninitialized);
		char* const output = stripped.data();
		int length = 0;
		bool inString = false;
		bool escaped = false;

		for (int i = start; i < bytes.size(); i++)
		{
			char c = bytes[i];
			if (inString)
			{
				if (escaped)
					escaped = false;
				else if (c == '\\')
					escaped = true;
				else if (c == '"')
					inString = false;
			}
			else
			{
				if (c == ' ' || c == '\t' || c == '\r' || c == '\n')
					continue;
				if (c == '"')
					inString = true;
			}

			output[length++] = c;
		}

		QCryptographicHash hash(QCryptographicHash::Sha256);
		hash.addData(output, length);

		return IntType(qFromBigEndian<quint64>(hash.result().constData()));
	}

	StringType minecraft_game_asset_id_get(StringType filename)
	{
		QFile file(filename);
		if (!file.open(QFile::ReadOnly))
			return "";

		// Only extract the asset index, without creating GML maps for the manifest
		QByteArray json = file.readAll();
		QJsonParseError error;
		QJsonDocument document = QJsonDocument::fromJson(json, &error);
		if (error.error)
		{
			global::json_error = error.errorString() + " on line " + NumStr(json.left(error.offset).count('\n'));
			DEBUG("JSON error: " + global::json_error);
			return "";
		}

		return document.object().value("assetIndex").toObject().value("id").toString();
	}
}
