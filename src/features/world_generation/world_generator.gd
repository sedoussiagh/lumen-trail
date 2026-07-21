class_name LumenWorldGenerator
extends RefCounted

const DeterministicRngScript = preload("res://src/features/world_generation/deterministic_rng.gd")
const RouteLayouts = preload("res://src/core/route_graph/route_layouts.gd")
const GENERATOR_VERSION: String = "mvp.2"
const CONTENT_VERSION: String = "mvp.2"
const BALANCE_VERSION: String = "mvp.1"
const ENTRY_ID: String = "chunk.forest_entry"
const SHADE_GATE_ID: String = "chunk.shade_gate"
const SANCTUARY_ID: String = "chunk.sanctuary_approach"

var chunk_catalog: Array[Dictionary]
var chunks_by_id: Dictionary[String, Dictionary] = {}


func _init(chunks: Array[Dictionary]) -> void:
	chunk_catalog = chunks.duplicate(true)
	for chunk: Dictionary in chunk_catalog:
		var chunk_id: String = str(chunk.get("id", ""))
		if not chunk_id.is_empty():
			chunks_by_id[chunk_id] = chunk


func generate(run_seed: int) -> Dictionary:
	var catalog_error: String = validate_catalog()
	if not catalog_error.is_empty():
		return _failure(run_seed, catalog_error)
	var stream_seed: int = _derive_stream_seed(run_seed, &"route_order")
	var rng: Variant = DeterministicRngScript.new(stream_seed)
	var plan_ids: Array[String] = [ENTRY_ID]
	for difficulty_band: int in range(1, 4):
		var band_ids: Array[String] = []
		for chunk: Dictionary in chunk_catalog:
			var chunk_id: String = str(chunk.get("id", ""))
			if chunk_id in [ENTRY_ID, SHADE_GATE_ID, SANCTUARY_ID]:
				continue
			if int(chunk.get("difficulty", 0)) == difficulty_band:
				band_ids.append(chunk_id)
		band_ids.sort()
		plan_ids.append_array(rng.shuffle_strings(band_ids))
	plan_ids.append(SHADE_GATE_ID)
	plan_ids.append(SANCTUARY_ID)
	var plan_error: String = validate_plan(plan_ids)
	if not plan_error.is_empty():
		return _failure(run_seed, plan_error)
	var shade_stream: Variant = DeterministicRngScript.new(_derive_stream_seed(run_seed, &"shade_lock"))
	var first_shade_branch: String = "left" if shade_stream.index(2) == 0 else "right"
	var shade_lock_branches: Array[String] = [first_shade_branch, "right" if first_shade_branch == "left" else "left"]
	return {
		"accepted": true,
		"seed": run_seed,
		"generator_version": GENERATOR_VERSION,
		"content_version": CONTENT_VERSION,
		"balance_version": BALANCE_VERSION,
		"chunk_ids": plan_ids,
		"shade_lock_branches": shade_lock_branches,
		"rejection_reason": "",
	}


func validate_catalog() -> String:
	if chunk_catalog.size() != 12:
		return "catalog_requires_exactly_12_chunks"
	if not chunks_by_id.has(ENTRY_ID) or not chunks_by_id.has(SHADE_GATE_ID) or not chunks_by_id.has(SANCTUARY_ID):
		return "catalog_missing_required_landmark"
	if chunks_by_id.size() != chunk_catalog.size():
		return "catalog_contains_duplicate_or_empty_id"
	var environment_ids: Dictionary[String, bool] = {}
	var layout_ids: Dictionary[String, bool] = {}
	for chunk: Dictionary in chunk_catalog:
		if str(chunk.get("entry_port", "")) != "south":
			return "chunk_entry_port_incompatible"
		if not bool(chunk.get("has_safe_route", false)):
			return "chunk_without_safe_route"
		var layout_id: String = str(chunk.get("layout_id", ""))
		if not RouteLayouts.is_valid(layout_id):
			return "chunk_invalid_layout_id"
		layout_ids[layout_id] = true
		var environment_id: String = str(chunk.get("environment_id", ""))
		if environment_id.begins_with("environment."):
			environment_ids[environment_id] = true
	if environment_ids.size() != 4:
		return "catalog_requires_exactly_four_environment_interactions"
	if layout_ids.size() != RouteLayouts.LAYOUT_IDS.size():
		return "catalog_requires_six_tactical_layouts"
	return ""


func validate_plan(plan_ids: Array[String]) -> String:
	if plan_ids.size() != 12:
		return "plan_requires_exactly_12_chunks"
	if plan_ids[0] != ENTRY_ID or plan_ids[-2] != SHADE_GATE_ID or plan_ids[-1] != SANCTUARY_ID:
		return "plan_landmark_order_invalid"
	var unique_ids: Dictionary[String, bool] = {}
	for chunk_index: int in range(plan_ids.size()):
		var chunk_id: String = plan_ids[chunk_index]
		if not chunks_by_id.has(chunk_id):
			return "plan_references_unknown_chunk"
		if unique_ids.has(chunk_id):
			return "plan_reuses_chunk"
		unique_ids[chunk_id] = true
		var chunk: Dictionary = chunks_by_id[chunk_id]
		if chunk_index == 0 and not bool(chunk.get("safe_start", false)):
			return "plan_start_not_safe"
		if chunk_index < plan_ids.size() - 1:
			var raw_ports: Variant = chunk.get("exit_ports", [])
			if not raw_ports is Array or not (raw_ports as Array).has("north"):
				return "plan_disconnected_exit"
	return ""


func _derive_stream_seed(run_seed: int, stream_id: StringName) -> int:
	var stream_hash: int = 2166136261
	for byte_value: int in String(stream_id).to_utf8_buffer():
		stream_hash = ((stream_hash ^ byte_value) * 16777619) & 0xFFFFFFFF
	return (run_seed ^ stream_hash ^ 0x9E3779B9) & 0xFFFFFFFF


func _failure(run_seed: int, reason: String) -> Dictionary:
	return {
		"accepted": false,
		"seed": run_seed,
		"generator_version": GENERATOR_VERSION,
		"content_version": CONTENT_VERSION,
		"balance_version": BALANCE_VERSION,
		"chunk_ids": [],
		"rejection_reason": reason,
	}
