class_name LumenAudioService
extends Node

const CUES_PATH: String = "res://data/audio_cues.json"
const MIX_RATE: int = 22050

var cues: Dictionary[StringName, Dictionary] = {}
var active_players: Array[AudioStreamPlayer] = []


func _ready() -> void:
	cues = _load_cues()


func play_cue(cue_id: StringName) -> bool:
	if not cues.has(cue_id):
		return false
	var definition: Dictionary = cues[cue_id]
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	player.stream = _build_stream(definition)
	player.volume_db = float(definition.get("volume_db", -18.0))
	add_child(player)
	active_players.append(player)
	player.finished.connect(_on_player_finished.bind(player))
	player.play()
	return true


func stop_all_cues() -> void:
	for player: AudioStreamPlayer in active_players:
		if is_instance_valid(player):
			player.stop()
			player.queue_free()
	active_players.clear()


func _load_cues() -> Dictionary[StringName, Dictionary]:
	var file: FileAccess = FileAccess.open(CUES_PATH, FileAccess.READ)
	if file == null:
		push_error("Missing audio cue data: %s" % CUES_PATH)
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_error("Invalid audio cue data: %s" % CUES_PATH)
		return {}
	var result: Dictionary[StringName, Dictionary] = {}
	var raw_cues: Dictionary = (parsed as Dictionary).get("cues", {}) as Dictionary
	for raw_id: Variant in raw_cues:
		result[StringName(str(raw_id))] = (raw_cues[raw_id] as Dictionary).duplicate(true)
	return result


func _build_stream(definition: Dictionary) -> AudioStreamWAV:
	var duration: float = maxf(0.04, float(definition.get("duration_seconds", 0.12)))
	var frequency: float = maxf(40.0, float(definition.get("frequency", 440.0)))
	var sample_count: int = ceili(duration * float(MIX_RATE))
	var data: PackedByteArray = PackedByteArray()
	data.resize(sample_count * 2)
	for index: int in range(sample_count):
		var time: float = float(index) / float(MIX_RATE)
		var envelope: float = sin(PI * float(index) / float(maxi(1, sample_count - 1)))
		var waveform: float = sin(TAU * frequency * time) + sin(TAU * frequency * 2.01 * time) * 0.18
		var sample: int = int(clampf(waveform * envelope * 0.42, -1.0, 1.0) * 32767.0)
		data.encode_s16(index * 2, sample)
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	stream.data = data
	return stream


func _on_player_finished(player: AudioStreamPlayer) -> void:
	active_players.erase(player)
	player.queue_free()
