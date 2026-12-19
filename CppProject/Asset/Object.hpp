#pragma once
#include "Asset.hpp"
#include "Type/VecType.hpp"
#include "Type/ArrType.hpp"
#include "Type/MatrixType.hpp"
#include "Type/VarType.hpp"
#include "DataStructure.hpp"

// Get an Object from an instance id.
#define Obj(id) FindAssetReq(Object, id)
#define ObjOpt(id) FindAssetOpt(Object, id)
#define ObjType(type, id) FindSubAssetReq(type, Object, id)
#define ObjTypeOpt(type, id) FindSubAssetOpt(type, Object, id)

// Access memory locations in the Object of the current scope.
#define sReal(memberId) self->GetRealRef(M_##memberId)
#define sInt(memberId) self->GetIntRef(M_##memberId)
#define sBool(memberId) self->GetBoolRef(M_##memberId)
#define sStr(memberId) self->GetStrRef(M_##memberId)
#define sVec(memberId) self->GetVecRef(M_##memberId)
#define sMat(memberId) self->GetMatRef(M_##memberId)
#define sArr(memberId) self->GetArrRef(M_##memberId)
#define sVar(memberId) self->GetVarRef(M_##memberId)

// Access memory locations in an Object from an ID.
#define idReal(id, memberId) Obj(id)->GetRealRef(M_##memberId)
#define idInt(id, memberId) Obj(id)->GetIntRef(M_##memberId)
#define idBool(id, memberId) Obj(id)->GetBoolRef(M_##memberId)
#define idStr(id, memberId) Obj(id)->GetStrRef(M_##memberId)
#define idVec(id, memberId) Obj(id)->GetVecRef(M_##memberId)
#define idMat(id, memberId) Obj(id)->GetMatRef(M_##memberId)
#define idArr(id, memberId) Obj(id)->GetArrRef(M_##memberId)
#define idVar(id, memberId) Obj(id)->GetVarRef(M_##memberId)
#define idFunc(id, funcId) Obj(id)->GetInstanceFunc(M_##funcId)

namespace CppProject
{
	// GameMaker object
	struct Object : Asset
	{
		// Returns a list IDs of all objects with a given sub-asset id.
		static const QVector<IntType>& GetAll(IntType subAssetId) { return objectIdsMap[subAssetId]; }

		// Returns whether the object type can be iterated upon using with() statements and used
		// in instance_exists() and instance_number() functions, as defined in objects_indexed().
		static BoolType IsIndexed(IntType subAssetId);

		// Store memory locations of members within the object when the first instance is created.
		virtual void InitMembers() = 0;

		// Gets a member reference in the object, if it doesn't exist in the struct it is dynamically created as
		// VarType with a given type. An exception is thrown if it exists in another type than expected (in struct or map).
		inline RealType& GetRealRef(IntType memberId) { return GetRef<RealType, REAL_t>(memberId); }
		inline IntType& GetIntRef(IntType memberId) { return GetRef<IntType, INTEGER_t>(memberId); }
		inline BoolType& GetBoolRef(IntType memberId) { return GetRef<BoolType, BOOLEAN_t>(memberId); }
		inline StringType& GetStrRef(IntType memberId) { return GetRef<StringType, STRING_t>(memberId); }
		inline VecType& GetVecRef(IntType memberId) { return GetRef<VecType, VECTOR_t>(memberId); }
		inline MatrixType& GetMatRef(IntType memberId) { return GetRef<MatrixType, MATRIX_t>(memberId); }
		inline ArrType& GetArrRef(IntType memberId) { return GetRef<ArrType, ARRAY_t>(memberId); }
		inline VarType& GetVarRef(IntType memberId) { return GetRef<VarType, VARIANT_t>(memberId); }
		function<VarType(VarArgs)>& GetInstanceFunc(IntType funcId);

		// Type and memory offset of a member relative to the "this" pointer.
		struct Member
		{
			Type type = UNDEFINED_t;
			int32_t memoryOffset = 0;

			Member() = default;
			Member(Type type, long long memoryOffset) : type(type), memoryOffset(int32_t(memoryOffset)) {}
		};

		// Grow during registration and use direct indexing during script execution.
		struct MemberTable
		{
			Member& operator[](IntType memberId)
			{
				if (memberId >= members.size())
					members.resize(memberId + 1);
				
				return members[memberId];
			}

			Member value(IntType memberId) const
			{
				if (memberId < 0 || memberId >= members.size())
					return Member();
				
				return members.at(memberId);
			}

			QVector<Member> members;
		};

		static QHash<IntType, QVector<IntType>> objectIdsMap; // Maps a sub-asset id to a list of object ids
		static QHash<IntType, MemberTable> memberMap; // Maps a sub-asset id to indexed member types and memory offsets
		QHash<IntType, function<VarType(VarArgs)>> instanceFuncMap; // Maps an instance function id to a lambda taking VarArgs arguments, returning VarType

		virtual ~Object();

	protected:
		Object(QString name, IntType subAssetId);

		// Struct members are resolved inline, other members and type errors are handled by GetRefSlow.
		template <typename T, Type enumType> inline T& GetRef(IntType memberId)
		{
			if (!memMap)
				memMap = &memberMap[subAssetId];

			if (static_cast<size_t>(memberId) < static_cast<size_t>(memMap->members.size()))
			{
				const Member& mem = memMap->members.constData()[memberId];
				if (mem.type == enumType)
					return *reinterpret_cast<T*>(reinterpret_cast<char*>(this) + mem.memoryOffset);
			}

			return *static_cast<T*>(GetRefSlow(memberId, enumType));
		}

		void* GetRefSlow(IntType memberId, Type enumType);

		const MemberTable* memMap = nullptr;
		QHash<IntType, function<VarType(VarArgs)>>* funcMap = nullptr;
		QHash<IntType, VarType> dynamicMemberMap; // Maps member ids to VarTypes that are created in runtime
	};
}
