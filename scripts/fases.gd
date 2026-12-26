extends RefCounted
## Dados de cada fase. Para criar uma fase nova: gere o cenario (pasta assets/cenario/<pasta>/)
## e acrescente um bloco aqui. As camadas sao [arquivo, velocidade do parallax, y, vento (autoscroll)].

const FrenteLisboa = preload("res://scripts/frente_dados.gd")


static func lista() -> Array:
	return [
		{
			"nome": "LISBOA",
			"pasta": "",
			"fundo": [
				["1_ceu.png", 0.1, 1080.0 - 2048.0, 0.0],
				["1b_nuvens_longe.png", 0.15, -750.0, -9.0],
				["1c_nuvens_perto.png", 0.25, -640.0, -20.0],
				["GAIVOTAS"],
				["2_colina_fundo.png", 0.3, 0.0, 0.0],
				["2b_predios_longe.png", 0.5, 0.0, 0.0],
				["2c_predios_meio.png", 0.75, 0.0, 0.0],
			],
			"frente": FrenteLisboa.CAMADAS,
			"veiculos": {"camada": "5c_frente_pista.png", "faixas": FrenteLisboa.PISTA_FAIXAS,
				"imagens": ["car_vermelho.png", "car_amarelo.png", "car_azul.png", "car_vermelho.png"],
				"vel": [170.0, 260.0], "offset": Vector2(-115, -105)},
			"postes": true,
			"ondas": [{"at": 500.0, "count": 2}, {"at": 1900.0, "count": 3},
				{"at": 3400.0, "count": 4}, {"at": 5000.0, "count": 5}],
			"objetos": [
				[880.0, "caixote", 845.0], [1350.0, "lixo", 835.0], [2250.0, "caixote", 960.0],
				[2850.0, "lixo", 840.0], [3150.0, "caixote", 870.0], [4100.0, "caixote", 1000.0],
				[4550.0, "lixo", 835.0], [5450.0, "caixote", 860.0], [5800.0, "lixo", 840.0],
			],
			"fim": 6400.0,
			"chuva_na_onda": -1,          # -1 = nao chove
			"bebadas": true,
		},
		{
			# fase bonus: cena propria (scripts/bonus.gd)
			"nome": "BÔNUS",
			"cena": "res://scenes/bonus.tscn",
		},
		{
			"nome": "PORTO",
			"pasta": "porto/",
			"fundo": [
				["1_ceu.png", 0.1, 1080.0 - 2048.0, 0.0],
				["../1b_nuvens_longe.png", 0.15, -750.0, -9.0],
				["../1c_nuvens_perto.png", 0.25, -640.0, -20.0],
				["GAIVOTAS"],
				["2_colina_fundo.png", 0.3, -200.0, 0.0],     # Clerigos e Se aparecem por cima do casario
				["2b_ponte.png", 0.45, -260.0, 0.0],          # ponte D. Luis I
				["2c_predios_meio.png", 0.75, 0.0, 0.0],
			],
			"frente": [["5a_frente_cais.png", 0, 1.1], ["5b_frente_rio.png", 260, 1.25], ["5c_frente_agua.png", 640, 1.45]],
			"veiculos": {"camada": "5b_frente_rio.png", "faixas": [470, 640],
				"imagens": ["barco1.png", "barco2.png", "barco3.png"],
				"vel": [40.0, 80.0], "offset": Vector2(-378, -472)},
			"postes": true,
			"ondas": [{"at": 500.0, "count": 3}, {"at": 1900.0, "count": 4},
				{"at": 3400.0, "count": 5}, {"at": 5000.0, "count": 6}],
			"objetos": [
				[800.0, "caixote", 850.0], [1500.0, "caixote", 990.0], [2300.0, "lixo", 838.0],
				[2900.0, "caixote", 880.0], [3900.0, "caixote", 960.0], [4400.0, "lixo", 838.0],
				[5300.0, "caixote", 870.0], [5900.0, "caixote", 1000.0],
			],
			"fim": 6400.0,
			"chuva_na_onda": 1,           # comeca a chover quando a 2a onda chega
			"bebadas": true,
		},
	]
