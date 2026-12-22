# Horario de cada vecino.
# Cada fila es [hora, mapa, x, y]: desde esa hora el vecino camina hasta ese lugar.
# Si el mapa es "casa", el vecino se va a dormir y ya no se ve.

const RUTINAS = {
	"hana": [
		[6.0, "pueblo", 452, 292], [8.0, "pueblo", 224, 476], [10.0, "pueblo", 330, 560],
		[13.0, "hana_cocina", 120, 120], [15.0, "pueblo", 300, 606], [17.5, "casa_hana", 200, 112], [21.0, "casa"],
	],
	"tanaka": [
		[7.5, "pueblo", 262, 272], [12.0, "pueblo", 180, 552], [15.0, "pueblo", 262, 272],
		[19.0, "pueblo", 520, 300], [21.0, "casa_tanaka", 110, 118], [23.0, "casa"],
	],
	"daisuke": [
		[5.5, "pueblo", 668, 410], [11.0, "pueblo", 250, 552], [15.0, "pueblo", 668, 410],
		[19.5, "pueblo", 300, 610], [21.5, "casa_daisuke", 100, 120], [23.5, "casa"],
	],
	"yuki": [
		[7.5, "pueblo", 392, 566], [17.0, "colina", 320, 172], [18.0, "casa_yuki", 190, 110], [22.0, "casa"],
	],
	"mori": [
		[7.0, "pueblo", 226, 566], [9.0, "oficina", 160, 76], [12.0, "municipio", 150, 58], [17.0, "pueblo", 226, 566],
		[18.5, "colina", 236, 112], [19.5, "casa_mori", 112, 112], [23.0, "casa"],
	],
	"emi": [
		[7.5, "pueblo", 184, 752], [15.5, "sala_infantil", 150, 100], [18.0, "pueblo", 360, 616],
		[20.0, "casa_emi", 64, 104], [23.0, "casa"],
	],
	"ryou": [
		[0.5, "casa"], [10.0, "pueblo", 520, 124], [14.0, "pueblo", 700, 472], [19.0, "konbini", 150, 140],
		[21.0, "pueblo", 296, 612], [23.0, "aoba", 160, 112],
	],
	"rei": [
		[10.0, "konbini", 196, 84], [19.0, "pueblo", 530, 330], [21.0, "aoba", 90, 112], [23.0, "casa"],
	],
	"shiori": [
		[8.5, "biblioteca", 210, 60], [19.0, "pueblo", 470, 826], [20.0, "aoba", 220, 120], [22.5, "casa"],
	],
	"minori": [
		[5.5, "granja", 276, 260], [11.5, "ishida_cocina", 110, 130], [13.0, "granja", 174, 294],
		[17.0, "granja", 304, 168], [18.5, "ishida_cocina", 60, 124], [20.0, "casa_ishida", 118, 128], [22.0, "casa"],
	],
	"ishida": [
		[5.0, "establo", 124, 132], [8.0, "granja", 380, 204], [12.0, "casa_ishida", 202, 128],
		[13.0, "granja", 418, 296], [18.0, "casa_ishida", 202, 128], [21.0, "casa"],
	],
}

# los fines de semana (sabado y domingo) algunos descansan
const RUTINAS_FINDE = {
	"daisuke": [
		[5.5, "pueblo", 668, 410], [9.0, "montana", 176, 404], [13.0, "montana", 420, 372], [15.0, "pueblo", 668, 410],
		[19.5, "pueblo", 300, 610], [21.5, "casa_daisuke", 100, 120], [23.5, "casa"],
	],
	"yuki": [
		[7.5, "pueblo", 392, 566], [10.0, "montana", 560, 362], [13.0, "montana", 366, 240], [15.0, "pueblo", 392, 566],
		[17.0, "colina", 320, 172], [18.0, "casa_yuki", 190, 110], [22.0, "casa"],
	],
	"tanaka": [
		[8.0, "pueblo", 300, 600], [12.0, "colina", 450, 176], [15.0, "casa_tanaka", 110, 118],
		[18.0, "pueblo", 520, 300], [21.0, "casa_tanaka", 110, 118], [23.0, "casa"],
	],
	"rei": [
		[11.0, "pueblo", 520, 124], [14.0, "colina", 236, 112], [17.0, "pueblo", 392, 608],
		[20.0, "aoba", 90, 112], [23.0, "casa"],
	],
	"emi": [
		[9.0, "casa_emi", 64, 104], [11.0, "colina", 320, 172], [14.0, "pueblo", 300, 606],
		[18.0, "casa_emi", 64, 104], [23.0, "casa"],
	],
	"mori": [
		[8.0, "pueblo", 226, 566], [10.0, "casa_mori", 112, 112], [14.0, "colina", 236, 112],
		[17.0, "casa_mori", 112, 112], [23.0, "casa"],
	],
	"minori": [
		[6.0, "granja", 276, 260], [10.0, "pueblo", 392, 608], [13.0, "granja", 174, 294],
		[19.0, "casa_ishida", 118, 128], [22.0, "casa"],
	],
}

