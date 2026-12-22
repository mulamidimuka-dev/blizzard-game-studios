extends Node
## Autoload "Sfx" : effets sonores + musique.

var _pool: Array = []
var _idx: int = 0
var _streams: Dictionary = {}
var _music: AudioStreamPlayer
var _music_name: String = ""
var enabled: bool = true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 14:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	_music = AudioStreamPlayer.new()
	_music.volume_db = -80.0
	add_child(_music)


func play(sfx_name: String, vol_db: float = 0.0, pitch: float = 1.0) -> void:
	if not enabled:
		return
	var s = _stream(sfx_name)
	if s == null:
		return
	var p: AudioStreamPlayer = _pool[_idx]
	_idx = (_idx + 1) % _pool.size()
	p.stream = s
	p.volume_db = vol_db
	p.pitch_scale = pitch
	p.play()


func play_rand(names: Array, vol_db: float = 0.0, pitch_var: float = 0.08) -> void:
	if names.is_empty():
		return
	play(names[randi() % names.size()], vol_db, 1.0 + randf_range(-pitch_var, pitch_var))


func _stream(sfx_name: String):
	if _streams.has(sfx_name):
		return _streams[sfx_name]
	var path := "res://assets/audio/sfx/%s.wav" % sfx_name
	var s = null
	if ResourceLoader.exists(path):
		s = load(path)
	_streams[sfx_name] = s
	return s


func play_music(music_name: String, vol_db: float = -9.0) -> void:
	if music_name == _music_name:
		return
	_music_name = music_name
	var path := "res://assets/audio/music/%s.mp3" % music_name
	if not ResourceLoader.exists(path):
		return
	var st = load(path)
	if st is AudioStreamMP3:
		st.loop = true
	_music.stream = st
	_music.volume_db = -60.0
	_music.play()
	var tw := create_tween()
	tw.tween_property(_music, "volume_db", vol_db, 1.8)


func stop_music() -> void:
	_music_name = ""
	_music.stop()
