#include "CppGen.hpp"

namespace CppGen
{
Accessor::Accessor(
	StringId name,
	List<Accessor::ArrayAccessor*> arrayAccessors,
	NullableList<Expression*> callParameters,
	Accessor* member,
	Token::Type addSubOp,
	int line) : Expression(line)
{
	this->name = name;
	this->arrayAccessors = arrayAccessors;
	this->callParameters = callParameters;
	this->nextInChain = member;
	if (this->nextInChain != nullptr)
	{
		this->addSubOp = this->nextInChain->addSubOp;
		this->nextInChain->previousInChain = this;
	}
	else
	{
		this->addSubOp = addSubOp;
		if (this->addSubOp != Token::Type::Unknown)
			markAsAssign(this);
	}
	type = Type::Accessor;
}

DataType::CppType Accessor::numericArrayReadType()
{
	if (this->assignExpr == nullptr && this->arrayAccessors.size() == 1 &&
		this->arrayAccessors[0]->type == DataType::Type::Array && Program::varTypeOverride.containsKey(this->name))
	{
		DataType::Assignment* array = Program::varTypeOverride[this->name]->getFirstAssignment(DataType::Type::Array);
		if (array != nullptr && array->containerStorage != nullptr)
		{
			DataType::CppType cppType = array->containerStorage->cppType;
			if (cppType == DataType::CppType::RealType ||
				cppType == DataType::CppType::IntType ||
				cppType == DataType::CppType::BoolType)
				return cppType;
		}
	}
	return DataType::CppType::VarType;
}

void Accessor::markAsAssign(Expression* expr)
{
	this->assignExpr = expr;
	if (this->nextInChain) this->nextInChain->markAsAssign(expr);
}

void Accessor::resolve(ResolveScope* scope)
{
	if (Program::enums.containsKey(this->name)) // Enums are always integer
	{
		if (this->nextInChain == nullptr)
			Program::addSyntaxError("Enum " + String(this->name) + " used without a member in " + this->func->name + ":" + this->line);
		this->resolvedType->reset(DataType::Type::Integer);
		return;
	}

	this->resolvedType->reset();
	Function* userFunction = getUserFunction(scope);
	DataType::Type accessorType = this->arrayAccessors.size() > 0
		? this->arrayAccessors[0]->type
		: DataType::Type::Array;
	Variable* var = nullptr;

	// Function* call
	if (this->callParameters != nullptr)
	{
		List<DataType> inputTypeStorage;
		inputTypeStorage.reserve(this->callParameters.size());
		for (Expression* expr : this->callParameters) // Resolve expressions into types
		{
			expr->resolve(scope->outsideChain()); // use outside scope for instance methods
			inputTypeStorage.add(DataType(*expr->resolvedType));
		}

		NullableList<DataType*> inputTypes;
		inputTypes.reserve(inputTypeStorage.size());
		for (DataType& inputType : inputTypeStorage)
			inputTypes.add(&inputType);

		if (userFunction != nullptr) // User function
		{
			// Make this function dependent if outside with()
			if (scope->location->level == 0 &&
				!userFunction->sameScopeFunctions.contains(this->func) &&
				userFunction != this->func)
				userFunction->sameScopeFunctions.add(this->func);

			userFunction->resolve(ResolveScope(*scope, this->func->name, this->line), inputTypes, this->func, this->line);

			if (scope->location->level == 0 && userFunction->hasInstanceVars)
				this->func->assignFunctionScope(userFunction, this->func, this->line);

			if (this->name == STR(new_obj)) // new_obj(objName) returns reference<objName>
			{
				if (this->callParameters.size() != 1 || this->callParameters[0]->type != Type::Accessor)
				{
					Console::writeLine("FATAL ERROR: Invalid input to new_obj() in {0}:{1}", this->func->name, this->line);
					std::exit(1);
				}

				StringId objName = static_cast<Accessor*>(this->callParameters[0])->name;
				if (!Program::objects.containsKey(objName))
				{
					Console::writeLine("FATAL ERROR: Unknown object in new_obj() in {0}:{1}: {2}", this->func->name, this->line, objName);
					std::exit(1);
				}
				this->resolvedType->reset(DataType::Type::Reference, objName);
			}

			else if (this->name == STR(array_add)) // array_add(array<typeof arg>, arg/array>
			{
				if (this->callParameters.size() < 2 || this->callParameters.size() > 3)
				{
					Console::writeLine("FATAL ERROR: Invalid input to array_add() in {0}:{1}", this->func->name, this->line);
					std::exit(1);
				}

				DataType arrTypeStorage;
				DataType* arrType = &arrTypeStorage;
				int i = 0;
				for (DataType* inputType : inputTypes)
					if (i++ > 0)
						arrType->assign(*inputType, this->func, this->line);
				if (arrType->cppType == DataType::CppType::ArrType) // User gave array of values to add, fetch container type
					arrType = arrType->getFirstAssignment(DataType::Type::Array)->containerStorage.get();
				this->callParameters[0]->applyType(scope, DataType(DataType::Type::Array, arrType)); // Apply to 1st parameter
				if (this->callParameters[0]->type == Type::Accessor)
					static_cast<Accessor*>(this->callParameters[0])->markAsAssign(this);
				this->resolvedType->reset(*userFunction->getReturnType());
			}
			else if (this->name == STR(save_id_find)) // Preserve dynamic object types when merging references
				this->resolvedType->reset(DataType::Type::Reference, STR(any));

			else if (this->name == STR(ds_int_map_create)) // ds_int_map_create returns IntMap
				this->resolvedType->reset(DataType::Type::IntMap, DataType());

			else if (this->name == STR(ds_string_map_create) || this->name == STR(json_load)) // ds_string_map_create/json_load returns StringMap
				this->resolvedType->reset(DataType::Type::StringMap, DataType());

			else if (this->name == STR(test)) // test(bool, arg1, arg2) returns typeof arg1
				this->resolvedType->reset(*inputTypes[1]);

			else
				this->resolvedType->reset(*userFunction->getReturnType());
		}
		else if (GML::functions.containsKey(this->name)) // Built-in function, look up GML* spec
		{
			GML::FunctionSignature* funcSign = GML::functions[this->name];
			this->resolvedType->reset(*funcSign->returnType);

			if (!funcSign->varArgs && inputTypes.size() != funcSign->argTypes.size()) // Check argument match
			{
				Console::writeLine("FATAL ERROR: Argument count mismatch in {0}:{1}: {2}", this->func->name, this->line, this->name);
				std::exit(1);
			}

			if (funcSign->needScope && scope->location->level == 0 && this->func->getScope() == STR(global)) // GML* function needs scope, mark global function as any
				this->func->assignScope(STR(any), this->func, this->line);

			if (this->name == STR(array_create)) // array_create(real, [arg]) returns array<typeof arg>
				if (inputTypes.size() > 1)
					this->resolvedType->reset(DataType::Type::Array, inputTypes[1]);
				else
					this->resolvedType->reset(DataType::Type::Array, DataType());

			else if (this->name == STR(array_length)) // array_length returns int, don't apply arguments (since sub-arrays are the same type as array for ArrType)
			{
				this->resolvedType->reset(DataType::Type::Integer);
				if (this->callParameters[0]->type == Type::Accessor)
					static_cast<Accessor*>(this->callParameters[0])->markAsAssign(this);
			}
			else if (this->name == STR(array_push)) // array_push(array<typeof arg>, arg)
			{
				this->callParameters[0]->applyType(scope, DataType(DataType::Type::Array, inputTypes[1]));
				if (this->callParameters[0]->type == Type::Accessor)
					static_cast<Accessor*>(this->callParameters[0])->markAsAssign(this);
			}

			else if (this->name == STR(choose) || this->name == STR(max) || this->name == STR(min)) // choose/min/max(arg0, arg1...) returns typeof args
			{
				if (this->name != STR(choose))
					this->resolvedTypeCpp = DataType::CppType::RealType;
				for (DataType* inputType : inputTypes)
					this->resolvedType->assign(*inputType, this->func, this->line);
			}
			else if (this->name == STR(ds_list_add)) // ds_list_add(list<typeof args>, arg0, arg1...)
			{
				DataType listType;
				int i = 0;
				for (DataType* inputType : inputTypes)
					if (i++ > 0)
						listType.assign(*inputType, this->func, this->line);
				this->callParameters[0]->applyType(scope, DataType(DataType::Type::List, &listType));
			}
			else if (this->name == STR(ds_map_find_first) || this->name == STR(ds_map_find_next) || this->name == STR(ds_map_find_value)) // ds_map_find_x(map<type>, [ key ]) returns type
			{
				DataType::Assignment* mapAss = inputTypes[0]->getFirstAssignment(DataType::Type::AnyMap);
				if (mapAss != nullptr)
					this->resolvedType->assign(*mapAss->containerStorage, this->func, this->line);
			}
			else if (this->name == STR(ds_map_add)) // ds_map_add(map<typeof arg>, key, arg)
			{
				DataType mapType;
				int i = 0;
				for (DataType* inputType : inputTypes)
					if (i++ > 1)
						mapType.assign(*inputType, this->func, this->line);
				this->callParameters[0]->applyType(scope, DataType(DataType::Type::AnyMap, &mapType));
			}
			else if (this->name == STR(ds_stack_push)) // ds_stack_push(stack<typeof args>, arg0, arg1...)
			{
				DataType stackType;
				int i = 0;
				for (DataType* inputType : inputTypes)
					if (i++ > 0)
						stackType.assign(*inputType, this->func, this->line);
				this->callParameters[0]->applyType(scope, DataType(DataType::Type::Stack, &stackType));
			}
			else if (this->name == STR(ds_list_copy) || this->name == STR(ds_map_copy)) // ds_x_copy(ds1, typeof ds1)
				this->callParameters[0]->applyType(scope, *inputTypes[1]);

			else if (this->name == STR(shader_set_uniform_f) || this->name == STR(shader_set_uniform_i)) // shader_set_uniform_f(real, real0, real1...)
			{
				for (Expression* expr : this->callParameters)
					expr->applyType(scope, DataType::scalar(DataType::Type::Real));
			}
			// We know the types of all GML* function arguments, apply them to the call parameter expressions
			else if (!funcSign->varArgs)
			{
				int i = 0;
				for (Expression* expr : this->callParameters)
					expr->applyType(scope, *funcSign->argTypes[i++]);
			}
		}
		else if (this->previousInChain == nullptr) // Missing function
		{
			Console::writeLine("FATAL ERROR: Missing function {2} in {0}:{1}", this->func->name, this->line, this->name);
			std::exit(1);
			return;
		}
	}

	else if (Program::objects.containsKey(this->name))
	{
		if (this->name == STR(app)) // Pointer to app instance (_app in C++)
			this->resolvedType->reset(DataType::Type::Reference, STR(app));

		else // Object* reference as integer id
			this->resolvedType->reset(DataType::Type::Integer);
	}

	else if (userFunction != nullptr) // Function* reference
	{
		if (Accessor::resolveFunctionReferences) // Resolve after first pass in any scope
		{
			userFunction->assignScope(STR(any), this->func, this->line);
			userFunction->resolve(ResolveScope(ResolveScope(STR(any)), this->func->name, this->line), nullptr, this->func, this->line);
		}
		this->resolvedType->reset(DataType::Type::Integer);
	}

	else if (Program::shaders.containsKey(this->name) ||
			 Program::sprites.containsKey(this->name)) // Resource reference, treat as integer
		this->resolvedType->reset(DataType::Type::Integer);

	else if (this->name == STR(id) || this->name == STR(self)) // Scope reference
	{
		if (scope->location->level == 0 && this->previousInChain == nullptr) // Update function scope if outside with()
			this->func->assignScope(scope->current, this->func, this->line, true);
		if (Program::objects.containsKey(scope->currentInChain))
			this->resolvedType->reset(DataType::Type::Reference, scope->currentInChain);
	}
	else if (this->name == STR(other)) // Previous scope reference
	{
		this->resolvedType->reset(DataType::Type::Reference, scope->previous);
		if (scope->location->level == 1)
		{
			this->func->hasInstanceVars = true;
			this->func->assignScope(scope->previous, this->func, this->line);
		}
	}
	else if (this->name == STR(object_index)) // Type name
		this->resolvedType->reset(DataType::Type::Integer);

	else // Variable* reference
	{
		if (GML::variables.containsKey(this->name)) // Built-in variable
			this->resolvedType->reset(*GML::variables[this->name]);

		else if (GML::constants.containsKey(this->name)) // Built-in constant
		{
			bool isInt = (std::floor(GML::constants[this->name]) == GML::constants[this->name]); // Integer or Real?
			this->resolvedType->reset(isInt ? DataType::Type::Integer : DataType::Type::Real);
		}
		else // Project variable
		{
			Function* findVarFunc = (this->previousInChain != nullptr ? nullptr : this->func); // Local variables only visible for first accessor in chain
			Function* funcUpdateScope = (this->previousInChain != nullptr ? nullptr : scope->funcUpdateScope);
			var = Program::findVariable(scope->currentInChain, this->name, findVarFunc, *scope->location, this->line, funcUpdateScope);

			if (var == nullptr) // Declare new
				var = Program::declareVariable(scope->currentInChain, this->name, *this->resolvedType, this->func, *scope->location, this->line, funcUpdateScope);

			// Try to find container type
			if (this->arrayAccessors.size() > 0)
			{
				DataType inferredContainerType;

				if (accessorType == DataType::Type::AnyMap) // Get map type
				{
					this->arrayAccessors[0]->expr->resolve(scope->outsideChain());
					DataType* exprType = this->arrayAccessors[0]->expr->resolvedType;
					if (exprType->cppType == DataType::CppType::StringType) // Accessor* is String
						this->resolvedType->reset(DataType::Type::StringMap, DataType());
					else if (exprType->cppType == DataType::CppType::IntType) // Accessor* is int
						this->resolvedType->reset(DataType::Type::IntMap, DataType());
					else if (Accessor::resolveUnknownMapTypes) // Variant map
						this->resolvedType->reset(DataType::Type::Map, DataType());
				}
				else if (this->arrayAccessors[0]->expr->type == Type::Accessor) // Get vector/matrix
				{
					Accessor* expr1 = static_cast<Accessor*>(this->arrayAccessors[0]->expr);
					if (expr1->name == STR(X) || expr1->name == STR(Y) || expr1->name == STR(Z) || expr1->name == STR(W)) // Vector
					{
						accessorType = DataType::Type::Vector;
						this->resolvedType->reset(DataType::Type::Vector, DataType(DataType::Type::Real));
					}
					else if (expr1->name == STR(MAT_X) || expr1->name == STR(MAT_Y) || expr1->name == STR(MAT_Z)) // Matrix
					{
						accessorType = DataType::Type::Matrix;
						this->resolvedType->reset(DataType::Type::Matrix, DataType(DataType::Type::Real));
					}
					else if (String(expr1->name).startsWith("PATH_"))
					{
						accessorType = DataType::Type::Array;
						this->resolvedType->reset(DataType::Type::Variant);
					}
				}

				// Preserve every level in mixed accessors, such as array[i][|j]
				for (int i = static_cast<int>(this->arrayAccessors.size()) - 1; i >= 0; i--)
				{
					DataType::Type containerRawType = i == 0 ? accessorType : this->arrayAccessors[i]->type;
					inferredContainerType = DataType(containerRawType, &inferredContainerType);
				}
				this->resolvedType->reset(inferredContainerType);
			}

			if (this->arrayAccessors.size() > 0) // Convert to array/ds if not container
				var->assignType(*this->resolvedType, this->func, this->line);

			else if (this->nextInChain != nullptr) // Assign reference
				var->assignType(DataType(DataType::Type::Reference, var->type->getUniqueReferenceId()), this->func, this->line);

			else if (this->addSubOp != Token::Type::Unknown) // Convert to Integer for ++/-- (last in chain only)
			{
				if (this->arrayAccessors.size() > 0)
				{
					DataType integerType(DataType::Type::Integer);
					var->assignType(DataType(this->arrayAccessors[0]->type, &integerType), this->func, this->line);
				}
				else
					var->assignType(DataType(DataType::Type::Integer), this->func, this->line);
			}

			this->resolvedType->reset(*var->type);
		}

		// Has accessors
		if (this->arrayAccessors.size() > 0)
		{
			bool returnsRealReference = this->arrayAccessors.size() == 1 &&
				(this->resolvedType->cppType == DataType::CppType::VecType ||
				 this->resolvedType->cppType == DataType::CppType::MatrixType);

			for (int i = 0; i < static_cast<int>(this->arrayAccessors.size()); i++) // Resolve accessors
			{
				ArrayAccessor* acc = this->arrayAccessors[i];
				DataType::Type currentAccessorType = i == 0 ? accessorType : acc->type;
				acc->expr->resolve(scope->outsideChain());
				if (!DataType::isRawTypeMap(currentAccessorType)) // Array/list accessors should be integers
					acc->expr->applyType(scope->outsideChain(), DataType::scalar(DataType::Type::Integer));

				if (this->resolvedType->isContainer()) // Get type from the current container
				{
					List<DataType::Assignment> assignments = this->resolvedType->assignments;
					this->resolvedType->reset();

					for (DataType::Assignment& ass : assignments)
					{
						if (currentAccessorType == ass.rawType ||
							(DataType::isRawTypeMap(currentAccessorType) && DataType::isRawTypeMap(ass.rawType)) ||
							(currentAccessorType == DataType::Type::Array && DataType::isRawTypeArray(ass.rawType)))
							this->resolvedType->assign(*ass.containerStorage, this->func, this->line);
					}

					if (this->resolvedType->isUnknown())
						this->resolvedType->reset(DataType::Type::Variant);
				}
				else if (this->resolvedType->assignments.size() == 1 &&
						 this->resolvedType->assignments[0].rawType == DataType::Type::Variant)
				{
					this->resolvedType->reset(DataType::Type::Variant);
				}
				else
				{
					Program::addSyntaxError("Used [] on non-container type " + String(this->name) + " in " + String(this->func->name) + ":" + this->line);
					this->resolvedType->reset(DataType::Type::Variant);
				}
			}

			if (var != nullptr && this->arrayAccessors[0]->isReference && this->assignExpr != nullptr)
				var->markReference();

			// Propagate explicitly typed array elements to local variables as well as emitted reads
			if (!returnsRealReference)
			{
				this->resolvedTypeCpp = numericArrayReadType();
				if (this->resolvedTypeCpp != DataType::CppType::VarType)
					this->resolvedType->reset(*Program::varTypeOverride[this->name]->getFirstAssignment(DataType::Type::Array)->containerStorage);
			}
		}
	}

	if (this->nextInChain != nullptr) // Resolve next in chain recursively
	{
		StringId nextInChainScope = getNextInChainScope(scope);
		if (nextInChainScope == STR(any))
		{
			CodeObject::unknownScopes++;
			this->resolvedType->reset();
			if (!Accessor::resolveUnknownScope)
				return;
		}

		if (this->nextInChain) this->nextInChain->resolve(scope->nextInChain(nextInChainScope));
		this->resolvedType = this->nextInChain->resolvedType;
		this->resolvedTypeCpp = this->nextInChain->resolvedTypeCpp;
	}

	if (this->assignExpr != nullptr)
		this->assignExpr->assignedTo = var;
}

bool Accessor::applyType(ResolveScope* scope, const DataType& inputType)
{
	if (Program::enums.containsKey(this->name)) // Skip enums
		return false;

	bool changed = false;
	if (this->nextInChain != nullptr)  // Apply to next in chain only
	{
		StringId nextInChainScope = getNextInChainScope(scope);
		if (nextInChainScope == STR(any))
		{
			CodeObject::unknownScopes++;
			if (!Accessor::resolveUnknownScope)
				return false;
		}

		return this->nextInChain->applyType(scope->nextInChain(nextInChainScope), inputType);
	}

	const DataType* appliedType = &inputType;
	std::optional<DataType> containerType;
	if (this->arrayAccessors.size() > 0) // Convert to container type
	{
		DataType nestedType(inputType);
		for (int i = static_cast<int>(this->arrayAccessors.size()) - 1; i >= 0; i--)
			nestedType = DataType(this->arrayAccessors[i]->type, &nestedType);
		containerType.emplace(std::move(nestedType));
		appliedType = &*containerType;
	}

	// Function* call
	if (this->callParameters != nullptr)
	{
		Function* userFunction = getUserFunction(scope);
		if (userFunction != nullptr) // Update return type
			userFunction->assignReturnType(*appliedType, this->func, this->line);
	}
	else if (!GML::constants.containsKey(this->name) && !GML::variables.containsKey(this->name) &&
			 !Program::objects.containsKey(this->name) && !Program::macros.containsKey(this->name)) // User variable
	{
		Function* findVarFunc = (this->previousInChain != nullptr ? nullptr : this->func); // Local variables only visible for first accessor in chain
		Function* funcUpdateScope = (this->previousInChain != nullptr ? nullptr : scope->funcUpdateScope);
		Variable* var = Program::findVariable(scope->currentInChain, this->name, findVarFunc, *scope->location, this->line, funcUpdateScope);

		if (var != nullptr) // Apply type to variable
			changed = var->assignType(*appliedType, this->func, this->line);
		else // Declare new
			var = Program::declareVariable(scope->currentInChain, this->name, *appliedType, this->func, *scope->location, this->line, funcUpdateScope);

		if (this->assignExpr != nullptr)
			this->assignExpr->assignedTo = var;
	}

	return changed;
}

// Returns whether a C++ argument is a non-variant value or const reference, initialized by copying from a borrowed array element
static bool cppArgIsTypedValue(std::string type)
{
	size_t defaultPos = type.find('=');
	if (defaultPos != std::string::npos)
		type = type.substr(0, defaultPos);

	if (type.find("VarType") != std::string::npos || type.find("VarArgs") != std::string::npos || type.find("ArrType") != std::string::npos)
		return false;

	if (type.find('&') != std::string::npos && type.find("const") == std::string::npos)
		return false;

	for (const char* typed : { "RealType", "IntType", "BoolType", "StringType", "VecType", "MatrixType" })
		if (type.find(typed) != std::string::npos)
			return true;

	return false;
}

// Returns whether argument arg of a call receives a typed copy, so an array element argument can be read with ValueRef()
static bool argumentIsTypedValue(Function* targetFunc, GML::FunctionSignature* funcSign, const List<Variable*>& args, int arg)
{
	if (funcSign != nullptr)
	{
		if (funcSign->varArgs || arg >= static_cast<int>(funcSign->argTypes.size()))
			return false;

		switch (funcSign->argTypes[arg]->cppType)
		{
			case DataType::CppType::RealType:
			case DataType::CppType::IntType:
			case DataType::CppType::BoolType:
			case DataType::CppType::StringType:
			case DataType::CppType::VecType:
			case DataType::CppType::MatrixType:
				return true;
			default:
				return false;
		}
	}

	if (targetFunc == nullptr || targetFunc->varArgs)
		return false;

	// Separate C++ implementations declare their own signature, which may differ from the GML argument types
	if (targetFunc->isCppSeparate)
	{
		const std::string& header = targetFunc->cppSeparateHeader;
		size_t start = header.find('('), end = header.rfind(')');
		if (start == std::string::npos || end == std::string::npos || end <= start)
			return false;

		std::vector<std::string> headerArgs;
		std::string current;
		int depth = 0;
		for (size_t i = start + 1; i < end; i++)
		{
			char c = header[i];
			if (c == '(' || c == '<')
				depth++;
			else if (c == ')' || c == '>')
				depth--;

			if (c == ',' && depth == 0)
			{
				headerArgs.push_back(current);
				current.clear();
			}
			else
				current += c;
		}
		if (current.find_first_not_of(" 	") != std::string::npos)
			headerArgs.push_back(current);

		if (!headerArgs.empty() && headerArgs[0].find("Scope") != std::string::npos)
			headerArgs.erase(headerArgs.begin());

		if (arg >= static_cast<int>(headerArgs.size()))
			return false;

		return cppArgIsTypedValue(headerArgs[arg]);
	}

	if (arg >= static_cast<int>(args.size()) || args[arg]->isReference)
		return false;

	switch (args[arg]->type->cppType)
	{
		case DataType::CppType::RealType:
		case DataType::CppType::IntType:
		case DataType::CppType::BoolType:
		case DataType::CppType::StringType:
		case DataType::CppType::VecType:
		case DataType::CppType::MatrixType:
			return true;
		default:
			return false;
	}
}

String Accessor::toCpp(ResolveScope* scope)
{
	String cpp = "";
	if (Program::enums.containsKey(this->name)) // Enum (with prefix)
	{
		if (this->nextInChain == nullptr)
		{
			Program::addSyntaxError("Enum " + String(this->name) + " used without a member in " + this->func->name + ":" + this->line);
			return "0";
		}
		return nameToCpp(this->name) + "_" + nameToCpp(this->nextInChain->name);
	}

	// external_call(name, [args...])
	if (this->name == STR(external_call) && this->callParameters != nullptr && this->callParameters.size() > 0)
	{
		Accessor* callAcc = static_cast<Accessor*>(this->callParameters[0]);
		if (!Program::externalFunctions.containsKey(callAcc->name))
		{
			Program::syntaxErrors.add("external_call on unknown function " + String(callAcc->name) + " in " + this->func->name + ":" + this->line);
			return "";
		}

		String callCpp = String(callAcc->name) + "(";
		for (int i = 1; i < static_cast<int>(this->callParameters.size()); i++)
			callCpp += (i > 1 ? ", " : "") + this->callParameters[i]->toCpp(scope);
		callCpp += ")";
		return callCpp;
	}

	// ord("X") -> (int)'X'
	if (this->name == STR(ord) && this->callParameters.size() > 0 && this->callParameters[0]->type == Type::Value)
	{
		ExpressionValue* value = static_cast<ExpressionValue*>(this->callParameters[0]);
		if (value->valueType == Token::Type::String)
			return "(IntType)'" + String(value->value) + "'";
	}

	// current_time -> current_time()
	if (this->name == STR(current_time))
		return "current_time()";

	// new_obj(objName) -> (new objName)->id
	if (this->name == STR(new_obj))
		return "(new " + String(((Accessor*)this->callParameters[0])->name) + ")->id";

	// test(bool, val1, val2) -> ((bool) ? val1 : val2)
	if (this->name == STR(test))
		return "(" + toTernaryCpp(scope, this->callParameters[0], this->callParameters[1], this->callParameters[2]) + ")";

	if (Program::sprites.containsKey(this->name) ||
		Program::shaders.containsKey(this->name)) // Convert resource names to integer id
		return "ID_" + String(this->name);

	bool funcInstance = false;
	if (this->name != STR(app) && Program::objects.containsKey(this->name)) // Objects to integer id (except app and new expresisons)
	{
		if (Program::objects[this->name]->isStruct)
			funcInstance = true;
		else
			return "ID_" + String(this->name);
	}

	if (!this->lastToCppScopeSet && this->nextInChain != nullptr) // Generate C++ in chain from last to first on first call
	{
		this->lastToCppScope = *scope; // Save scope
		this->lastToCppScopeSet = true;
		StringId nextInChainScope = getNextInChainScope(scope);
		cpp = this->nextInChain->toCpp(scope->nextInChain(nextInChainScope));
		this->needLtZero = this->nextInChain->needLtZero;
		this->writtenType = this->nextInChain->writtenType;
		return cpp;
	}

	if (this->lastToCppScopeSet) // Restore scope
		scope = &this->lastToCppScope;
	
	ResolveScope argumentScope = scope->outsideChain();

	bool thisPtrValid = (scope->location->level == 0 && this->func->structObject != nullptr); // In struct method outside any with()

	if (this->name == STR(app)) // app instance id
		return this->appToId ? "global::_app->id" : "ID_app";

	if (this->name == STR(other)) // other instance id
		return "self.otherId";

	if (this->name == STR(id) || this->name == STR(self) || this->name == STR(object_index)) // id/object_index
	{
		if (this->previousInChain != nullptr)
		{
			if (this->name == STR(object_index)) // Get assetId from chain
				return "Obj(" + this->previousInChain->toCpp(scope) + ")->subAssetId";
			else
				return this->previousInChain->toCpp(scope); // Previous chain should give an int for the id
		}
		else
		{
			String mem = (this->name == STR(object_index) ? "subAssetId" : "id");
			if (thisPtrValid)
				return mem;
			else if (scope->current == STR(app))
				return "global::_app->" + mem;
			else
				return "self->" + mem;
		}
	}

	Object* scopeObj = Program::objects.containsKey(scope->currentInChain) ? Program::objects[scope->currentInChain] : nullptr;
	Function* targetFunc = nullptr;
	GML::FunctionSignature* funcSign = nullptr;
	bool varArgs = false;
	String parCpp = "";
	bool parenthesis = true;
	String accessorFunc = "";
	bool borrowArray = false;

	if (GML::constants.containsKey(this->name) || GML::keywords.contains(this->name) || this->name == STR(argument) || this->name == STR(argument_count)) // GML* Keyword
		cpp += nameToCpp(this->name);

	else if (GML::variables.containsKey(this->name)) // Global GML* variable
	{
		cpp += "gmlGlobal::" + nameToCpp(this->name);
		if (GML::variables[this->name]->getFirstAssignment()->rawType == DataType::Type::Map)
			cpp = "DsMap(" + cpp + ")";
	}

	else if (this->name.id() >= STR(argument0) && this->name.id() <= STR(argument15))
	{
		int argNum = this->name.id() - STR(argument0);
		if (argNum >= 0 && static_cast<int>(this->func->vars.size()) > argNum && this->func->vars[argNum]->line == 0)
			cpp += this->func->vars[argNum]->name;
		else
			Program::addSyntaxError("Invalid " + String(this->name) + " in " + this->func->name + ":" + this->line);
	}
	else if (GML::functions.containsKey(this->name)) // GML* function
	{
		if (this->name == STR(ds_map_create) && this->assignedTo != nullptr) // Convert map creation to specific map type
		{
			DataType::Type varMapType = this->assignedTo->type->getMapType();
			if (varMapType == DataType::Type::IntMap)
				cpp += "ds_int_map_create";
			else if (varMapType == DataType::Type::StringMap)
				cpp += "ds_string_map_create";
			else
				cpp += this->name;
		}
		else
			cpp += nameToCpp(this->name);

		funcSign = GML::functions[this->name];
		varArgs = funcSign->varArgs;
	}

	else if (Program::functions.containsKey(this->name)) // User script
	{
		if (this->callParameters == nullptr) // Script name, convert to integer id
			return "ID_" + String(this->name);

		targetFunc = Program::functions[this->name];
		varArgs = targetFunc->varArgs;

		cpp += nameToCpp(this->name);
	}

	else if (scopeObj != nullptr && scopeObj->instanceFunctions.containsKey(this->name)) // Instance function
	{
		targetFunc = scopeObj->instanceFunctions[this->name];
		if (this->previousInChain != nullptr && this->previousInChain->name != STR(self)) // Ptr from chain
			cpp += "ObjType(" + String(scopeObj->name) + ", " + this->previousInChain->toCpp(scope) + ")->";
		cpp += nameToCpp(this->name);
		funcInstance = true;
	}

	else if (this->callParameters != nullptr) // Instance function in unknown scope
	{
		bool foundFuncAnywhere = false;
		for (Object* obj : Program::objects.values)
		{
			for (Function* instFunc : obj->instanceFunctions.values)
			{
				if (instFunc->name == this->name)
				{
					foundFuncAnywhere = true;
					break;
				}
			}
		}
		if (!foundFuncAnywhere || this->previousInChain == nullptr)
			Console::writeLine("FATAL ERROR: Unknown function {2} in {0}:{1}", this->func->name, this->line, this->name);

		// Get id from chain and feed into idFunc macro
		cpp += "idFunc(" + this->previousInChain->toCpp(scope) + ", " + this->name + ")";
		varArgs = true;
		if (this->callParameters.size() == 0)
			parCpp = "(ArrType())";

	}
	else // Variable (global, local, instance or unknown)
	{
		Function* findVarFunc = (this->previousInChain != nullptr ? nullptr : this->func); // Local variables only visible for first accessor in chain
		Variable* var = Program::findVariable(scope->currentInChain, this->name, findVarFunc, *scope->location, this->line, nullptr, false);
		String macroName = "";

		if (var != nullptr)
		{
			this->writtenType = var->type;
			if (var->scope == STR(app)) // App
				cpp += "global::_app->" + nameToCpp(this->name);

			else if (scopeObj != nullptr && this->previousInChain != nullptr && this->previousInChain->name != STR(app) && this->previousInChain->name != STR(self)) // Ptr from chain
				cpp += "ObjType(" + String(scopeObj->name) + ", " + this->previousInChain->toCpp(scope) + ")->" + nameToCpp(this->name);

			else if (var->scope == STR(global)) // Global/Macro
			{
				if (!Program::macros.containsKey(this->name))
					cpp += "global::";
				cpp += nameToCpp(this->name);
			}

			else if (var->scope == this->func->name || (thisPtrValid && var->scope == this->func->structObject->name)) // Instance (with same scope)
			{
				cpp += nameToCpp(this->name);
				borrowArray = var->line == 0 && this->func->constRefArgs.contains(this->name) &&
					this->writtenType->cppType == DataType::CppType::ArrType && this->assignExpr == nullptr;
				if (var->isReference) // Get array/vector/matrix reference
				{
					if (this->assignExpr != nullptr) // arr[@i] = x
						cpp += ".Arr()"; // var->Arr()[i] = x
					else if (this->arrayAccessors.size() == 1) // arr[@i] = value
						accessorFunc = "Ref"; // arr.Ref(i) = value
				}
			}
			else // Scope variable
				cpp += "self->" + nameToCpp(this->name);
		}
		else // Unresolved scope, use member macro
		{
			bool foundVarAnywhere = Program::unknownScopeVars.containsKey(this->name);
			for (Object* obj : Program::objects.values)
			{
				if (obj->instanceVars.containsKey(this->name))
				{
					this->writtenType->assign(*obj->instanceVars[this->name]->type, nullptr, 0);
					foundVarAnywhere = true;
				}
			}
			if (!foundVarAnywhere)
				Console::writeLine("WARNING: Unknown variable {2} in {0}:{1}", this->func->name, this->line, this->name);
			macroName = this->writtenType->toCppMemberMacro();
		}

		// Check if > 0 is needed in conditions
		if (!Program::macros.containsKey(this->name))
			if (this->writtenType->cppType == DataType::CppType::IntType ||
				this->writtenType->cppType == DataType::CppType::RealType ||
				this->writtenType->cppType == DataType::CppType::VarType)
				this->needLtZero = true;

		if (macroName != "") // Create macro
		{
			if (this->previousInChain != nullptr) // Id from chain
				cpp += "id" + macroName + "(" + this->previousInChain->toCpp(scope) + ", " + nameToCpp(this->name) + ")";
			else // Id from Scope variable
				cpp += "s" + macroName + "(" + nameToCpp(this->name) + ")";
		}
		
		// References belong to the entry scope, never another instance or with scope
		if (scope->location->level == 0 && this->previousInChain == nullptr && this->func->arrRefs.contains(this->name))
			cpp = "_cppArrRef_" + nameToCpp(this->name);

		if (this->arrayAccessors.size() == 1)
		{
			// Prefer Real() for vector/matrix operations
			if (this->writtenType->cppType == DataType::CppType::VecType || this->writtenType->cppType == DataType::CppType::MatrixType)
				accessorFunc = "Real";

			else // Data structure lookup
			{
				DataType::Type dsType = DataType::Type::Unknown;
				if (var != nullptr) // Look for ds in assignments
					for (DataType::Assignment& ass : var->type->assignments)
						if (ass.rawType >= DataType::Type::List)
							dsType = ass.rawType;

				if (this->arrayAccessors[0]->type >= DataType::Type::Array) // Look for ds accessor
					dsType = this->arrayAccessors[0]->type;

				if (dsType != DataType::Type::Unknown)
				{
					// Wrap in DsX macro
					if (dsType == DataType::Type::List)
						cpp = "DsList(" + cpp + ")";
					else if (dsType == DataType::Type::AnyMap)
						cpp = "DsMap(" + cpp + ")";
				}

				// Prefer .Value(index/key) const for read-only
				if (this->assignExpr == nullptr)
					accessorFunc = "Value";
				
				// Explicit numeric array types opt into reads without variant copies
				if (accessorFunc == "Value" && dsType == DataType::Type::Array &&
					this->writtenType->cppType == DataType::CppType::ArrType && Program::varTypeOverride.containsKey(this->name))
				{
					switch (numericArrayReadType())
					{
						case DataType::CppType::RealType: accessorFunc = "RealValue"; this->needLtZero = true; break;
						case DataType::CppType::IntType: accessorFunc = "IntValue"; this->needLtZero = true; break;
						case DataType::CppType::BoolType: accessorFunc = "BoolValue"; break;
						default: break;
					}
				}
				if (accessorFunc == "Value" && dsType == DataType::Type::Array && (borrowArray || (this->borrowArgument && this->writtenType->cppType == DataType::CppType::ArrType)))
					accessorFunc = "ValueRef";
			}
		}
	}

	if (this->callParameters != nullptr && parCpp == "") // Parameters
	{
		int p = 0;
		if (parenthesis)
			parCpp += "(";

		StringId funcScope = STR(global);
		if (targetFunc != nullptr)
			funcScope = targetFunc->getScope();
		else if (funcSign != nullptr && funcSign->needScope)
			funcScope = STR(any);

		if (funcScope != STR(global) && (funcScope != STR(app) || (targetFunc != nullptr && targetFunc->isCppSeparate)) && !funcInstance) // Send in scope for non-global/non-instance
		{
			if (thisPtrValid || scope->current != funcScope) // Make new scope
			{
				String scopeType, scopeArgs = "self";

				if (funcScope != STR(any)) // Scope<T> struct
				{
					scopeType = "<" + String(funcScope) + ">";
					if (thisPtrValid && this->func->structObject->name == funcScope) // Get this pointer (if it matches T)
						scopeArgs = "this";
				}
				else // ScopeAny struct
				{
					scopeType = "Any"; ;
					if (scope->current == STR(app) && funcSign != nullptr && funcSign->needScope) // Send global app into GM function
						scopeArgs = "global::_app->id";
					else if (thisPtrValid)
						scopeArgs = "this->id";
				}

				parCpp += "Scope" + scopeType + "(" + scopeArgs + ")";
			}
			else // Send in copy of current Scope variable
				parCpp += "self";

			p++;
		}

		if (varArgs && this->callParameters.size() > 0) // Variable* arguments
		{
			if (p > 0)
				parCpp += ", ";
			parCpp += toExpressionArrayCpp(argumentScope, this->callParameters);
		}
		else // Fixed arguments
		{
			List<Variable*> args = List<Variable*>(); // Get arguments for checking
			if (targetFunc != nullptr)
			{
				for (Variable* var : targetFunc->vars)
					if (var->line == 0)
						args.add(var);

				if (this->callParameters.size() > args.size() && targetFunc->cppSeparateHeader == "")
				{
					Console::writeLine("FATAL ERROR: Invalid argument count for {2} in {0}:{1}", this->func->name, this->line, targetFunc->name);
					std::exit(1);
				}
			}

			bool isArrayPush = (this->name == STR(array_push) && this->callParameters.size() == 2);
			bool isArrayAdd = (this->name == STR(array_add) && this->callParameters.size() >= 2);
			if ((isArrayPush || isArrayAdd) && this->nextInChain == nullptr && this->arrayAccessors.empty())
			{
				Expression* arrExpr = this->callParameters[0];
				Expression* valExpr = this->callParameters[1];
				bool directAppend = isArrayPush ||
					(this->callParameters.size() >= 3 && this->callParameters[2]->isFalseLiteral()) ||
					(this->callParameters.size() == 2 &&
					 valExpr->resolvedType->cppType != DataType::CppType::ArrType &&
					 valExpr->resolvedType->cppType != DataType::CppType::VarType);

				if (directAppend &&
					(arrExpr->resolvedType->cppType == DataType::CppType::ArrType ||
					 arrExpr->resolvedType->cppType == DataType::CppType::VarType))
				{
					Accessor* refAcc = arrExpr->unwrapTailAccessor();
					if (refAcc != nullptr && refAcc->arrayAccessors.size() > 0)
						refAcc->markAsAssign(this);
					String arrCpp = arrExpr->toCpp(argumentScope);
					String valCpp = valExpr->toCpp(argumentScope);

					// Member macros and container elements can emit variants despite an inferred array type
					DataType::CppType arrCppType = arrExpr->getResolvedCppType();
					if (refAcc != nullptr)
					{
						if (refAcc->arrayAccessors.size() > 0)
							arrCppType = DataType::CppType::VarType;
						else if (refAcc->callParameters == nullptr)
							arrCppType = refAcc->writtenType->cppType;
					}
					if (arrCppType == DataType::CppType::ArrType)
						return arrCpp + ".Append(" + valCpp + ")";
					return arrCpp + ".Arr().Append(" + valCpp + ")";
				}
			}

			int arg = 0;
			for (Expression* expr : this->callParameters)
			{
				// Const array arguments can report their size without a mutable reference wrapper
				if (this->name == STR(array_length) && expr->type == Type::Accessor)
				{
					Accessor* array = static_cast<Accessor*>(expr);
					Variable* var = Program::findVariable(argumentScope.current, array->name, this->func, *argumentScope.location, this->line);
					if (array->nextInChain == nullptr && array->callParameters == nullptr && array->arrayAccessors.empty() &&
						var != nullptr && var->scope == this->func->name && var->line == 0 &&
						var->type->cppType == DataType::CppType::ArrType && this->func->constRefArgs.contains(array->name))
						return array->toCpp(argumentScope) + ".Size()";
				}

				bool createRef = (targetFunc != nullptr && arg < static_cast<int>(args.size()) && args[arg]->isReference) ||
					(funcSign != nullptr && funcSign->varCreateRef && arg < static_cast<int>(funcSign->argTypes.size()) && funcSign->argTypes[arg]->isCppVarType()) ||
					(this->name == STR(array_push) && arg == 0);
				if (createRef)
				{
					// Reference arguments must access the stored element rather than a Value copy
					if (Accessor* refAcc = expr->unwrapTailAccessor(); refAcc != nullptr && refAcc->arrayAccessors.size() > 0)
						refAcc->markAsAssign(this);
				}
				else if (argumentIsTypedValue(targetFunc, funcSign, args, arg))
				{
					// Typed arguments are converted from the borrowed element before the call, avoiding a variant copy
					if (Accessor* valueAcc = expr->unwrapTailAccessor();
						valueAcc != nullptr && valueAcc->arrayAccessors.size() == 1 && valueAcc->callParameters == nullptr && valueAcc->assignExpr == nullptr)
						valueAcc->borrowArgument = true;
				}
				String exprCpp = expr->toCpp(argumentScope);
				if (createRef)
					exprCpp = "VarType::CreateRef(" + exprCpp + ")";

				parCpp += (p++ > 0 ? ", " : "");

				if (funcSign != nullptr &&
				   funcSign->argTypes[arg]->cppType == DataType::CppType::IntType && !expr->isIntValue() &&
				   expr->resolvedType->cppType != DataType::CppType::IntType) // Cast to int for GM functions
					parCpp += "(IntType)(" + exprCpp + ")";
				else
					parCpp += exprCpp;

				arg++;
			}

			// Add missing arguments as default values
			if (targetFunc != nullptr && targetFunc->args->requiredArgs > static_cast<int>(this->callParameters.size()))
			{
				Console::writeLine("WARNING: Expected {2} parameter(s) to {3}, got {4} in {0}:{1}", this->func->name, this->line, targetFunc->args->requiredArgs, this->name, this->callParameters.size());
				for (int i = this->callParameters.size(); i < targetFunc->args->requiredArgs; i++)
					parCpp += (p++ > 0 ? ", " : "") + args[i]->type->toCppDefaultValue();
			}
		}

		if (parenthesis)
			parCpp += ")";
	}

	cpp += parCpp;

	if (this->arrayAccessors.size() > 1)
	{
		// Apply every accessor independently
		for (ArrayAccessor* acc : this->arrayAccessors)
		{
			if (acc->type == DataType::Type::Array)
			{
				// Copy the final read value instead of retaining a vector component reference
				if (borrowArray && acc == this->arrayAccessors[0])
					cpp += ".ValueRef(" + acc->expr->toCpp(argumentScope) + ")";
				else if (this->assignExpr == nullptr && acc == this->arrayAccessors[this->arrayAccessors.size() - 1])
					cpp += ".Value(" + acc->expr->toCpp(argumentScope) + ")";
				else
					cpp += "[" + acc->expr->toCpp(argumentScope) + "]";
				continue;
			}

			if (acc->type == DataType::Type::List)
				cpp = "DsList(" + cpp + ")";
			else if (acc->type == DataType::Type::AnyMap)
				cpp = "DsMap(" + cpp + ")";

			String indexCpp = acc->expr->toCpp(argumentScope);
			if (this->assignExpr == nullptr)
				cpp += ".Value(" + indexCpp + ")";
			else
				cpp += "[" + indexCpp + "]";
		}
	}
	else
	{
		if (accessorFunc != "")
			cpp += "." + accessorFunc + "(";

		for (ArrayAccessor* acc : this->arrayAccessors)
		{
			if (accessorFunc == "")
				cpp += "[";
			cpp += acc->expr->toCpp(argumentScope);
			if (accessorFunc == "")
				cpp += "]";
		}
		if (accessorFunc != "")
			cpp += ")";
	}

	if (this->nextInChain == nullptr && this->addSubOp != Token::Type::Unknown) // ++ or --
		cpp += Token::toCpp(this->addSubOp);

	return cpp;
}

String Accessor::toConditionCpp(ResolveScope* scope, bool parenthesis)
{
	String cpp = toCpp(scope);

	if (this->needLtZero) // Set to true for Int/Real variables
		cpp += " > 0";

	if (parenthesis && this->needLtZero)
		return "(" + cpp + ")";
	else
		return cpp;
}

StringId Accessor::getNextInChainScope(ResolveScope* scope)
{
	if (Program::objects.containsKey(this->name)) // Object* reference
		return this->name;

	if (this->name == STR(id) || this->name == STR(self)) // Scope reference
		return scope->currentInChain;

	else if (this->name == STR(other)) // Previous scope reference
		return scope->previous != 0 ? scope->previous : STR(any);

	else // Variable* reference
	{
		Function* findVarFunc = (this->previousInChain != nullptr ? nullptr : this->func); // Local variables only visible for first accessor in chain
		Function* funcUpdateScope = (this->previousInChain != nullptr ? nullptr : scope->funcUpdateScope);
		Variable* var = Program::findVariable(scope->currentInChain, this->name, findVarFunc, *scope->location, this->line, funcUpdateScope);

		StringId varRefId = 0;
		if (var != nullptr)
		{
			if (this->arrayAccessors.size() > 0)
			{
				for (DataType::Assignment* ass : var->type->getAssignments()) // Check assignments of variable for containers
				{
					if (ass->rawType >= DataType::Type::Array)
					{
						if (varRefId != 0) // Multiple containers found containing references, exit with STR(any)
							return STR(any);

						varRefId = ass->containerStorage->getUniqueReferenceId();
					}
				}
			}
			else
				varRefId = var->type->getUniqueReferenceId();
		}

		return (varRefId == 0 ? STR(any) : varRefId);
	}
}

Function* Accessor::getUserFunction(ResolveScope* scope)
{
	if (Program::objects.containsKey(scope->currentInChain)) // Check instance functions
		if (Program::objects[scope->currentInChain]->instanceFunctions.containsKey(this->name))
			return Program::objects[scope->currentInChain]->instanceFunctions[this->name];

	if (Program::functions.containsKey(this->name)) // Check global functions
		return Program::functions[this->name];

	return nullptr;
}

StringId Accessor::getAccessorName()
{
	return this->nextInChain == nullptr ? this->name : 0;
}

Accessor::ArrayAccessor::ArrayAccessor(DataType::Type type, Expression* expression, bool isRef)
{
	this->type = type;
	this->expr = expression;
	this->isReference = isRef;
}

}
