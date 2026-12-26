# Gerado por gerar_sprites.py / montar_sprites_fotos.py / reorganizar_tiras.py.
# Cada animacao e uma grade de quadros (cols por linha, no maximo 2048 px de largura).
extends RefCounted

const DATA := {
 "frame_size": [
  320,
  288
 ],
 "foot": [
  160,
  278
 ],
 "pedro": {
  "idle": {
   "file": "pedro_idle.png",
   "frames": 2,
   "fps": 3,
   "loop": true,
   "cols": 2
  },
  "walk": {
   "file": "pedro_walk.png",
   "frames": 6,
   "fps": 11,
   "loop": true,
   "cols": 6
  },
  "atk1": {
   "file": "pedro_atk1.png",
   "frames": 5,
   "fps": 16,
   "loop": false,
   "cols": 5
  },
  "atk2": {
   "file": "pedro_atk2.png",
   "frames": 5,
   "fps": 16,
   "loop": false,
   "cols": 5
  },
  "atk3": {
   "file": "pedro_atk3.png",
   "frames": 4,
   "fps": 16,
   "loop": false,
   "cols": 4
  },
  "jump": {
   "file": "pedro_jump.png",
   "frames": 2,
   "fps": 4,
   "loop": false,
   "cols": 2
  },
  "jumpkick": {
   "file": "pedro_jumpkick.png",
   "frames": 1,
   "fps": 1,
   "loop": false,
   "cols": 1
  },
  "flip": {
   "file": "pedro_flip.png",
   "frames": 8,
   "fps": 21,
   "loop": false,
   "cols": 6
  },
  "grab": {
   "file": "pedro_grab.png",
   "frames": 1,
   "fps": 1,
   "loop": true,
   "cols": 1
  },
  "knee": {
   "file": "pedro_knee.png",
   "frames": 3,
   "fps": 14,
   "loop": false,
   "cols": 3
  },
  "throw": {
   "file": "pedro_throw.png",
   "frames": 4,
   "fps": 12,
   "loop": false,
   "cols": 4
  },
  "special": {
   "file": "pedro_special.png",
   "frames": 4,
   "fps": 14,
   "loop": true,
   "cols": 4
  },
  "cast": {
   "file": "pedro_cast.png",
   "frames": 4,
   "fps": 12,
   "loop": false,
   "cols": 4
  },
  "rkick": {
   "file": "pedro_rkick.png",
   "frames": 4,
   "fps": 16,
   "loop": false,
   "cols": 4
  },
  "bkick": {
   "file": "pedro_bkick.png",
   "frames": 4,
   "fps": 16,
   "loop": false,
   "cols": 4
  },
  "upper": {
   "file": "pedro_upper.png",
   "frames": 4,
   "fps": 16,
   "loop": false,
   "cols": 4
  },
  "boom": {
   "file": "pedro_boom.png",
   "frames": 5,
   "fps": 14,
   "loop": false,
   "cols": 5
  },
  "stone": {
   "file": "pedro_stone.png",
   "frames": 6,
   "fps": 12,
   "loop": false,
   "cols": 6
  },
  "hurt": {
   "file": "pedro_hurt.png",
   "frames": 2,
   "fps": 10,
   "loop": false,
   "cols": 2
  },
  "fall": {
   "file": "pedro_fall.png",
   "frames": 2,
   "fps": 8,
   "loop": false,
   "cols": 2
  },
  "down": {
   "file": "pedro_down.png",
   "frames": 1,
   "fps": 1,
   "loop": true,
   "cols": 1
  },
  "getup": {
   "file": "pedro_getup.png",
   "frames": 2,
   "fps": 6,
   "loop": false,
   "cols": 2
  }
 },
 "bebada1": {
  "walk": {
   "file": "bebada1_walk.png",
   "frames": 8,
   "fps": 8,
   "loop": true,
   "cols": 6
  },
  "idle": {
   "file": "bebada1_idle.png",
   "frames": 4,
   "fps": 4,
   "loop": true,
   "cols": 4
  },
  "drink": {
   "file": "bebada1_drink.png",
   "frames": 4,
   "fps": 4,
   "loop": false,
   "cols": 4
  },
  "fall": {
   "file": "bebada1_fall.png",
   "frames": 2,
   "fps": 8,
   "loop": false,
   "cols": 2
  },
  "down": {
   "file": "bebada1_down.png",
   "frames": 1,
   "fps": 1,
   "loop": true,
   "cols": 1
  },
  "getup": {
   "file": "bebada1_getup.png",
   "frames": 2,
   "fps": 6,
   "loop": false,
   "cols": 2
  }
 },
 "doidao": {
  "ride": {
   "file": "doidao_ride.png",
   "frames": 4,
   "fps": 14,
   "loop": true,
   "cols": 4
  }
 },
 "doidao_pe": {
  "fall": {
   "file": "doidao_pe_fall.png",
   "frames": 2,
   "fps": 8,
   "loop": false,
   "cols": 2
  },
  "down": {
   "file": "doidao_pe_down.png",
   "frames": 1,
   "fps": 1,
   "loop": true,
   "cols": 1
  }
 },
 "bebada2": {
  "walk": {
   "file": "bebada2_walk.png",
   "frames": 8,
   "fps": 8,
   "loop": true,
   "cols": 6
  },
  "idle": {
   "file": "bebada2_idle.png",
   "frames": 4,
   "fps": 4,
   "loop": true,
   "cols": 4
  },
  "drink": {
   "file": "bebada2_drink.png",
   "frames": 4,
   "fps": 4,
   "loop": false,
   "cols": 4
  },
  "fall": {
   "file": "bebada2_fall.png",
   "frames": 2,
   "fps": 8,
   "loop": false,
   "cols": 2
  },
  "down": {
   "file": "bebada2_down.png",
   "frames": 1,
   "fps": 1,
   "loop": true,
   "cols": 1
  },
  "getup": {
   "file": "bebada2_getup.png",
   "frames": 2,
   "fps": 6,
   "loop": false,
   "cols": 2
  }
 },
 "capanga": {
  "idle": {
   "file": "capanga_idle.png",
   "frames": 4,
   "fps": 6,
   "loop": true,
   "cols": 4
  },
  "walk": {
   "file": "capanga_walk.png",
   "frames": 6,
   "fps": 10,
   "loop": true,
   "cols": 6
  },
  "atk1": {
   "file": "capanga_atk1.png",
   "frames": 3,
   "fps": 14,
   "loop": false,
   "cols": 3
  },
  "atk2": {
   "file": "capanga_atk2.png",
   "frames": 3,
   "fps": 14,
   "loop": false,
   "cols": 3
  },
  "atk3": {
   "file": "capanga_atk3.png",
   "frames": 4,
   "fps": 12,
   "loop": false,
   "cols": 4
  },
  "jump": {
   "file": "capanga_jump.png",
   "frames": 2,
   "fps": 4,
   "loop": false,
   "cols": 2
  },
  "jumpkick": {
   "file": "capanga_jumpkick.png",
   "frames": 1,
   "fps": 1,
   "loop": false,
   "cols": 1
  },
  "grab": {
   "file": "capanga_grab.png",
   "frames": 1,
   "fps": 1,
   "loop": true,
   "cols": 1
  },
  "knee": {
   "file": "capanga_knee.png",
   "frames": 3,
   "fps": 14,
   "loop": false,
   "cols": 3
  },
  "throw": {
   "file": "capanga_throw.png",
   "frames": 4,
   "fps": 12,
   "loop": false,
   "cols": 4
  },
  "hurt": {
   "file": "capanga_hurt.png",
   "frames": 2,
   "fps": 10,
   "loop": false,
   "cols": 2
  },
  "grabbed": {
   "file": "capanga_grabbed.png",
   "frames": 1,
   "fps": 1,
   "loop": true,
   "cols": 1
  },
  "fall": {
   "file": "capanga_fall.png",
   "frames": 2,
   "fps": 8,
   "loop": false,
   "cols": 2
  },
  "down": {
   "file": "capanga_down.png",
   "frames": 1,
   "fps": 1,
   "loop": true,
   "cols": 1
  },
  "getup": {
   "file": "capanga_getup.png",
   "frames": 2,
   "fps": 6,
   "loop": false,
   "cols": 2
  }
 },
 "fx": {
  "bola": {
   "file": "fx_bola.png",
   "frames": 4,
   "w": 128,
   "h": 96,
   "fps": 14,
   "cols": 4
  },
  "faisca": {
   "file": "fx_faisca.png",
   "frames": 3,
   "w": 96,
   "h": 96,
   "fps": 18,
   "cols": 3
  },
  "aura": {
   "file": "fx_aura.png",
   "frames": 4,
   "w": 320,
   "h": 200,
   "fps": 14,
   "cols": 4
  },
  "lascas": {
   "file": "fx_lascas.png",
   "frames": 4,
   "w": 200,
   "h": 170,
   "fps": 14,
   "cols": 4
  },
  "impacto": {
   "file": "fx_impacto.png",
   "frames": 7,
   "w": 300,
   "h": 300,
   "fps": 20,
   "cols": 6
  },
  "onda": {
   "file": "fx_onda.png",
   "frames": 4,
   "w": 180,
   "h": 180,
   "fps": 16,
   "cols": 4
  },
  "pedra": {
   "file": "fx_pedra.png",
   "frames": 8,
   "w": 64,
   "h": 64,
   "fps": 20,
   "cols": 8
  }
 },
 "hundalto": {
  "idle": {
   "file": "hundalto_idle.png",
   "frames": 2,
   "fps": 3,
   "loop": true,
   "cols": 2
  },
  "walk": {
   "file": "hundalto_walk.png",
   "frames": 13,
   "fps": 22,
   "loop": true,
   "cols": 6
  },
  "atk1": {
   "file": "hundalto_atk1.png",
   "frames": 5,
   "fps": 16,
   "loop": false,
   "cols": 5
  },
  "atk2": {
   "file": "hundalto_atk2.png",
   "frames": 5,
   "fps": 16,
   "loop": false,
   "cols": 5
  },
  "atk3": {
   "file": "hundalto_atk3.png",
   "frames": 4,
   "fps": 16,
   "loop": false,
   "cols": 4
  },
  "jump": {
   "file": "hundalto_jump.png",
   "frames": 2,
   "fps": 4,
   "loop": false,
   "cols": 2
  },
  "jumpkick": {
   "file": "hundalto_jumpkick.png",
   "frames": 1,
   "fps": 1,
   "loop": false,
   "cols": 1
  },
  "flip": {
   "file": "hundalto_flip.png",
   "frames": 8,
   "fps": 21,
   "loop": false,
   "cols": 6
  },
  "grab": {
   "file": "hundalto_grab.png",
   "frames": 1,
   "fps": 1,
   "loop": true,
   "cols": 1
  },
  "knee": {
   "file": "hundalto_knee.png",
   "frames": 3,
   "fps": 14,
   "loop": false,
   "cols": 3
  },
  "throw": {
   "file": "hundalto_throw.png",
   "frames": 4,
   "fps": 12,
   "loop": false,
   "cols": 4
  },
  "special": {
   "file": "hundalto_special.png",
   "frames": 4,
   "fps": 14,
   "loop": true,
   "cols": 4
  },
  "cast": {
   "file": "hundalto_cast.png",
   "frames": 4,
   "fps": 12,
   "loop": false,
   "cols": 4
  },
  "rkick": {
   "file": "hundalto_rkick.png",
   "frames": 4,
   "fps": 16,
   "loop": false,
   "cols": 4
  },
  "bkick": {
   "file": "hundalto_bkick.png",
   "frames": 4,
   "fps": 16,
   "loop": false,
   "cols": 4
  },
  "upper": {
   "file": "hundalto_upper.png",
   "frames": 4,
   "fps": 16,
   "loop": false,
   "cols": 4
  },
  "boom": {
   "file": "hundalto_boom.png",
   "frames": 5,
   "fps": 14,
   "loop": false,
   "cols": 5
  },
  "stone": {
   "file": "hundalto_stone.png",
   "frames": 6,
   "fps": 12,
   "loop": false,
   "cols": 6
  },
  "hurt": {
   "file": "hundalto_hurt.png",
   "frames": 2,
   "fps": 10,
   "loop": false,
   "cols": 2
  },
  "fall": {
   "file": "hundalto_fall.png",
   "frames": 2,
   "fps": 8,
   "loop": false,
   "cols": 2
  },
  "down": {
   "file": "hundalto_down.png",
   "frames": 1,
   "fps": 1,
   "loop": true,
   "cols": 1
  },
  "getup": {
   "file": "hundalto_getup.png",
   "frames": 2,
   "fps": 6,
   "loop": false,
   "cols": 2
  }
 }
}
