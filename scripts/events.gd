extends Node

# UI & Inventaris
signal objective_changed(text: String)
signal dialog_requested(speaker: String, lines: Array)
signal item_acquired(item_name: String, icon: Texture2D)

# Alur Gudang & Maintenance
signal maintenance_door_opened
signal wrench_collected
signal fuse_collected
signal fuse_installed

# Alur Generator & Kelistrikan
signal valve_turned
signal generator_started
signal power_restored

# Alur Kontrol Utama & Pintu Keluar
signal server_activated
signal door_unlocked
