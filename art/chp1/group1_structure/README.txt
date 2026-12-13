THE LOCKDOWN BEGINNING - Aset Kelompok 1 (Struktur Tilemap)
Semua PNG RGBA, tile 32x32 kecuali disebut lain. Palet diambil dari aset chp1 yang sudah ada.
Taruh di folder yang sama dengan lab_tiles / extras_ch1 kalau mau, atau biarkan terpisah.

== tiles/ : WALL CAP (band tepi sama persis dengan wall_cap_edge_* asli) ==
wall_cap_edge_bottom            tepi bawah (dinding sisi selatan)
wall_cap_corner_bottom_left/right   sudut luar bawah
wall_cap_inner_top_left/top_right/bottom_left/bottom_right
                                sudut dalam (cekungan). Nama = posisi sudut tile yang kena band
wall_cap_end_top/bottom/left/right  ujung dinding sekat 1 tile (band 3 sisi)
wall_cap_top_edge_left/right    wall_cap_top (lip di atas wall_face) + band samping

Catatan: "wall_bottom_face" tidak dibuat. Dari sudut pandang 3/4, sisi selatan dinding
tidak terlihat (hanya cap-nya), jadi wall_cap_edge_bottom + corner_bottom sudah cukup.
Aturan band: band atas/bawah selalu menang atas band kiri/kanan (sama seperti corner asli).

== tiles/ : LANTAI ==
floor_grate_1, floor_grate_2             lantai jeruji (2 variasi)
floor_grate_shadow_left/right/top/top_left/top_right
floor_plate_1, floor_plate_2             lantai pelat baja berpaku (turunan floor_1/2)
floor_plate_shadow_left/right/top/top_left/top_right
   (semua bayangan diturunkan dari rasio floor_shadow_* asli, jadi gelapnya sama)
Lantai teal: pakai corridor_tiles/floor_c_blue_soft atau floor_c_blue_strong.

== tiles/ : HAZARD ==
hazard_stripe_floor              garis diagonal kuning-hitam penuh (seamless)
hazard_edge_left/right/top/bottom        pelat baja + pita hazard 8px di tepi
hazard_edge_corner_top_left/top_right/bottom_left/bottom_right
wall_face_hazard                 wall_face dengan pita hazard di bagian bawah
wall_face_warning                wall_face dengan rambu segitiga "!"
decal_warning_16 (16x16)         rambu "!" transparan untuk ditempel di panel

== doors/ ==
door_side_locked / unlocked / opening_1 / opening_2 / open
   Pintu geser tampak atas untuk dinding VERTIKAL (32x32). Susun 2 tile ke bawah
   kalau lorongnya 2 tile. Bagian celah menampilkan lantai (floor_1 digelapkan).
glass_partition_side             partisi kaca vertikal, semi transparan (32x32)
blast_door_3x3_locked / closed_unlocked / opening_1 / opening_2 / open   (96x96)
   Gambar di atas baris cap + wall_face (bawah sill sejajar dasar wall_face).
   Lampu indikator: merah=locked, hijau=unlocked/open, kuning=bergerak.

== preview/ ==
contact_*.png  : sheet semua aset (diperbesar)
test_minimap.png : mini-map uji rakit (sudut dalam, ujung sekat, pintu samping, blast door, hazard)
