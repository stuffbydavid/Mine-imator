#include "Generated/Scripts.hpp"

#include "Asset/Buffer.hpp"
#include "Asset/VertexBuffer.hpp"
#include "World/Schematic.hpp"
#include "World/World.hpp"

namespace CppProject
{
	static constexpr IntType BLOCK_BOX_RADIUS = 2;
	static constexpr IntType BLOCK_BOX_SIZE = BLOCK_BOX_RADIUS * 2 + 1;

	static const QVector<WorldVec> BLOCK_UPDATE_ADJACENT_OFFSETS = {
		{ 0, -1, 1 }, { 0, 1, 1 }, { 1, 0, 1 }, { -1, 0, 1 },
		{ 0, -1, -1 }, { 0, 1, -1 }, { 1, 0, -1 }, { -1, 0, -1 }
	};
	static const QVector<WorldVec> BLOCK_UPDATE_VERTICAL_OFFSETS = {
		{ 0, 0, 2 }, { 0, 0, -2 }
	};

	static IntType BlockMeshesGetAddedIndex(obj_timeline* self, const WorldVec& pos)
	{
		// Find the latest override at this block position
		for (IntType i = self->blocks_added.Size() - 1; i >= 0; i--)
		{
			const ArrType& entry = self->blocks_added.vec.Value(i).Arr();
			const VecType blockPos = entry.vec.Value(0).ToVec();
			if (blockPos.x == pos.x && blockPos.y == pos.y && blockPos.z == pos.z)
				return i;
		}

		return -1;
	}

	static BuilderState BlockMeshesGetAddedState(obj_timeline* self, const ArrType& entry)
	{
		IntType paletteIndex = entry.IntValue(1);
		if (paletteIndex < 0 || paletteIndex >= self->blocks_added_palette.Size())
			return {};

		const ArrType& palette = self->blocks_added_palette.vec.Value(paletteIndex).Arr();
		return { uint16_t(palette.IntValue(0)), uint16_t(palette.IntValue(1)), palette.BoolValue(2) };
	}

	static BuilderState BlockMeshesGetBlock(obj_timeline* self, IntType xx, IntType yy, IntType zz, BoolType source)
	{
		BuilderState state;
		obj_template* temp = ObjTypeOpt(obj_template, self->temp);

		// Valid scenery
		obj_resource* res = nullptr;
		if (temp)
			res = ObjTypeOpt(obj_resource, temp->scenery);

		if ((self->type == e_tl_type_SCENERY && !temp) || (res && !res->ready))
			return state;

		// Look up added block at position
		IntType addedIndex = -1;
		if (!source)
			addedIndex = BlockMeshesGetAddedIndex(self, { xx, yy, zz });

		// Read the complete edited state
		if (addedIndex >= 0)
			return BlockMeshesGetAddedState(self, self->blocks_added.vec.Value(addedIndex).Arr());

		// No source blocks available without a resource
		if (!res)
			return state;

		WorldVec size = res->scenery_size.ToVec();
		WorldVec repeat = { 1, 1, 1 };
		if (temp->block_repeat_enable)
			repeat = temp->block_repeat.ToVec();

		// Valid size and position
		if (size.x <= 0 || size.y <= 0 || size.z <= 0 ||
			xx < 0 || yy < 0 || zz < 0 ||
			xx >= size.x * repeat.x || yy >= size.y * repeat.y || zz >= size.z * repeat.z)
			return state;

		// Undo the builder-to-render transform and locate the source mesh
		IntType oldx = xx;
		xx = size.y - 1 - yy % size.y;
		yy = oldx % size.x;
		zz %= size.z;
		
		IntType meshIndex = block_mesh_get_index(xx, yy, zz, res->block_meshes_num.x, res->block_meshes_num.y);
		if (meshIndex < 0 || meshIndex >= res->block_meshes.Size())
			return state;

		obj_block_mesh* mesh = ObjTypeOpt(obj_block_mesh, res->block_meshes.Value(meshIndex));
		if (!mesh || mesh->block_palette_buffer == null_ || mesh->block_grid_buffer == null_)
			return state;

		Buffer* palette = FindBuffer(mesh->block_palette_buffer);
		Buffer* grid = FindBuffer(mesh->block_grid_buffer);
		if (!palette || !grid)
			return state;

		WorldVec gridSize = mesh->block_grid_size;
		xx %= block_mesh_size;
		yy %= block_mesh_size;
		zz %= block_mesh_size;
		if (xx >= gridSize.x || yy >= gridSize.y || zz >= gridSize.z)
			return state;

		IntType count = palette->data.Size() / 4;
		IntType totalSize = gridSize.x * gridSize.y * gridSize.z;
		if (!count || count > totalSize)
			return state;

		int bits = 0;
		while ((quint64(1) << bits) < (quint64)count)
			bits++;

		IntType gridBytes = (totalSize * bits + 7) / 8;
		if (gridBytes + (count + 7) / 8 > grid->data.Size())
			return state;

		// Read only the bytes touched by this packed index
		IntType bitPos = ((zz * gridSize.y + yy) * gridSize.x + xx) * bits;
		int shift = bitPos % 8;
		int bytes = (shift + bits + 7) / 8;
		quint64 packed = 0;
		for (int b = 0; b < bytes; b++)
			packed |= quint64(grid->data[bitPos / 8 + b]) << (b * 8);

		IntType index = (packed >> shift) & ((quint64(1) << bits) - 1);
		if (index >= count)
			return state;

		const uchar* entry = palette->data.Data() + index * 4;
		state.blockId = entry[0] | (uint16_t(entry[1]) << 8);
		state.stateId = entry[2] | (uint16_t(entry[3]) << 8);

		// Read the source waterlogging bit
		IntType byteIndex = gridBytes + index / 8;
		uchar bitMask = 1 << (index % 8);
		state.waterlogged = (grid->data[byteIndex] & bitMask) != 0;
		
		return state;
	}

	static QVector<BuilderState> BlockMeshesReadBox(obj_timeline* self, const WorldVec& pos, BoolType source)
	{
		// Read a 5x5x5 block box in builder axis order
		QVector<BuilderState> blocks;
		blocks.reserve(BLOCK_BOX_SIZE * BLOCK_BOX_SIZE * BLOCK_BOX_SIZE);

		for (IntType dz = -BLOCK_BOX_RADIUS; dz <= BLOCK_BOX_RADIUS; dz++)
		for (IntType dy = -BLOCK_BOX_RADIUS; dy <= BLOCK_BOX_RADIUS; dy++)
		for (IntType dx = -BLOCK_BOX_RADIUS; dx <= BLOCK_BOX_RADIUS; dx++)
		{
			WorldVec blockPos = pos + WorldVec(dy, -dx, dz);
			blocks.append(BlockMeshesGetBlock(self, blockPos.x, blockPos.y, blockPos.z, true));
		}

		if (source)
			return blocks;

		// Overlay edits once per box, keeping the latest entry at each position
		for (IntType i = 0; i < self->blocks_added.Size(); i++)
		{
			const ArrType& entry = self->blocks_added.vec.Value(i).Arr();
			VecType addedPos = entry.vec.Value(0).ToVec();
			WorldVec offset = WorldVec(addedPos) - pos;
			if (offset.x < -BLOCK_BOX_RADIUS || offset.x > BLOCK_BOX_RADIUS ||
				offset.y < -BLOCK_BOX_RADIUS || offset.y > BLOCK_BOX_RADIUS ||
				offset.z < -BLOCK_BOX_RADIUS || offset.z > BLOCK_BOX_RADIUS)
				continue;

			IntType index = ((offset.z + BLOCK_BOX_RADIUS) * BLOCK_BOX_SIZE + offset.x + BLOCK_BOX_RADIUS) * BLOCK_BOX_SIZE - offset.y + BLOCK_BOX_RADIUS;
			blocks[index] = BlockMeshesGetAddedState(self, entry);
		}

		return blocks;
	}

