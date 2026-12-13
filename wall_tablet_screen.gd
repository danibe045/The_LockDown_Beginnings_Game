extends Node2D

@export var judul_layar: String = "TABLET DINDING"
@export_multiline var isi_pesan: Array[String] = [
	"CATATAN LAB: SISTEM KEAMANAN AIRLOCK TERKUNCI OTOMATIS.",
	"AKTIFKAN SERVER UTAMA, LALU GUNAKAN ACCESS DISK DAN KODE PIN [1247] DI TERMINAL."
]
@export var butuh_listrik: bool = true

var is_powered: bool = false

@onready var sprite: CanvasItem = get_node_or_null("Sprite2D") if has_node("Sprite2D") else get_node_or_null("AnimatedSprite2D")

func _ready() -> void:
	if has_node("Interactable"):
		$Interactable.interacted.connect(interact)

	if butuh_listrik:
		add_to_group("powered")
		set_powered(GameState.power_on)
		if Events.has_signal("power_restored"):
			Events.power_restored.connect(func(): set_powered(true))
	else:
		set_powered(true)

func set_powered(on: bool) -> void:
	is_powered = on
	if sprite:
		sprite.modulate = Color(1.0, 1.0, 1.0, 1.0) if on else Color(0.55, 0.58, 0.65, 1.0)
	if sprite is AnimatedSprite2D:
		var anim_name := "on" if on else "off"
		if sprite.sprite_frames and sprite.sprite_frames.has_animation(anim_name):
			sprite.play(anim_name)

func interact(_player: Node = null) -> void:
	if not is_powered:
		if Events.has_signal("dialog_requested"):
			Events.dialog_requested.emit("SISTEM", ["LAYAR TABLET MATI. PULIHKAN DAYA LISTRIK LAB TERLEBIH DAHULU."])
		return
	
	if Events.has_signal("dialog_requested"):
		var pin_berwarna := "[color=#4dffbe]" + GameState.airlock_pin + "[/color]"
		var pesan_tampil: Array[String] = []
		for baris in isi_pesan:
			pesan_tampil.append(baris.replace("1247", pin_berwarna))
		Events.dialog_requested.emit(judul_layar, pesan_tampil)
