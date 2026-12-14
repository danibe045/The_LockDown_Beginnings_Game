extends Control

const DEFAULT_SCENE = "res://lab.tscn"
var target_scene: String = SaveData.pending_scene if SaveData.pending_scene != "" else DEFAULT_SCENE
const MIN_TIME = 2.0  # detik, supaya loading tidak cuma berkedip

@onready var progress_bar: ProgressBar = $ProgressBar
@onready var percent_label: Label = $PercentLabel

var elapsed := 0.0
var shown := 0.0

func _ready():
	progress_bar.value = 0
	ResourceLoader.load_threaded_request(target_scene)

func _process(delta):
	elapsed += delta
	var progress = []
	var status = ResourceLoader.load_threaded_get_status(target_scene, progress)

	match status:
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			shown = max(shown, progress[0] * 100.0)
		ResourceLoader.THREAD_LOAD_LOADED:
			shown = 100.0
		ResourceLoader.THREAD_LOAD_FAILED:
			push_error("Gagal memuat scene")
			set_process(false)
			return

	var target = min(shown, (elapsed / MIN_TIME) * 100.0)
	progress_bar.value = move_toward(progress_bar.value, target, 120.0 * delta)
	percent_label.text = str(int(progress_bar.value)) + "%"

	if progress_bar.value >= 100.0 and status == ResourceLoader.THREAD_LOAD_LOADED:
		set_process(false)
		SaveData.pending_scene = ""
		get_tree().change_scene_to_packed(ResourceLoader.load_threaded_get(target_scene))