# despues del final la escuela vuelve a abrir
const RUTINAS_POST = {
	"emi": [
		[7.5, "escuela", 160, 62], [15.5, "sala_infantil", 150, 100], [18.0, "pueblo", 360, 616],
		[20.0, "casa_emi", 64, 104], [23.0, "casa"],
	],
}

# donde vive cada uno: [mapa, x e y donde duerme, x e y de la sala]
const HOGARES = {
	"hana": ["casa_hana", 60, 140, 200, 112],
	"tanaka": ["casa_tanaka", 40, 120, 110, 118],
	"daisuke": ["casa_daisuke", 280, 120, 100, 120],
	"yuki": ["casa_yuki", 60, 110, 190, 110],
	"mori": ["casa_mori", 240, 110, 112, 112],
	"emi": ["casa_emi", 280, 110, 64, 104],
	"ryou": ["aoba", 270, 60, 160, 112],
	"rei": ["aoba", 252, 60, 90, 112],
	"shiori": ["aoba", 292, 60, 220, 120],
	"minori": ["casa_ishida", 60, 120, 118, 128],
	"ishida": ["casa_ishida", 60, 120, 202, 128],
}

# donde se para cada vecino en la plaza durante un festival
const PLAZA_FESTIVAL = [[270, 590], [300, 580], [330, 590], [285, 615], [315, 615], [260, 612], [345, 612], [300, 632], [242, 592], [362, 610], [250, 632]]

# puertas de cada mapa hacia los mapas vecinos
const PUERTAS = {
	"pueblo": {"granja": [790, 288], "colina": [792, 624], "biblioteca": [466, 790], "municipio": [724, 806], "konbini": [232, 272],
		"tienda_ropa": [731, 282], "casa_hana": [432, 272], "estacion": [476, 140], "escuela": [120, 750]},
	"granja": {"pueblo": [8, 228], "casa_ishida": [410, 200], "establo": [180, 210]},
	"colina": {"pueblo": [6, 354], "templo": [320, 160], "casa_tanaka": [70, 304], "casa_daisuke": [440, 304], "aoba": [190, 304],
		"casa_mori": [90, 526], "casa_emi": [230, 526], "casa_yuki": [380, 528], "montana": [172, 8]},
	"montana": {"colina": [320, 552]},
	"biblioteca": {"pueblo": [160, 182], "sala_infantil": [287, 62]},
	"municipio": {"pueblo": [160, 182], "oficina": [288, 62]},
	"konbini": {"pueblo": [160, 182], "konbini_almacen": [300, 64]},
	"tienda_ropa": {"pueblo": [160, 182]},
	"casa_ishida": {"granja": [160, 182], "ishida_cocina": [285, 62]},
	"casa_hana": {"pueblo": [160, 182], "hana_cocina": [285, 62]},
	"establo": {"granja": [160, 182]},
	"ishida_cocina": {"casa_ishida": [160, 182]},
	"hana_cocina": {"casa_hana": [160, 182]},
	"oficina": {"municipio": [160, 182]},
	"sala_infantil": {"biblioteca": [160, 182]},
	"konbini_almacen": {"konbini": [160, 182]},
	"escuela": {"pueblo": [160, 182], "escuela_pasillo": [285, 62]},
	"escuela_pasillo": {"escuela": [160, 182], "salon_musica": [58, 62], "salon_arte": [160, 62], "enfermeria": [262, 62]},
	"salon_musica": {"escuela_pasillo": [160, 182]},
	"salon_arte": {"escuela_pasillo": [160, 182]},
	"enfermeria": {"escuela_pasillo": [160, 182]},
	"estacion": {"pueblo": [160, 182]},
	"templo": {"colina": [160, 182]},
	"casa_tanaka": {"colina": [160, 182]},
	"casa_daisuke": {"colina": [160, 182]},
	"casa_mori": {"colina": [160, 182]},
	"casa_emi": {"colina": [160, 182]},
	"casa_yuki": {"colina": [160, 182]},
	"aoba": {"colina": [160, 182]},
}

# a que mapa pertenece cada lugar (para saber por donde salir)
const PADRE = {
	"biblioteca": "pueblo", "municipio": "pueblo", "konbini": "pueblo", "tienda_ropa": "pueblo", "casa_hana": "pueblo",
	"estacion": "pueblo", "escuela": "pueblo", "granja": "pueblo", "colina": "pueblo",
	"casa_ishida": "granja", "establo": "granja", "ishida_cocina": "casa_ishida", "hana_cocina": "casa_hana",
	"oficina": "municipio", "sala_infantil": "biblioteca", "konbini_almacen": "konbini",
	"templo": "colina", "casa_tanaka": "colina", "casa_daisuke": "colina", "casa_mori": "colina", "casa_emi": "colina",
	"casa_yuki": "colina", "aoba": "colina", "montana": "colina",
	"escuela_pasillo": "escuela", "salon_musica": "escuela_pasillo", "salon_arte": "escuela_pasillo", "enfermeria": "escuela_pasillo",
}
