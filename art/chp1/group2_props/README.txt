THE LOCKDOWN BEGINNING - Aset Kelompok 2 (Furniture dan Prop Ruangan)
PNG RGBA, latar transparan, tile 32 px. Palet dari prop chp1 yang sudah ada (outline 101220, baja, layar biru).

== furniture/ ==
Meja modular (disusun per tile):
  desk_front_mid_on/off                run depan, 1 monitor, bisa disambung kiri-kanan tanpa sambungan
  desk_corner_right_on/off             ujung run depan yang belok ke BAWAH di sisi kanan tile
  desk_corner_left_on/off              versi cermin (belok ke bawah di sisi kiri)
  desk_side_right / desk_side_left     run vertikal polos (meja di sisi kanan / kiri tile, ada keyboard)
  desk_side_right/left_monitor_on/off  run vertikal dengan monitor tampak samping
  desk_side_right/left_end             ujung bawah run vertikal (ada muka depan meja)
  desk_divider_v / _top / _end         sekat kubikel vertikal (tengah, ujung atas, ujung bawah)
  chair_office_right / _left           kursi tampak samping, MENGHADAP kanan / kiri
Susunan L: [desk_front_mid][desk_corner_right] di baris atas, lalu desk_side_right_monitor_on,
desk_side_right_end ke bawah. Kursi chair_office_right di kolom sebelah kirinya (geser +6..8 px agar rapat).
Lainnya: desk_drawers (meja laci), office_printer_on/off (taruh di atas desk_drawers, geser y -17).

== machines/ ==
generator_off / on_1 / on_2          64x64, on_1 dan on_2 untuk animasi asap/lampu berkedip
workbench_tools                      64x32, meja kerja dengan catok, bor, kotak perkakas merah
water_dispenser                      32x64
scanner_gate_idle / alert / scanning 32x64 (bagian tengah transparan agar pemain bisa lewat)
kiosk_console_long_on/off            64x32, konsol panjang
kiosk_machine_on/off                 32x64, mesin kiosk berdiri

== wall_props/ ==
fuse_box_closed / open_missing / open_full   puzzle sekring: open_missing = 1 slot kosong + lampu merah, open_full = lengkap + lampu hijau
wall_cables_hang_1 / 2               kabel gantung (tempel di bawah tepi atas dinding)
wall_tablet_screen_on / off          layar tablet dinding
wall_alarm_siren_off / on_1 / on_2   sirene merah 16x16 (animasi 2 frame)
glow_red_96                          overlay cahaya merah 96x96 (semi transparan, taruh di atas sirene)
pegboard_tools                       papan perkakas gantung (wrench, palu, tang, obeng)

== preview/ ==
contact_*.png dan test_room.png (ruangan uji yang memakai aset kelompok 1 + 2 + aset lama)