	static Section* BlockMeshesCreateSection(const WorldVec& offset)
	{
		// Keep the local block box in one builder section
		Builder::size = { SECTION_SIZE, SECTION_SIZE, SECTION_SIZE };
		Builder::offset = offset;
		Builder::sectionsNum = { 1, 1, 1 };
		Builder::sectionsXY = 1;
		if (Builder::sections.Size() != 1)
			Builder::sections.Alloc(1, false);

		Section* section = new Section({ 0, 0, 0 }, { SECTION_SIZE, SECTION_SIZE, SECTION_SIZE });
		section->AddBuilderState({ 0, 0, false });
		Builder::sections[0] = section;

		return section;
	}

	static BoolType BlockMeshesGetBox(obj_timeline* self, const WorldVec& pos, IntType mode, BoolType legacy,
		BuilderState& state, WorldVec& connectedPos, BoolType place = false)
	{
		if (!state.blockId)
			return false;

		// Overrides already contain resolved states
		if (legacy && mode == e_builder_mode_RESOLVE_STATE && BlockMeshesGetAddedIndex(self, pos) >= 0)
			return true;

		// Find the state script for this block
		obj_block* block = ObjType(obj_block, global::block_objs.Value(state.blockId));
		IntType script = block->set_script;
		if (script < 0)
			return false;

		obj_template* temp = ObjTypeOpt(obj_template, self->temp);
		obj_resource* res = temp ? ObjTypeOpt(obj_resource, temp->scenery) : nullptr;

		// Run the block's state script against a small source box
		std::unique_ptr<Section> section(BlockMeshesCreateSection({ 0, 0, 0 }));
		const QVector<BuilderState> blocks = BlockMeshesReadBox(self, pos, false);
		IntType index = 0;

		// Copy the local block box into the temporary section
		for (IntType zz = 0; zz < BLOCK_BOX_SIZE; zz++)
		for (IntType yy = 0; yy < BLOCK_BOX_SIZE; yy++)
		for (IntType xx = 0; xx < BLOCK_BOX_SIZE; xx++, index++)
		{
			BuilderState boxState = blocks[index];
			if (place && xx == BLOCK_BOX_RADIUS && yy == BLOCK_BOX_RADIUS && zz == BLOCK_BOX_RADIUS)
				boxState = state;
			else if (res && res->scenery_filter_enabled && boxState.blockId && block_get_filtered(res->id, global::block_objs.Value(boxState.blockId)))
				boxState = {};

			section->builder.paletteIndices[section->GetBlockOffset({ xx, yy, zz })] = section->AddBuilderState(boxState);
		}

		// Configure an isolated state or connection query
		std::unique_ptr<obj_builder_thread> thread(new obj_builder_thread);
		thread->builder_mode = mode;
		thread->builder_scenery = (!place && state.blockId == BlockMeshesGetBlock(self, pos.x, pos.y, pos.z, true).blockId);
		thread->builder_scenery_legacy = legacy;

		thread->build_size = ArrType::From({ BLOCK_BOX_SIZE, BLOCK_BOX_SIZE, BLOCK_BOX_SIZE });
		thread->build_max_pos = thread->build_size;
		thread->build_size_xy = BLOCK_BOX_SIZE * BLOCK_BOX_SIZE;
		thread->build_size_total = thread->build_size_xy * BLOCK_BOX_SIZE;
		thread->build_pos = ArrType::From({ BLOCK_BOX_RADIUS, BLOCK_BOX_RADIUS, BLOCK_BOX_RADIUS });
		thread->build_edit = true;

		thread->block_current = block->id;
		thread->block_state_id_current = state.stateId;

		// State scripts need the original adjacent faces for solid connections
		for (IntType face = XP; face <= ZN; face++)
		{
			VecType offset = dir_get_vec3(face);
			WorldVec otherPos = WorldVec(BLOCK_BOX_RADIUS, BLOCK_BOX_RADIUS, BLOCK_BOX_RADIUS) + WorldVec(offset);
			BuilderState otherState = section->GetBuilderState(otherPos);
			obj_block* otherBlock = otherState.blockId ? ObjTypeOpt(obj_block, global::block_objs.Value(otherState.blockId)) : nullptr;
			if (!otherBlock)
				continue;

			VarType modelObjs = block_get_state_models(otherBlock->id);
			if (!modelObjs.IsArray())
				continue;

			VarType value = modelObjs.Arr().Value(otherState.stateId);
			if (value.IsArray() || value.IsUndefined() || value == null_)
				continue;

			Object* model = ObjOpt(value);
			if (!model || model->GetIntRef(M_model_amount) == 0)
				continue;

			builder_set_neighbor_face(Scope<obj_builder_thread>(thread.get(), self->id), model->GetVarRef(M_model).Arr().IntValue(0), face);
		}

		// Run the script and retain any resolved state
		VarType result = script_execute(Scope<obj_builder_thread>(thread.get(), self->id), { script });
		if (mode == e_builder_mode_RESOLVE_STATE)
			state.stateId = (uint16_t)thread->block_state_id_current.ToInt();

		// Release temporary builder data before returning the result
		section.reset();
		Builder::sections.FreeData();
		Builder::offset = { 0, 0, 0 };

		if (mode == e_builder_mode_GET_CONNECT)
		{
			// Get connected block position from script
			if (!result.IsVec())
				return false;

			WorldVec offset = WorldVec(result.ToVec()) - WorldVec(BLOCK_BOX_RADIUS, BLOCK_BOX_RADIUS, BLOCK_BOX_RADIUS);
			connectedPos = pos + WorldVec(offset.y, -offset.x, offset.z);
		}

		return true;
	}

	static IntType BlockMeshesGetAxisIndex(IntType blockPos, IntType sourceSize, BoolType reversed = false)
	{
		// Meshes before the source have negative indices
		if (blockPos < 0)
		{
			IntType distance = -blockPos;
			IntType meshesBeforeSource = (distance + block_mesh_size - 1) / block_mesh_size;
			return -meshesBeforeSource;
		}

		IntType sourceMeshCount = (sourceSize + block_mesh_size - 1) / block_mesh_size;
		if (blockPos >= sourceSize)
		{
			IntType distance = blockPos - sourceSize;
			IntType meshOffset = distance / block_mesh_size;
			return sourceMeshCount + meshOffset;
		}

		// Reversed source partitions can start with a partially filled mesh
		if (reversed)
		{
			IntType reversedBlockPos = sourceSize - 1 - blockPos;
			IntType reversedMeshIndex = reversedBlockPos / block_mesh_size;
			return sourceMeshCount - 1 - reversedMeshIndex;
		}

		return blockPos / block_mesh_size;
	}

