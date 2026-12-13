extends Node2D

@export_enum("Generator", "PowerPanel") var pemicu_listrik: String = "Generator"
@export var jeda_awal: float = 0.0     # Tunda sebelum mulai merambat (detik)
@export var jeda_rambat: float = 0.08  # Kecepatan rambat per petak (detik)

var pulse_tween: Tween
var is_powered: bool = false

func _ready() -> void:
	for child in get_children():
		if child is Sprite2D:
			child.modulate = Color(0.75, 0.78, 0.85, 1.0)
	
	if pemicu_listrik == "Generator":
		if Events.has_signal("generator_started"):
			Events.generator_started.connect(_nyalakan_kabel)
	elif pemicu_listrik == "PowerPanel":
		add_to_group("powered")
		if Events.has_signal("power_restored"):
			Events.power_restored.connect(_nyalakan_kabel)

func set_powered(active: bool) -> void:
	if active:
		_nyalakan_kabel()

func _nyalakan_kabel() -> void:
	if is_powered:
		return
	is_powered = true

	if jeda_awal > 0.0:
		await get_tree().create_timer(jeda_awal).timeout
		if not is_inside_tree():
			return
	
	for child in get_children():
		if child is Sprite2D:
			child.modulate = Color(1.4, 5.0, 6.0, 1.0)
			var seg_tween := create_tween()
			seg_tween.tween_property(child, "modulate", Color(0.8, 3.8, 5.0, 1.0), 0.15)
			await get_tree().create_timer(jeda_rambat).timeout
			if not is_inside_tree():
				return
	
	if pulse_tween:
		pulse_tween.kill()
	pulse_tween = create_tween().set_loops()
	pulse_tween.tween_property(self, "modulate", Color(1.2, 1.2, 1.2, 1.0), 0.8).set_trans(Tween.TRANS_SINE)
	pulse_tween.tween_property(self, "modulate", Color(0.85, 0.85, 0.85, 1.0), 0.8).set_trans(Tween.TRANS_SINE)
