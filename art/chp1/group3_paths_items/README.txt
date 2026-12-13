THE LOCKDOWN BEGINNING - Aset Kelompok 3 (Kabel, Pipa, Ventilasi, Item)
PNG RGBA 32x32, latar transparan. Gaya mengikuti lab_props/cable_floor.png dan story_objects/flashdisk_*.

== cables/ : kabel lantai modular (tersambung mulus antar tile) ==
Nama diikuti tanda arah: n=atas, e=kanan, s=bawah, w=kiri (arah yang tersambung ke tile tetangga).
  cable_floor_straight_h / straight_v
  cable_floor_corner_ne / nw / se / sw       siku (mis. corner_ne = tersambung ke atas dan kanan)
  cable_floor_t_nes / nsw / esw / new        pertigaan (t_nes = atas, kanan, bawah)
  cable_floor_cross                          perempatan
  cable_floor_end_n / e / s / w              ujung berplug. end_w = kabel datang dari kiri, plug menghadap kanan
Setiap potongan ada 3 versi:
  (tanpa akhiran)  mati
  _on_1 / _on_2    menyala biru, denyut cahaya berjalan sepanjang kabel. Ganti bergantian
                   _on_1 <-> _on_2 (misal 4-6 kali per detik) untuk animasi aliran listrik.
Glow di sekitar kabel semi transparan; tidak menutupi lantai di bawahnya.

== pipes/ : pipa konduit ==
  pipe_conduit_straight_h / straight_v / corner_ne / nw / se / sw        pipa baja di lantai
  pipe_conduit_dark_*                                                    versi hitam (set yang sama)
  pipe_wall_v, pipe_wall_v_dark, pipe_wall_valve                          pipa vertikal untuk ditempel di wall_face (valve roda merah)
Pipa lantai sambung seperti kabel (arah di nama). Cincin sambungan tiap 16 px.

== vents/ : ventilasi lantai (jalur merangkak) ==
  floor_vent_closed   penutup berbaut, strip kuning di tepi atas
  floor_vent_open     lubang gelap dengan anak tangga
  floor_vent_cover    penutup yang tergeletak (taruh di sebelah ventilasi yang terbuka)
Sudut tile transparan, jadi bisa ditaruh di atas lantai biasa, grate, maupun plate.

== items/ : ikon inventaris dan pickup ==
  fuse_icon, wrench_icon, keycard_icon          ikon vertikal 32x32 (ukuran sama dengan flashdisk_icon)
  *_pickup_1 / *_pickup_2                       item tergeletak di lantai dengan halo cyan, 2 frame denyut
                                                (sama dengan flashdisk_on_desk_1/2)

== preview/ ==
contact_*.png dan test_cables_pipes_vents.png (kiri = kabel mati, kanan = kabel menyala, plus pipa, ventilasi, item)
