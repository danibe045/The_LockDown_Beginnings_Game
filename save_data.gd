class_name SaveData
# Menyimpan progres chapter tertinggi yang pernah dicapai pemain.
# File: user://save.cfg  (di Windows: %APPDATA%\Godot\app_userdata\<nama project>\)
#
# Dipanggil dari tiap chapter saat dimulai:  SaveData.reach_chapter(2)
# Menu utama memakai get_chapter() untuk menampilkan tombol "Lanjutkan".

const PATH := "user://save.cfg"

# Scene awal tiap chapter. Tambahkan baris baru di sini saat ada Chapter 4+.
const CHAPTER_SCENES := {
	1: "res://lab.tscn",
	2: "res://Chapter2.tscn",
	3: "res://Chapter3.tscn",
}

# Scene yang harus dimuat LoadingScreen (kosong = mulai dari Chapter 1).
static var pending_scene := ""

# Chapter tertinggi yang pernah dicapai (0 = belum ada progres tersimpan).
static func get_chapter() -> int:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return 0
	return clampi(int(cfg.get_value("progress", "chapter", 0)), 0, CHAPTER_SCENES.size())

static func scene_for(chapter: int) -> String:
	return CHAPTER_SCENES.get(chapter, CHAPTER_SCENES[1])

# Catat bahwa pemain mencapai chapter ini. Tidak pernah menurunkan progres.
static func reach_chapter(chapter: int) -> void:
	if chapter <= get_chapter():
		return
	var cfg := ConfigFile.new()
	cfg.load(PATH)   # pertahankan isi lain kalau file sudah ada
	cfg.set_value("progress", "chapter", chapter)
	cfg.save(PATH)

static func clear() -> void:
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
