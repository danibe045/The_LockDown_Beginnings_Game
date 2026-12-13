extends Node

const SFX := {
	"click": "res://audio/sfx/click.wav",
	"door": "res://audio/sfx/pintu.wav",
}
const MUSIC := {
	"menu": "res://audio/music/menu1.ogg",
	"lab": "res://audio/music/lab.ogg",
}
const SFX_POOL_SIZE := 8

var music_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var music_tween: Tween

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS  # tetap berbunyi saat game di-pause

	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)

	for i in SFX_POOL_SIZE:
		var p = AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		sfx_players.append(p)

func play_sfx(key: String):
	var path: String = SFX.get(key, "")
	if path == "" or not ResourceLoader.exists(path):
		return
	for p in sfx_players:
		if not p.playing:
			p.stream = load(path)
			p.play()
			return

func play_music(key: String, fade: float = 1.0):
	var path: String = MUSIC.get(key, "")
	if path == "" or not ResourceLoader.exists(path):
		return
	var stream = load(path)
	if music_player.playing and music_player.stream == stream:
		return  # sudah diputar

	if music_tween:
		music_tween.kill()
	music_tween = create_tween()
	if music_player.playing:
		music_tween.tween_property(music_player, "volume_db", -40.0, fade * 0.5)
	music_tween.tween_callback(func():
		music_player.stream = stream
		music_player.volume_db = -40.0
		music_player.play())
	music_tween.tween_property(music_player, "volume_db", 0.0, fade)

func hook_button(b: BaseButton):
	b.pressed.connect(func(): play_sfx("click"))
	
func stop_music(fade: float = 1.0):
	if music_tween:
		music_tween.kill()
	music_tween = create_tween()
	music_tween.tween_property(music_player, "volume_db", -40.0, fade)
	music_tween.tween_callback(music_player.stop)