	static IntType BlockMeshesGetBuildIndex(const WorldVec& pos, const WorldVec& sourceSize)
	{
		WorldBox sourceBounds({ 0, 0, 0 }, sourceSize);
		if (sourceBounds.Contains(pos))
			return (pos.z * sourceSize.y + pos.y) * sourceSize.x + pos.x;

		// Ensure distinct keys for negative coordinates
		return -1 - Builder::GetSection(pos)->GetBlockOffset(pos);
	}

	ArrType block_meshes_get_block(Scope<obj_timeline> self, IntType xx, IntType yy, IntType zz, BoolType source, BoolType resolve)
	{
		BuilderState state = BlockMeshesGetBlock(self.object, xx, yy, zz, source);

		// Resolve neighboring state data only when explicitly requested
		if (resolve && !source)
		{
			WorldVec connectedPos;
			BlockMeshesGetBox(self.object, { xx, yy, zz }, e_builder_mode_RESOLVE_STATE, true, state, connectedPos);
		}

		return ArrType::From({ (IntType)state.blockId, (IntType)state.stateId, state.waterlogged });
	}

	IntType block_meshes_update_place(Scope<obj_timeline> self, IntType xx, IntType yy, IntType zz, IntType blockId, IntType stateId)
	{
		BuilderState state = { uint16_t(blockId), uint16_t(stateId), false };
		WorldVec connectedPos;
		BlockMeshesGetBox(self.object, { xx, yy, zz }, e_builder_mode_RESOLVE_STATE, false, state, connectedPos, true);
		return state.stateId;
	}

	IntType block_mesh_get_index(IntType xx, IntType yy, IntType zz, IntType meshesx, IntType meshesy)
	{
		return ((zz / block_mesh_size) * meshesy + yy / block_mesh_size) * meshesx + xx / block_mesh_size;
	}

	BoolType block_mesh_load_blocks(Scope<obj_block_mesh> self, IntType originx, IntType originy, IntType originz)
	{
		// Clear previous block data
		if (self->block_palette_buffer != null_)
			buffer_delete(self->block_palette_buffer);

		if (self->block_grid_buffer != null_)
			buffer_delete(self->block_grid_buffer);

		WorldVec size = {
			self->block_grid_size.Value(X_).ToInt(),
			self->block_grid_size.Value(Y_).ToInt(),
			self->block_grid_size.Value(Z_).ToInt()
		};

		// Keep temporary indices until the complete palette determines their bit width
		IntType sizeTotal = size.x * size.y * size.z;
		Heap<uint32_t> indices(sizeTotal);
		QVector<quint64> entries;
		QHash<quint64, uint32_t> palette;
		QHash<Section*, QVector<int>> sectionMappings;
		BoolType active = false;
		IntType blockPos = 0;

		// Visit blocks in XYZ order, with X varying fastest
		for (IntType zz = 0; zz < size.z; zz++)
		for (IntType yy = 0; yy < size.y; yy++)
		for (IntType xx = 0; xx < size.x;)
		{
			WorldVec pos = { originx + xx, originy + yy, originz + zz };
			Section* section = Builder::GetSection(pos);

			// Cache section-to-mesh palette mappings to avoid hashing every block
			auto mapping = sectionMappings.find(section);
			if (mapping == sectionMappings.end())
				mapping = sectionMappings.insert(section, QVector<int>(qMax(1, (int)section->builder.palette.Size()), -1));

			// Stop at the section boundary, accounting for an unaligned world selection
			IntType run = qMin(size.x - xx, SECTION_SIZE - ((pos.x + Builder::offset.x) & SECTION_SIZEM1));
			IntType offset = section->GetBlockOffset(pos);
			for (IntType i = 0; i < run; i++, blockPos++)
			{
				// Empty and single-entry sections do not need an index lookup
				int sourceIndex = 0;
				if (section->builder.palette.Size() > 1)
					sourceIndex = section->builder.paletteIndices[offset + i];

				int& index = mapping.value()[sourceIndex];
				if (index < 0)
				{
					BuilderState state;
					if (section->builder.palette.Size())
						state = section->builder.palette[sourceIndex];

					// Ignore unused state values on air blocks
					if (!state.blockId)
						state.stateId = 0;

					// Waterlogged and dry blocks need separate palette entries
					quint64 key = quint64(state.blockId) | (quint64(state.stateId) << 16) | (quint64(state.waterlogged) << 32);
					auto found = palette.constFind(key);
					if (found == palette.constEnd())
					{
						index = entries.size();
						entries.append(key);
						palette.insert(key, index);
					}
					else
						index = found.value();

					active |= (state.blockId != 0 || state.waterlogged);
				}

				indices[blockPos] = index;
			}

			xx += run;
		}

		// Use the minimum number of bits needed to address the palette
		int bits = 0;
		while ((1u << bits) < (uint32_t)entries.size())
			bits++;

		// Reserve whole bytes for the grid followed by one waterlogged bit per entry
		IntType gridBytes = (sizeTotal * bits + 7) / 8;
		Buffer* paletteBuffer = new Buffer(entries.size() * 4, false, 1);
		Buffer* gridBuffer = new Buffer(gridBytes + (entries.size() + 7) / 8, false, 1);
		self->block_palette_buffer = paletteBuffer->id;
		self->block_grid_buffer = gridBuffer->id;

		// Write each block/state pair as four little-endian bytes
		for (int i = 0; i < entries.size(); i++)
		{
			quint64 entry = entries[i];
			for (int b = 0; b < 4; b++)
				paletteBuffer->data[i * 4 + b] = (uchar)(entry >> (b * 8));

			// Store the waterlogged flag separately from the four-byte palette entry
			if (entry >> 32)
				gridBuffer->data[gridBytes + i / 8] |= 1 << (i % 8);
		}

		// Pack indices consecutively, including those that cross byte boundaries
		for (IntType p = 0; p < sizeTotal && bits > 0; p++)
		{
			uint32_t value = indices[p];
			IntType bitPos = p * bits;
			int remaining = bits;

			// Fill the available bits in each byte before advancing
			while (remaining > 0)
			{
				int shift = bitPos % 8;
				int take = qMin(remaining, 8 - shift);
				gridBuffer->data[bitPos / 8] |= (value & ((1u << take) - 1)) << shift;
				value >>= take;
				bitPos += take;
				remaining -= take;
			}
		}

		return active;
	}

