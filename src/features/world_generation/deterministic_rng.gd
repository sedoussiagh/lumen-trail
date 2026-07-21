class_name LumenDeterministicRng
extends RefCounted

const UINT32_MASK: int = 0xFFFFFFFF
const MULTIPLIER: int = 1664525
const INCREMENT: int = 1013904223

var state: int


func _init(seed: int) -> void:
	state = seed & UINT32_MASK
	if state == 0:
		state = 0x6D2B79F5


func next_u32() -> int:
	state = (state * MULTIPLIER + INCREMENT) & UINT32_MASK
	return state


func index(item_count: int) -> int:
	if item_count <= 0:
		return 0
	return next_u32() % item_count


func shuffle_strings(values: Array[String]) -> Array[String]:
	var shuffled: Array[String] = values.duplicate()
	for current_index: int in range(shuffled.size() - 1, 0, -1):
		var swap_index: int = index(current_index + 1)
		var temporary: String = shuffled[current_index]
		shuffled[current_index] = shuffled[swap_index]
		shuffled[swap_index] = temporary
	return shuffled
