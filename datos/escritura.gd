extends RefCounted

const PARTICULAS = [
	[
		"わたし ＿ がくせい です。",
		"は",
		["は", "を", "に"],
		"Yo soy estudiante.",
		"は marca el tema: «en cuanto a mí...».",
	],
	[
		"ラーメン ＿ たべます。",
		"を",
		["を", "は", "で"],
		"Como ramen.",
		"を marca lo que recibe la acción (el objeto).",
	],
	[
		"えき ＿ いきます。",
		"に",
		["に", "を", "の"],
		"Voy a la estación.",
		"に marca el destino (a dónde vas).",
	],
	[
		"こうえん ＿ あそびます。",
		"で",
		["で", "に", "を"],
		"Juego en el parque.",
		"で marca el lugar donde pasa la acción.",
	],
	[
		"これ ＿ わたし ＿ ほん です。",
		"は・の",
		["は・の", "を・に", "で・は"],
		"Este es mi libro.",
		"の une dos palabras: わたしの ほん = libro de mí (mi libro).",
	],
	[
		"ねこ ＿ います。",
		"が",
		["が", "を", "で"],
		"Hay un gato.",
		"が marca quién está o quién hace algo nuevo.",
	],
	[
		"みず ＿ のみます。",
		"を",
		["を", "に", "は"],
		"Bebo agua.",
		"を: el agua es lo que bebes.",
	],
	[
		"がっこう ＿ べんきょう します。",
		"で",
		["で", "を", "が"],
		"Estudio en la escuela.",
		"で: lugar de la acción.",
	],
	[
		"ともだち ＿ あいます。",
		"に",
		["に", "を", "で"],
		"Me encuentro con un amigo.",
		"あう usa に: «encontrarse CON alguien».",
	],
	[
		"にほんご ＿ すき です。",
		"が",
		["が", "を", "で"],
		"Me gusta el japonés.",
		"すき usa が para lo que te gusta.",
	],
	[
		"けんた ＿ はな ＿ まご です。",
		"は・の",
		["は・の", "が・を", "に・で"],
		"Kenta es el nieto de Hana.",
		"は para el tema, の para «de».",
	],
	[
		"しちじ ＿ おきます。",
		"に",
		["に", "で", "を"],
		"Me levanto a las siete.",
		"に también marca la hora exacta.",
	],
	[
		"でんしゃ ＿ とうきょう ＿ いきます。",
		"で・に",
		["で・に", "に・で", "を・は"],
		"Voy a Tokio en tren.",
		"で = medio (en tren), に = destino.",
	],
	[
		"あめ ＿ ふって います。",
		"が",
		["が", "を", "に"],
		"Está lloviendo.",
		"Para el clima se usa が.",
	],
]

const FRASES = [
	[
		["わたしは", "がくせい", "です"],
		"Soy estudiante.",
	],
	[
		["わたしは", "ラーメンを", "たべます"],
		"Yo como ramen.",
	],
	[
		["けんたは", "えきに", "います"],
		"Kenta está en la estación.",
	],
	[
		["ひげは", "ねこ", "です"],
		"Hige es un gato.",
	],
	[
		["あしたは", "あめが", "ふります"],
		"Mañana va a llover.",
	],
	[
		["はなさんは", "りょうりが", "じょうず", "です"],
		"Hana cocina muy bien.",
	],
	[
		["わたしは", "まいにち", "にほんごを", "べんきょうします"],
		"Estudio japonés todos los días.",
	],
	[
		["こうばんは", "どこ", "ですか"],
		"¿Dónde está la caseta de policía?",
	],
	[
		["この", "おにぎりは", "いくら", "ですか"],
		"¿Cuánto cuesta esta bola de arroz?",
	],
	[
		["でんしゃで", "とうきょうへ", "いきたい", "です"],
		"Quiero ir a Tokio en tren.",
	],
	[
		["きのう", "かわで", "さかなを", "つりました"],
		"Ayer pesqué un pez en el río.",
	],
	[
		["わたしの", "いえは", "ふるい", "です"],
		"Mi casa es vieja.",
	],
]