	ArrType tl_export_schematic(Scope<obj_timeline> self, StringType filename)
	{
		try
		{
			SchematicExport schematic(self.object);
			schematic.Save(filename);
			return schematic.GetTimelineData();
		}
		catch (const QString& error)
		{
			WARNING("Could not export schematic: " + error);
			message_set_caption(text_get({ StringType("error/export_schematic_caption") }));
			show_message(StringType("Could not export schematic:\n" + error));
		}

		return ArrType();
	}

	VarType tl_update_block_meshes(Scope<obj_timeline> self, VarType pos, IntType blockId, IntType stateId, VarType restoreBlocks, BoolType replace)
	{
		struct BlockEdit
		{
			WorldVec pos;
			BuilderState state;
		};

		obj_template* temp = ObjTypeOpt(obj_template, self->temp);
		obj_resource* res = nullptr;
		if (temp)
			res = ObjTypeOpt(obj_resource, temp->scenery);

		if ((self->type != e_tl_type_SCENERY && self->type != e_tl_type_STRUCTURE) ||
			(self->type == e_tl_type_SCENERY && !temp) || (res && !res->ready))
			return null_;

		// A block position is supplied to add/replace a block
		BoolType adding = pos.IsContainer();
		QVector<BlockEdit> blockEdits;
		WorldVec editBlockPos;
		if (adding)
			editBlockPos = pos.ToVec();

		BoolType legacy = false;
		BoolType keepWater = true;
		WorldVec size, sourceMeshNum;

		// Repeat setting
		WorldVec repeat = { 1, 1, 1 };
		if (temp && temp->block_repeat_enable)
			repeat = temp->block_repeat.ToVec();

		IntType repeatCount = repeat.x * repeat.y * repeat.z;
		WorldVec oldMeshNum = self->block_meshes_num;
		IntType oldMeshCount = oldMeshNum.x * oldMeshNum.y * oldMeshNum.z;
		BoolType rebuild = (!adding || !self->block_meshes_edit.Size() || self->block_meshes_edit.Size() != oldMeshCount * repeatCount);

		// Load scenery resource settings and source blocks
		if (res)
		{
			keepWater = !block_get_filtered(res->id, FindMap(ObjType(obj_minecraft_assets, global::mc_assets)->block_name_map)->Value("water"));
			size = res->scenery_size.ToVec();

			IntType meshCount = res->block_meshes.Size();
			BoolType needBlocks = !meshCount;
			for (IntType s = 0; s < meshCount; s++)
			{
				obj_block_mesh* mesh = ObjTypeOpt(obj_block_mesh, res->block_meshes.Value(s));
				if (mesh && (mesh->block_palette_buffer == null_ || mesh->block_grid_buffer == null_))
					needBlocks = true;
			}

			if (needBlocks)
			{
				// Read blocks only from file without regenerating meshes
				if (!res_load_scenery_file(Scope<obj_resource>(res), global::_app->project_folder + StringType("/") + res->filename, true))
					return null_;

				meshCount = res->block_meshes.Size();
				rebuild = true;
			}

			if (!meshCount)
				return null_;

			legacy = res->scenery_legacy;

			// Timeline meshes use scenery axes instead of builder axes
			sourceMeshNum = {
				res->block_meshes_num.Value(Y_).ToInt(),
				res->block_meshes_num.Value(X_).ToInt(),
				res->block_meshes_num.Value(Z_).ToInt()
			};
		}
		else
		{
			// Structures without a source start with one empty mesh
			size = { block_mesh_size, block_mesh_size, block_mesh_size };
			sourceMeshNum = { 1, 1, 1 };
		}

		WorldVec totalSize = size * repeat;
		WorldVec sourceBuildSize = { size.y, size.x, size.z };

		// Prepare the requested edits before updating any meshes
		if (adding)
		{
			if (restoreBlocks.IsArray())
			{
				// Apply all supplied states together before resolving neighbors
				for (IntType i = 0; i < restoreBlocks.Arr().Size(); i++)
				{
					const ArrType& entry = restoreBlocks.Arr().vec.Value(i).Arr();
					WorldVec blockPos = entry.Value(0).ToVec();
					BuilderState state = { (uint16_t)entry.IntValue(1), (uint16_t)entry.IntValue(2), false };
					if (entry.Size() > 3)
						state.waterlogged = entry.BoolValue(3);
					
					blockEdits.append({ blockPos, state });
				}
			}
			else
			{
				// Prepare a single placement
				BuilderState editState = { (uint16_t)blockId, (uint16_t)stateId, false };
				blockEdits.append({ editBlockPos, editState });
			}

			// Preserve water when replacing or removing mesh blocks
			obj_minecraft_assets* assets = ObjType(obj_minecraft_assets, global::mc_assets);
			IntType waterId = ObjType(obj_block, FindMap(assets->block_name_map)->Value("water"))->block_id;
			for (IntType i = 0; i < blockEdits.size(); i++)
			{
				BlockEdit& edit = blockEdits[i];
				if (edit.state.blockId == waterId)
					continue;

				if (restoreBlocks.IsArray() && restoreBlocks.Arr().vec.Value(i).Arr().Size() > 3)
					continue;

				BuilderState previous = BlockMeshesGetBlock(self.object, edit.pos.x, edit.pos.y, edit.pos.z, false);
				if (!edit.state.blockId)
				{
					if (previous.waterlogged)
						edit.state.blockId = waterId;
				}
				else
					edit.state.waterlogged = (previous.waterlogged || previous.blockId == waterId);
			}

			// Skip unchanged edits before rebuilding meshes or recording history
			BoolType unchanged = std::all_of(blockEdits.cbegin(), blockEdits.cend(), [&](const BlockEdit& edit)
			{
				BuilderState previous = BlockMeshesGetBlock(self.object, edit.pos.x, edit.pos.y, edit.pos.z, false);
				return (previous.blockId == edit.state.blockId &&
						previous.stateId == edit.state.stateId &&
						previous.waterlogged == edit.state.waterlogged);
			});
			if (unchanged)
				return null_;

			// Replacing a double block also clears its other half, unless both are included in the edit
			if (!restoreBlocks.IsArray() || replace)
			{
				IntType editCount = blockEdits.size();
				for (IntType i = 0; i < editCount; i++)
				{
					WorldVec blockPos = blockEdits[i].pos;
					BuilderState old = BlockMeshesGetBlock(self.object, blockPos.x, blockPos.y, blockPos.z, false);
					WorldVec connectedPos;
					if (!old.blockId ||
						!ObjType(obj_block, global::block_objs.Value(old.blockId))->has_connect ||
						!BlockMeshesGetBox(self.object, blockPos, e_builder_mode_GET_CONNECT, legacy, old, connectedPos))
						continue;

					BoolType supplied = std::any_of(blockEdits.cbegin(), blockEdits.cend(),
						[&](const BlockEdit& edit) { return edit.pos == connectedPos; });
					if (!supplied)
					{
						BuilderState connected = BlockMeshesGetBlock(self.object, connectedPos.x, connectedPos.y, connectedPos.z, false);
						BuilderState replacement = { 0, 0, false };
						if (connected.waterlogged)
							replacement.blockId = waterId;

						blockEdits.append({ connectedPos, replacement });
					}
				}
			}
		}

		// Reuse the allocated mesh bounds or rebuild from the source bounds
		QVector<WorldVec> blocksAdded;
		WorldVec oldMeshOffset = { 0, 0, 0 };
		WorldVec meshesAfterSource = { 0, 0, 0 };
		WorldVec oldAllocMin, oldAllocMax;
		if (!rebuild)
		{
			oldMeshOffset = self->block_meshes_offset;
			meshesAfterSource = oldMeshNum - sourceMeshNum - oldMeshOffset;
			oldAllocMin = oldMeshOffset * -block_mesh_size;
			oldAllocMax = totalSize + meshesAfterSource * block_mesh_size;
		}
		else
		{
			oldAllocMin = { 0, 0, 0 };
			oldAllocMax = totalSize;

			for (IntType s = 0; s < self->block_meshes_edit.Size(); s++)
				delete ObjTypeOpt(obj_block_mesh, self->block_meshes_edit.Value(s));

			self->block_meshes_transparent = (res && res->block_meshes_transparent);

			for (IntType i = 0; i < self->blocks_added.Size(); i++)
				blocksAdded.append((WorldVec)self->blocks_added.Value(i).Arr().Value(0));
		}

		// Include requested edits when extending the allocation
		for (const BlockEdit& edit : blockEdits)
			blocksAdded.append(edit.pos);

		WorldVec allocMin = oldAllocMin;
		WorldVec allocMax = oldAllocMax;
		WorldVec meshOffset = oldMeshOffset;

		// Grow allocation bounds in whole meshes, keeping the maximum exclusive
		for (const WorldVec& blockPos : blocksAdded)
		for (IntType a = X_; a <= Z_; a++)
		{
			if (blockPos[a] < allocMin[a])
			{
				IntType distance = -blockPos[a];
				meshOffset[a] = (distance + block_mesh_size - 1) / block_mesh_size;
				allocMin[a] = -meshOffset[a] * block_mesh_size;
			}

			if (blockPos[a] >= allocMax[a])
			{
				IntType distance = blockPos[a] - totalSize[a];
				meshesAfterSource[a] = distance / block_mesh_size + 1;
				allocMax[a] = totalSize[a] + meshesAfterSource[a] * block_mesh_size;
			}
		}

		WorldVec meshNum = sourceMeshNum + meshOffset + meshesAfterSource;
		IntType meshesPerRepeat = meshNum.x * meshNum.y * meshNum.z;
		IntType totalMeshCount = meshesPerRepeat * repeatCount;

		if (rebuild || !(allocMin == oldAllocMin) || !(allocMax == oldAllocMax))
		{
			ArrType meshes = array_create({ totalMeshCount, null_ });
			ArrType edits = array_create({ totalMeshCount, null_ });
			ArrType active = array_create({ totalMeshCount, false });
			WorldVec meshShift = meshOffset - oldMeshOffset;
			WorldVec copyMeshNum = oldMeshNum;
			if (rebuild)
				copyMeshNum = sourceMeshNum;

			IntType copyMeshCount = copyMeshNum.x * copyMeshNum.y * copyMeshNum.z;

			// Shift references and overrides together without moving their geometry
			for (IntType r = 0; r < repeatCount; r++)
			for (IntType zz = 0; zz < copyMeshNum.z; zz++)
			for (IntType yy = 0; yy < copyMeshNum.y; yy++)
			for (IntType xx = 0; xx < copyMeshNum.x; xx++)
			{
				WorldVec targetPos = WorldVec(xx, yy, zz) + meshShift;
				IntType targetIndex = (targetPos.z * meshNum.y + targetPos.y) * meshNum.x + targetPos.x;
				targetIndex += r * meshesPerRepeat;

				if (rebuild && res)
				{
					// Restore the source's swapped axes and reversed Y partition order
					IntType sourceX = sourceMeshNum.y - 1 - yy;
					IntType sourceY = xx;
					IntType sourceIndex = (zz * sourceMeshNum.x + sourceY) * sourceMeshNum.y + sourceX;
					meshes[targetIndex] = res->block_meshes.Value(sourceIndex);
					active[targetIndex] = res->block_meshes_active.Value(sourceIndex);
				}
				else if (!rebuild)
				{
					IntType sourceIndex = (zz * oldMeshNum.y + yy) * oldMeshNum.x + xx;
					sourceIndex += r * copyMeshCount;
					meshes[targetIndex] = self->block_meshes.Value(sourceIndex);
					edits[targetIndex] = self->block_meshes_edit.Value(sourceIndex);
					active[targetIndex] = self->block_meshes_active.Value(sourceIndex);
				}
			}

			self->block_meshes = meshes;
			self->block_meshes_edit = edits;
			self->block_meshes_active = active;
			self->block_meshes_num = (VecType)meshNum;
		}

		self->block_meshes_offset = (VecType)meshOffset;

		// Collect edited blocks and their six face neighbors
		QVector<WorldVec> blockPosList;
		QSet<IntType> blockPosKeys;
		WorldBox bounds(allocMin, allocMax);
		WorldVec boundsSize = allocMax - allocMin;

		// Liquid blocks require additional block updates
		auto hasLiquid = [](const BuilderState& state)
		{
			obj_block* block = ObjTypeOpt(obj_block, global::block_objs.Value(state.blockId));
			return state.waterlogged || (block && block->type == StringType("liquid"));
		};

		QVector<WorldVec> liquidEdits;
		for (const BlockEdit& edit : blockEdits)
			if (hasLiquid(edit.state))
				liquidEdits.append(edit.pos);

		for (const WorldVec& addedPos : blocksAdded)
		{
			BoolType liquid = std::find(liquidEdits.cbegin(), liquidEdits.cend(), addedPos) != liquidEdits.cend();

			for (IntType f = -1; f < block_faces; f++)
			{
				WorldVec blockPos = addedPos;

				// Find neighbor block
				switch (f)
				{
					case XP: blockPos.x++; break;
					case XN: blockPos.x--; break;
					case YP: blockPos.y++; break;
					case YN: blockPos.y--; break;
					case ZP: blockPos.z++; break;
					case ZN: blockPos.z--; break;
				}

				if (!bounds.Contains(blockPos))
					continue;

				if (!liquid)
					liquid = hasLiquid(BlockMeshesGetBlock(self.object, blockPos.x, blockPos.y, blockPos.z, false));

				// Avoid duplicate entries by hashing position
				WorldVec offsetPos = blockPos - allocMin;
				IntType key = (offsetPos.z * boundsSize.y + offsetPos.y) * boundsSize.x + offsetPos.x;
				if (!blockPosKeys.contains(key))
				{
					blockPosKeys.insert(key);
					blockPosList.append(blockPos);
				}
			}

			if (!liquid)
				continue;

			// Liquid corner heights also depend on diagonal blocks and neighboring layers
			for (IntType dz = -1; dz <= 1; dz++)
			for (IntType dy = -1; dy <= 1; dy++)
			for (IntType dx = -1; dx <= 1; dx++)
			{
				if (std::abs(dx) + std::abs(dy) + std::abs(dz) <= 1)
					continue;

				WorldVec blockPos = addedPos + WorldVec(dx, dy, dz);
				if (!bounds.Contains(blockPos))
					continue;

				WorldVec offsetPos = blockPos - allocMin;
				IntType key = (offsetPos.z * boundsSize.y + offsetPos.y) * boundsSize.x + offsetPos.x;
				if (blockPosKeys.contains(key))
					continue;

				BuilderState state = BlockMeshesGetBlock(self.object, blockPos.x, blockPos.y, blockPos.z, false);
				if (!hasLiquid(state))
					continue;

				blockPosKeys.insert(key);
				blockPosList.append(blockPos);
			}
		}

		// Apply generation settings shared by all affected blocks
		obj_builder* builder = ObjType(obj_builder, global::mc_builder);
		builder->build_randomize = true;
		builder->build_multithreaded = null_;
		builder->build_edges = !(global::_app->setting_scenery_remove_edges && size.x > scenery_large_threshold && size.y > scenery_large_threshold);
		builder->block_tl_add = false;
		builder->block_tl_types = null_;

		if (res)
		{
			builder->build_randomize = res->scenery_randomize;
			builder->block_tl_add = res->scenery_tl_all_types || res->scenery_tl_types.Arr().Size() > 0;
			builder->block_tl_types = res_get_block_timeline_types(Scope<obj_resource>(res));
		}

		const IntType bufferCount = e_block_depth_amount * e_block_vbuffer_amount;
		QHash<IntType, quint64> updatedVbuffers;
		QVector<BlockEdit> addedBlocksChanged;

		std::unique_ptr<Section> section;

		// Rebuild each affected block against its local neighbors
		for (IntType blockIndex = 0; blockIndex < blockPosList.size(); blockIndex++)
		{
			// Copy the position because extra dependencies can grow the work list
			const WorldVec blockPos = blockPosList[blockIndex];

			// Locate the block within its repeated source
			WorldVec repeatPos = { blockPos.x / size.x, blockPos.y / size.y, blockPos.z / size.z };
			for (IntType a = X_; a <= Z_; a++)
				repeatPos[a] = qBound<IntType>(0, repeatPos[a], repeat[a] - 1);

			WorldVec repeatOrigin = repeatPos * size;
			WorldVec localPos = blockPos - repeatOrigin;
			WorldVec buildBlockPos = { size.y - 1 - localPos.y, localPos.x, localPos.z };
			WorldVec buildOffset = WorldVec(BLOCK_BOX_SIZE - 1, BLOCK_BOX_SIZE - 1, BLOCK_BOX_SIZE - 1) - buildBlockPos;

			// Locate the mesh containing this block
			WorldVec meshPos = WorldVec(
				BlockMeshesGetAxisIndex(localPos.x, size.x),
				BlockMeshesGetAxisIndex(localPos.y, size.y, true),
				BlockMeshesGetAxisIndex(localPos.z, size.z)
			) + meshOffset;
			IntType repeatIndex = (repeatPos.z * repeat.y + repeatPos.y) * repeat.x + repeatPos.x;
			IntType index = (meshPos.z * meshNum.y + meshPos.y) * meshNum.x + meshPos.x;
			index += repeatIndex * meshesPerRepeat;

			// Create builder thread
			std::unique_ptr<obj_builder_thread> thread(new obj_builder_thread);
			Scope<obj_builder_thread> scope(thread.get(), self->id);
			thread->build_size = ArrType::From({ size.y, size.x, size.z });
			thread->build_transform = true;
			thread->build_edit = true;
			thread->builder_scenery_legacy = legacy;
			thread->block_tl_map = ds_int_map_create();
			
			// Mask of affected vertex buffers
			quint64 usedVbuffers = 0;

			// Both passes read the same source and current blocks
			const QVector<BuilderState> sourceBlocks = BlockMeshesReadBox(self.object, blockPos, true);
			const QVector<BuilderState> currentBlocks = BlockMeshesReadBox(self.object, blockPos, false);

			// Both passes write to the same edit mesh
			obj_block_mesh* source = ObjTypeOpt(obj_block_mesh, self->block_meshes.Value(index));
			obj_block_mesh* mesh = ObjTypeOpt(obj_block_mesh, self->block_meshes_edit.Value(index));
			if (!mesh)
			{
				mesh = new obj_block_mesh;
				self->block_meshes_edit[index] = mesh->id;
			}
			thread->block_mesh = mesh->id;

			// Remove triangles, then regenerate new geometry
			for (IntType mode : { e_builder_mode_REMOVE, e_builder_mode_GENERATE })
			{
				thread->builder_mode = mode;
				ds_map_clear(thread->block_tl_map);

				// Remove geometry with its previous bounds, then generate with the expanded bounds
				WorldVec passMin = allocMin;
				WorldVec passMax = allocMax;
				if (mode == e_builder_mode_REMOVE)
				{
					passMin = oldAllocMin;
					passMax = oldAllocMax;
				}

				// Only the outermost repeats extend beyond the source
				WorldVec localMin = { 0, 0, 0 };
				WorldVec localMax = size;
				for (IntType a = X_; a <= Z_; a++)
				{
					if (repeatPos[a] == 0)
						localMin[a] = passMin[a];
					if (repeatPos[a] == repeat[a] - 1)
						localMax[a] = passMax[a] - repeatOrigin[a];
				}

				WorldBox repeatBounds(localMin + repeatOrigin, localMax + repeatOrigin);
				thread->build_min_pos = ArrType::From({ size.y - localMax.y, localMin.x, localMin.z });
				thread->build_max_pos = ArrType::From({ size.y - localMin.y, localMax.x, localMax.z });

				WorldVec buildSize = localMax - localMin;
				thread->build_size_xy = buildSize.x * buildSize.y;
				thread->build_size_total = thread->build_size_xy * buildSize.z;

				// Start each pass with independent palette and model data
				section.reset(BlockMeshesCreateSection(buildOffset));

				// Fill ordinary builder sections, retaining air and waterlogged palette entries
				IntType boxIndex = 0;
				for (IntType dz = -BLOCK_BOX_RADIUS; dz <= BLOCK_BOX_RADIUS; dz++)
				for (IntType dy = -BLOCK_BOX_RADIUS; dy <= BLOCK_BOX_RADIUS; dy++)
				for (IntType dx = -BLOCK_BOX_RADIUS; dx <= BLOCK_BOX_RADIUS; dx++, boxIndex++)
				{
					WorldVec localBlockPos = blockPos + WorldVec(dy, -dx, dz);
					if (!repeatBounds.Contains(localBlockPos))
						continue;

					WorldVec bp = buildBlockPos + WorldVec(dx, dy, dz);
					BuilderState state = currentBlocks[boxIndex];
					if (mode == e_builder_mode_REMOVE && rebuild)
						state = sourceBlocks[boxIndex];

					// Retain source IDs for animated block exclusion
					IntType buildIndex = BlockMeshesGetBuildIndex(bp, sourceBuildSize);
					ds_map_add(thread->block_tl_map, buildIndex, (IntType)sourceBlocks[boxIndex].blockId);

					// Apply new states only when generating replacement geometry
					if (mode == e_builder_mode_GENERATE)
					{
						auto found = std::find_if(blockEdits.cbegin(), blockEdits.cend(),
							[&](const BlockEdit& edit) { return edit.pos == localBlockPos; }
						);
						if (found != blockEdits.cend())
							state = found->state;
					}

					// Match filter
					if (res && state.blockId && block_get_filtered(res->id, global::block_objs.Value(state.blockId)))
						state = { 0, 0, false };

					if (!keepWater)
						state.waterlogged = false;

					section->builder.paletteIndices[section->GetBlockOffset(bp)] = section->AddBuilderState(state);
				}

				// Resolve culling models before neighbor-dependent states
				for (IntType stage = 0; stage < 2; stage++)
				for (IntType dz = -1; dz <= 1; dz++)
				for (IntType dy = -1; dy <= 1; dy++)
				for (IntType dx = -1; dx <= 1; dx++)
				{
					BoolType genStage = (stage == 1);

					WorldVec bp = buildBlockPos + WorldVec(dx, dy, dz);
					thread->build_pos = ArrType::From({ bp.x, bp.y, bp.z });
					thread->build_pos_index = BlockMeshesGetBuildIndex(bp, sourceBuildSize);

					// Reconstruct imported and edited models using their original generation rules
					WorldVec modelPos = blockPos + WorldVec(dy, -dx, dz);
					thread->builder_scenery = (mode == e_builder_mode_REMOVE &&
						(rebuild || BlockMeshesGetAddedIndex(self.object, modelPos) < 0));

					builder_set_render_model(scope, bp.x, bp.y, bp.z, 0);
					builder_set_model(scope, genStage);
				}

				// Return to the center block after resolving neighbor models
				thread->build_pos = ArrType::From({ buildBlockPos.x, buildBlockPos.y, buildBlockPos.z });
				thread->build_pos_index = BlockMeshesGetBuildIndex(buildBlockPos, sourceBuildSize);
				thread->builder_scenery = (mode == e_builder_mode_REMOVE &&
					(rebuild || BlockMeshesGetAddedIndex(self.object, blockPos) < 0));

				IntType modelIndex = builder_get_render_model_index(scope, buildBlockPos.x, buildBlockPos.y, buildBlockPos.z);
				ArrType models;
				if (modelIndex > 0)
					models.Append(modelIndex);
				else if (modelIndex < 0)
					models = builder_get_render_model_multipart(buildBlockPos.x, buildBlockPos.y, buildBlockPos.z, -modelIndex);
				
				// Collect the material buffers used by the block's models
				for (IntType m = 0; m < models.Size(); m++)
				{
					obj_block_render_model* model = ObjType(obj_block_render_model, global::block_rendermodels.Value(models.IntValue(m)));
					for (IntType vb = 0; vb < bufferCount; vb++)
						if (model->block_vbuffer_used.BoolValue(vb))
							usedVbuffers |= quint64(1) << vb;
				}

				// Liquids emit geometry without a JSON render model
				BuilderState state = Builder::GetSection(buildBlockPos)->GetBuilderState(buildBlockPos);
				obj_block* block = Builder::blocks[state.blockId];
				if (state.waterlogged || (block && block->name == "water"))
					usedVbuffers |= quint64(1) << (e_block_depth_DEPTH2 * e_block_vbuffer_amount + e_block_vbuffer_WATER);
				
				if (block && block->name == "lava")
				{
					IntType slot = FindMap(ObjType(obj_minecraft_assets, global::mc_assets)->block_liquid_slot_map)->Value("lava");
					IntType depth = FindList(ObjType(obj_resource, global::mc_res)->block_sheet_ani_depth_list)->Value(slot);
					usedVbuffers |= quint64(1) << (depth * e_block_vbuffer_amount + e_block_vbuffer_ANIMATED);
				}

				updatedVbuffers[index] |= usedVbuffers;

				// Copy affected buffers and keep null buffers using the source
				for (IntType vb = 0; vb < bufferCount; vb++)
				{
					if (!(usedVbuffers & (quint64(1) << vb)) || mesh->block_vbuffer.Value(vb) != null_)
						continue;

					VertexBuffer* vbuf;
					if (source && source->block_vbuffer.Value(vb) != null_)
						vbuf = FindVertexBuffer(source->block_vbuffer.IntValue(vb))->Copy();
					else
						vbuf = new VertexBuffer;
					
					mesh->block_vbuffer[vb] = vbuf->id;
				}

				// Emit or remove triangles for the current block
				builder_generate(scope);

				// Keep resolved states for history and saved overrides
				if (mode == e_builder_mode_GENERATE)
				{
					state = Builder::GetSection(buildBlockPos)->GetBuilderState(buildBlockPos);
					addedBlocksChanged.append({ blockPos, state });
				}
			}

			// Reuse the center states already read and generated for this block
			const uint16_t updateBlockIds[] = {
				currentBlocks[currentBlocks.size() / 2].blockId,
				addedBlocksChanged.constLast().state.blockId
			};
			IntType curBlockId = 0;
			for (IntType updateBlockId : updateBlockIds)
			{
				if (!updateBlockId || updateBlockId == curBlockId)
					continue;

				curBlockId = updateBlockId;

				const StringType& update = ObjType(obj_block, global::block_objs.Value(updateBlockId))->build_update;
				if (update.IsEmpty())
					continue;

				if (std::find(blocksAdded.cbegin(), blocksAdded.cend(), blockPos) == blocksAdded.cend())
					continue;

				// Choose extra dependencies beyond the face neighbors already included
				const QVector<WorldVec>* offsets;
				if (update == "adjacent")
					offsets = &BLOCK_UPDATE_ADJACENT_OFFSETS;
				else if (update == "vertical")
					offsets = &BLOCK_UPDATE_VERTICAL_OFFSETS;
				else
					continue;

				for (const WorldVec& offset : *offsets)
				{
					WorldVec neighborPos = blockPos + offset;
					if (!bounds.Contains(neighborPos))
						continue;

					WorldVec offsetPos = neighborPos - allocMin;
					IntType key = (offsetPos.z * boundsSize.y + offsetPos.y) * boundsSize.x + offsetPos.x;
					if (blockPosKeys.contains(key))
						continue;

					BuilderState neighbor = BlockMeshesGetBlock(self.object, neighborPos.x, neighborPos.y, neighborPos.z, false);
					if (neighbor.blockId != updateBlockId)
						continue;

					blockPosKeys.insert(key);
					blockPosList.append(neighborPos);
				}
			}

			ds_map_destroy(thread->block_tl_map);
		}

		// Release the temporary sections after processing all blocks
		section.reset();
		Builder::sections.FreeData();
		Builder::offset = { 0, 0, 0 };

		builder->block_tl_types = null_;

		// Upload each changed buffer once and refresh the combined render order
		for (auto it = updatedVbuffers.constBegin(); it != updatedVbuffers.constEnd(); ++it)
		{
			IntType index = it.key();
			obj_block_mesh* source = ObjTypeOpt(obj_block_mesh, self->block_meshes.Value(index));
			obj_block_mesh* mesh = ObjType(obj_block_mesh, self->block_meshes_edit.Value(index));
			
			self->block_meshes_active[index] = false;
			mesh->block_vbuffer_render_order = ArrType();
			
			for (IntType d = 0; d < e_block_depth_amount; d++)
			{
				mesh->block_vbuffer_render_offsets[d] = mesh->block_vbuffer_render_order.Size();
				mesh->block_vbuffer_depth_active[d] = false;
				
				for (IntType vb = 0; vb < e_block_vbuffer_amount; vb++)
				{
					IntType slot = d * e_block_vbuffer_amount + vb;
					VertexBuffer* buffer = nullptr;

					if (mesh->block_vbuffer.Value(slot) != null_)
					{
						buffer = FindVertexBuffer(mesh->block_vbuffer.IntValue(slot));
						if (it.value() & (quint64(1) << slot))
							buffer->UpdateBuffers();
					}
					else if (source && source->block_vbuffer.Value(slot) != null_)
						buffer = FindVertexBuffer(source->block_vbuffer.IntValue(slot));
					
					mesh->block_vbuffer_active[slot] = buffer && buffer->numIndices > 0;
					if (!mesh->block_vbuffer_active.BoolValue(slot))
						continue;
					
					mesh->block_vbuffer_depth_active[d] = true;
					mesh->block_vbuffer_render_order.Append(slot);
					self->block_meshes_active[index] = true;
					
					if (d > e_block_depth_DEPTH0)
						self->block_meshes_transparent = true;
				}
			}

			mesh->block_vbuffer_render_offsets[e_block_depth_amount] = mesh->block_vbuffer_render_order.Size();
		}

		// Index existing palette entries before applying resolved states
		QHash<quint64, IntType> paletteIndices;
		for (IntType i = 0; i < self->blocks_added_palette.Size(); i++)
		{
			const ArrType& entry = self->blocks_added_palette.vec.Value(i).Arr();
			quint64 key = quint64(entry.IntValue(0)) | (quint64(entry.IntValue(1)) << 16) | (quint64(entry.BoolValue(2)) << 32);
			paletteIndices.insert(key, i);
		}

		// Save previous states and update block overrides
		ArrType prevBlocks;
		for (const BlockEdit& changedBlock : addedBlocksChanged)
		{
			const WorldVec& blockPos = changedBlock.pos;
			BuilderState original = BlockMeshesGetBlock(self.object, blockPos.x, blockPos.y, blockPos.z, false);
			BoolType selected = std::any_of(blockEdits.cbegin(), blockEdits.cend(), [&blockPos](const BlockEdit& edit) { return edit.pos == blockPos; });
			
			// Ignore unchanged neighbors and neighbors replaced by another block type
			if (!selected && (changedBlock.state.blockId != original.blockId ||
				(changedBlock.state.stateId == original.stateId && changedBlock.state.waterlogged == original.waterlogged)))
				continue;

			// Retain the original state for undo
			if (adding)
				prevBlocks.Append(ArrType::From({ (VecType)blockPos, (IntType)original.blockId, (IntType)original.stateId, original.waterlogged }));

			// Reuse or append the resolved palette entry
			IntType blockId = changedBlock.state.blockId;
			IntType stateId = changedBlock.state.stateId;
			BoolType waterlogged = changedBlock.state.waterlogged;
			quint64 key = quint64(blockId) | (quint64(stateId) << 16) | (quint64(waterlogged) << 32);
			auto found = paletteIndices.constFind(key);
			IntType paletteIndex;

			if (found == paletteIndices.constEnd())
			{
				paletteIndex = self->blocks_added_palette.Size();
				self->blocks_added_palette.Append(ArrType::From({ blockId, stateId, waterlogged }));
				paletteIndices.insert(key, paletteIndex);
			}
			else
				paletteIndex = found.value();

			// Replace the existing override or append a new one
			IntType addedIndex = BlockMeshesGetAddedIndex(self.object, blockPos);
			ArrType entry = ArrType::From({ (VecType)blockPos, paletteIndex });
			if (addedIndex < 0)
				self->blocks_added.Append(entry);
			else
				self->blocks_added[addedIndex] = entry;
		}

		// Retain referenced palette entries and remap block indices
		QVector<IntType> paletteRemap(self->blocks_added_palette.Size(), -1);
		ArrType compactPalette, compactBlocks;
		WorldVec blockMin = { 0, 0, 0 };
		WorldVec blockMax = { 0, 0, 0 };
		BoolType boundsSet = false;

		// Start visible bounds with the complete source scenery
		if (res)
		{
			boundsSet = true;
			blockMax = totalSize;
		}

		// Compact overrides and expand visible bounds around non-air blocks
		for (IntType i = 0; i < self->blocks_added.Size(); i++)
		{
			const ArrType& entry = self->blocks_added.vec.Value(i).Arr();
			IntType oldIndex = entry.IntValue(1);

			// Keep out-of-bounds edits for later world selection or repeat changes
			if (!self->blocks_added_palette.vec.Value(oldIndex).Arr().IntValue(0))
			{
				WorldVec blockPos = entry.Value(0).ToVec();

				if (!res || (blockPos.x >= 0 && blockPos.y >= 0 && blockPos.z >= 0 &&
					blockPos.x < totalSize.x && blockPos.y < totalSize.y && blockPos.z < totalSize.z))
				{
					// Drop air overrides when the source is already air
					if (!BlockMeshesGetBlock(self.object, blockPos.x, blockPos.y, blockPos.z, true).blockId)
						continue;
				}
			}

			IntType& newIndex = paletteRemap[oldIndex];
			if (newIndex < 0)
			{
				newIndex = compactPalette.Size();
				compactPalette.Append(self->blocks_added_palette.Value(oldIndex));
			}

			compactBlocks.Append(ArrType::From({ entry.Value(0), newIndex }));

			// Visible bounds include the source and non-air additions without allocation padding
			if (self->blocks_added_palette.vec.Value(oldIndex).Arr().IntValue(0))
			{
				WorldVec blockPos = entry.Value(0).ToVec();

				if (!boundsSet)
				{
					blockMin = blockPos;
					blockMax = blockPos + 1;
					boundsSet = true;
				}

				for (IntType a = X_; a <= Z_; a++)
				{
					blockMin[a] = qMin(blockMin[a], blockPos[a]);
					blockMax[a] = qMax(blockMax[a], blockPos[a] + 1);
				}
			}
		}

		// Save the compact palette, overrides and visible bounds
		self->blocks_added_palette = compactPalette;
		self->blocks_added = compactBlocks;

		self->block_meshes_min_pos = (VecType)blockMin;
		self->block_meshes_max_pos = (VecType)blockMax;

		tl_update_render_blocks_transparent(self);

		if (adding)
			return prevBlocks;

		return null_;
	}
}
