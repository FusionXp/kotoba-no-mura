extends RefCounted

const GUSTOS = {
	"kenta": {
		"encanta": ["chocolate", "dango", "kani"],
		"odia": ["akikan", "te"],
	},
	"hige": {
		"encanta": ["ayu", "masu", "unagi", "leche"],
		"odia": ["mikan", "akikan"],
	},
	"hana": {
		"encanta": ["flor", "te", "dango"],
		"odia": ["akikan", "cd"],
	},
	"tanaka": {
		"encanta": ["cd", "unagi", "te"],
		"odia": ["chocolate", "akikan"],
	},
	"daisuke": {
		"encanta": ["unagi", "ramen", "onigiri"],
		"odia": ["libro", "akikan"],
	},
	"yuki": {
		"encanta": ["ichigo", "dango", "chocolate"],
		"odia": ["kani", "akikan"],
	},
	"mori": {
		"encanta": ["te", "libro", "dango_hana"],
		"odia": ["cd", "akikan"],
	},
	"rei": {
		"encanta": ["cd", "chocolate", "tela"],
		"odia": ["daikon", "flor"],
	},
	"minori": {
		"encanta": ["ichigo", "flor", "tamagoyaki"],
		"odia": ["akikan", "cd"],
	},
	"shiori": {
		"encanta": ["libro", "te", "flor"],
		"odia": ["ayu", "akikan"],
	},
	"ishida": {
		"encanta": ["kome", "te", "misoshiru"],
		"odia": ["chocolate", "akikan"],
	},
	"emi": {
		"encanta": ["libro", "ringo", "flor"],
		"odia": ["akikan"],
	},
	"ryou": {
		"encanta": ["ramen", "ayu", "onigiri"],
		"odia": ["akikan"],
	},
}

const REACCIONES = {
	"encanta": ["わあ！ だいすき！ ありがとう！", "waa! daisuki! arigatou!", "¡Wow! ¡Me encanta! ¡Gracias!", "feliz"],
	"gusta": ["ありがとう。うれしい。", "arigatou. ureshii.", "Gracias. Me alegra.", "feliz"],
	"odia": ["え… これは ちょっと…", "e... kore wa chotto...", "Eh... esto no mucho...", "normal"],
	"ya": ["きょうは もう もらったよ。", "kyou wa mou moratta yo.", "Hoy ya me diste algo.", "normal"],
}

const DIARIO = {
	"hige": ["Un gato gris y flojo que duerme frente a tu casa.", "Habla un poquito de español. Le gusta el pescado.", "Era el gato del antiguo dueño de tu casa.", "El viejo dueño murió esperando que alguien le devolviera la vida a la casa.", "Secreto: es el espíritu guardián del santuario del pueblo."],
	"kenta": ["Un niño travieso de la estación. 健太 = «sano y fuerte».", "Tiene 8 años y vive con su abuela Hana.", "Sus padres trabajan en Tokio. Es el único niño del pueblo.", "Se siente solo, aunque nunca lo dice.", "Sueño: ser conductor de tren para traer gente al pueblo."],
	"hana": ["Una abuelita amable que siempre regala comida. 花 = «flor».", "Tiene 78 años. Es la abuela de Kenta.", "Le encanta cocinar y cuidar flores.", "Es viuda. Su esposo cultivaba el arrozal abandonado junto a tu casa.", "Secreto: guarda la receta del dango del festival de verano."],
	"tanaka": ["El dueño gruñón del konbini. 田中 勇 = «valiente».", "Tiene 55 años. Habla poco.", "Trabajó 20 años en una oficina de Tokio y volvió agotado.", "Discute con su hija Rei porque ella quiere irse a Tokio.", "Secreto: compone canciones con una guitarra vieja."],
	"daisuke": ["Un pescador relajado del río. 大輔.", "Tiene 40 años y siempre bromea.", "Te enseñó a pescar.", "Su mejor amigo de la infancia se fue a la ciudad hace 10 años.", "Sueño: abrir un izakaya con el pescado del río."],
	"yuki": ["Una estudiante alegre y curiosa. 雪 = «nieve».", "Tiene 22 años. Quiere aprender español.", "Volvió de la universidad de Osaka para cuidar la tienda familiar.", "Duda entre quedarse en el pueblo o irse.", "Sueño: viajar a Latinoamérica. Decidió abrir un café en el pueblo."],
	"mori": ["El jefe del municipio, serio y formal. 森 = «bosque».", "Tiene 62 años. Es el padre de Shiori.", "Es muy estricto con los papeles.", "Se siente culpable de que el pueblo se esté vaciando.", "Secreto: él publicó en internet el anuncio de tu casa."],
	"rei": ["La chica de negro del konbini. 玲 = «sonido de joyas».", "Tiene 21 años. Es la hija de Tanaka.", "Dibuja diseños de moda a escondidas.", "Sueña con estudiar moda en Tokio, pero su padre no la deja.", "Le gusta la música, la moda y hablar de noche por teléfono."],
	"minori": ["La hija alegre del granjero. 実り = «cosecha».", "Tiene 23 años. Canta mientras trabaja.", "Cada animal de la granja tiene nombre.", "La granja tiene deudas y su padre está enfermo de la espalda.", "Finge estar bien, pero tiene miedo de perder la granja."],
	"shiori": ["La bibliotecaria tímida y formal. 栞 = «marcapáginas».", "Tiene 24 años. Es la hija de Mori.", "Siempre lleva un libro.", "Su padre quiere que sea alcaldesa y decide su futuro.", "Secreto: escribe novelas."],
	"ishida": ["El granjero de la granja Ishida. 石田 五郎.", "Es el padre de Minori. Le duele la espalda.", "Para él, el arroz es vida.", "Le preocupan las deudas de la granja.", "Confía en ti."],
	"emi": ["La maestra nueva de la escuela. えみ.", "Llegó al ver al pueblo en las noticias.", "Le encantan los niños y los libros.", "Quiere que la escuela nunca vuelva a cerrar.", "Ya es parte del pueblo."],
	"ryou": ["El amigo de la infancia de Daisuke. りょう.", "Se fue a la ciudad hace 10 años.", "Volvió con una maleta y muchas dudas.", "Va a abrir un izakaya con Daisuke.", "Está feliz de haber vuelto."],
}

const TELEFONOS = {
	"ramen": {
		"nombre": "らーめん や (Ramen)",
		"numero": "5963",
		"horario": [11, 22],
	},
	"hana": {
		"nombre": "はな",
		"numero": "2871",
		"horario": [7, 20],
	},
	"kenta": {
		"nombre": "けんた",
		"numero": "2871",
		"horario": [7, 20],
	},
	"tanaka": {
		"nombre": "たなか",
		"numero": "4410",
		"horario": [20, 24],
	},
	"daisuke": {
		"nombre": "だいすけ",
		"numero": "3305",
		"horario": [6, 22],
	},
	"yuki": {
		"nombre": "ゆき",
		"numero": "7142",
		"horario": [9, 23],
	},
	"mori": {
		"nombre": "もり",
		"numero": "1001",
		"horario": [8, 18],
	},
	"rei": {
		"nombre": "れい",
		"numero": "4412",
		"horario": [18, 24],
	},
	"minori": {
		"nombre": "みのり",
		"numero": "6638",
		"horario": [6, 21],
	},
	"shiori": {
		"nombre": "しおり",
		"numero": "1009",
		"horario": [9, 21],
	},
	"emi": {
		"nombre": "えみ",
		"numero": "8124",
		"horario": [8, 21],
	},
}

const NO_CONTESTA = {"tanaka": "Tanaka no contesta mientras atiende el konbini. Llama después de las 20:00.", "hana": "No es buena idea llamar a una abuelita tan tarde.", "kenta": "No es buena idea llamar tan tarde: Kenta ya duerme."}

const LLAMADAS = {
	"hana": [
		{
			"lineas": [
				["もしもし、はなです。", "moshi moshi, Hana desu.", "Aló, soy Hana."],
				["ばんごはん、たべに こない？", "bangohan, tabe ni konai?", "¿No vienes a cenar?"],
			],
			"opciones": [
				["はい、いきます！", "¡Sí, voy!", true],
				["でんわ です。", "Es un teléfono.", false],
				["さようなら。", "Adiós.", false],
			],
		},
	],
	"kenta": [
		{
			"lineas": [
				["もしもし！ けんた だよ！", "moshi moshi! Kenta da yo!", "¡Aló! ¡Soy Kenta!"],
				["あした あそぼう！", "ashita asobou!", "¡Juguemos mañana!"],
			],
			"opciones": [
				["うん、あそぼう！", "¡Sí, juguemos!", true],
				["しずかに して ください。", "Silencio, por favor.", false],
				["いりません。", "No lo necesito.", false],
			],
		},
	],
	"tanaka": [
		{
			"lineas": [
				["…もしもし。たなかだ。", "...moshi moshi. Tanaka da.", "...Aló. Soy Tanaka."],
				["れいは げんき か。", "Rei wa genki ka.", "¿Rei está bien?"],
			],
			"opciones": [
				["はい、げんき です。", "Sí, está bien.", true],
				["ラーメン ください。", "Un ramen, por favor.", false],
				["まちがい です。", "Es un error.", false],
			],
		},
	],
	"daisuke": [
		{
			"lineas": [
				["よう！ だいすけだ！", "you! Daisuke da!", "¡Hey! ¡Soy Daisuke!"],
				["あした つりに いく？", "ashita tsuri ni iku?", "¿Mañana vamos a pescar?"],
			],
			"opciones": [
				["うん、いく！", "¡Sí, voy!", true],
				["ほんを よみます。", "Leo un libro.", false],
				["こんばんは、せんせい。", "Buenas noches, maestro.", false],
			],
		},
	],
	"yuki": [
		{
			"lineas": [
				["もしもし、ゆきです！", "moshi moshi, Yuki desu!", "¡Aló, soy Yuki!"],
				["スペインごで「ありがとう」は？", "Supeingo de arigatou wa?", "¿Cómo se dice «arigatou» en español?"],
			],
			"opciones": [
				["「gracias」だよ。", "Es «gracias».", true],
				["「adiós」だよ。", "Es «adiós».", false],
				["わかりません。", "No sé.", false],
			],
		},
	],
	"mori": [
		{
			"lineas": [
				["もしもし、やくばの もりで ございます。", "moshi moshi, yakuba no Mori de gozaimasu.", "Aló, habla Mori del municipio."],
				["なにか ごようですか。", "nanika goyou desu ka.", "¿En qué puedo ayudarle?"],
			],
			"opciones": [
				["あいさつを したかったです。", "Quería saludarlo.", true],
				["おなかが すいた！", "¡Tengo hambre!", false],
				["じゃあね！", "¡Chao!", false],
			],
		},
	],
	"rei": [
		{
			"lineas": [
				["…もしもし。", "...moshi moshi.", "...Aló."],
				["ねむれない。すこし はなそう。", "nemurenai. sukoshi hanasou.", "No puedo dormir. Hablemos un poco."],
			],
			"opciones": [
				["いいよ。なに はなす？", "Claro. ¿De qué hablamos?", true],
				["おはよう ございます！", "¡Buenos días!", false],
				["また らいねん。", "Hasta el próximo año.", false],
			],
		},
	],
	"minori": [
		{
			"lineas": [
				["もしもし！ みのり です！", "moshi moshi! Minori desu!", "¡Aló! ¡Soy Minori!"],
				["コッコが たまごを うんだよ！", "Kokko ga tamago o unda yo!", "¡Kokko puso un huevo!"],
			],
			"opciones": [
				["すごい！ よかったね！", "¡Increíble! ¡Qué bien!", true],
				["さかなが いない。", "No hay peces.", false],
				["しつれいします。", "Con permiso.", false],
			],
		},
	],
	"shiori": [
		{
			"lineas": [
				["もしもし。しおりで ございます。", "moshi moshi. Shiori de gozaimasu.", "Aló. Habla Shiori."],
				["あたらしい ほんが とどきました。", "atarashii hon ga todokimashita.", "Llegaron libros nuevos."],
			],
			"opciones": [
				["あした よみに いきます。", "Mañana voy a leer.", true],
				["うしが すきです。", "Me gustan las vacas.", false],
				["もう ねます。", "Ya me duermo.", false],
			],
		},
	],
	"emi": [
		{
			"lineas": [
				["もしもし、えみです。", "moshi moshi, Emi desu.", "Aló, soy Emi."],
				["こどもたちが あなたの くにの ことを ききたいって。", "kodomotachi ga anata no kuni no koto o kikitai tte.", "Los niños quieren saber de tu país."],
			],
			"opciones": [
				["よろこんで はなします。", "Con gusto les cuento.", true],
				["いま ねています。", "Ahora estoy durmiendo.", false],
				["きっぷを ください。", "Un boleto, por favor.", false],
			],
		},
	],
}

const ENTRANTES = [
	{
		"id": "kenta",
		"lineas": [
			["もしもし！ たいへん！ ひげが いない！", "moshi moshi! taihen! Hige ga inai!", "¡Aló! ¡Es terrible! ¡Hige no está!"],
			["いっしょに さがして！", "issho ni sagashite!", "¡Ayúdame a buscarlo!"],
		],
		"opciones": [
			["わかった！ すぐ いく！", "¡Entendido! ¡Voy enseguida!", true],
			["ラーメンを ください。", "Un ramen, por favor.", false],
		],
		"final": "Encontraron a Hige durmiendo en el santuario. Kenta te da las gracias.",
	},
	{
		"id": "hana",
		"lineas": [
			["もしもし、はなよ。", "moshi moshi, Hana yo.", "Aló, soy Hana."],
			["おみそしる、つくりすぎたの。とりに きて。", "omisoshiru, tsukurisugita no. tori ni kite.", "Hice demasiada sopa de miso. Ven por un poco."],
		],
		"opciones": [
			["ありがとう ございます！", "¡Muchas gracias!", true],
			["いいえ、ちがいます。", "No, se equivoca.", false],
		],
		"final": "Al día siguiente Hana te regala sopa de miso.",
		"regalo": "misoshiru",
	},
	{
		"id": "mori",
		"lineas": [
			["もしもし。やくばの もりです。", "moshi moshi. yakuba no Mori desu.", "Aló. Mori, del municipio."],
			["あしたは そうじの ひ です。きて いただけますか。", "ashita wa souji no hi desu. kite itadakemasu ka.", "Mañana es día de limpieza. ¿Podría venir?"],
		],
		"opciones": [
			["はい、まいります。", "Sí, ahí estaré.", true],
			["はなびが すき！", "¡Me gustan los fuegos artificiales!", false],
		],
		"final": "Ayudas a limpiar el pueblo. Mori te paga por tu esfuerzo.",
		"monedas": 200,
	},
	{
		"id": "rei",
		"lineas": [
			["…もしもし。おきてる？", "...moshi moshi. okiteru?", "...Aló. ¿Estás despierto?"],
			["ほしが きれい だよ。まどの そと、みて。", "hoshi ga kirei da yo. mado no soto, mite.", "Las estrellas están bonitas. Mira por la ventana."],
		],
		"opciones": [
			["ほんとうだ。きれい だね。", "Es verdad. Qué bonitas.", true],
			["あさごはん です。", "Es el desayuno.", false],
		],
		"final": "Hablan hasta medianoche con la voz bajita.",
	},
	{
		"id": "minori",
		"lineas": [
			["もしもし！ あした、いちごを つみに こない？", "moshi moshi! ashita, ichigo o tsumi ni konai?", "¡Aló! ¿Vienes mañana a recoger fresas?"],
		],
		"opciones": [
			["いく！ たのしみ！", "¡Voy! ¡Qué emoción!", true],
			["わたしは ねこ です。", "Soy un gato.", false],
		],
		"final": "Minori te guarda una caja de fresas.",
		"regalo": "ichigo",
	},
	{
		"id": "shiori",
		"lineas": [
			["もしもし… しおりです。", "moshi moshi... Shiori desu.", "Aló... soy Shiori."],
			["こえが ききたく なって…", "koe ga kikitaku natte...", "Tenía ganas de escuchar tu voz..."],
		],
		"opciones": [
			["わたしも です。", "Yo también.", true],
			["しりません。", "No sé.", false],
		],
		"final": "Shiori te lee un poema corto por teléfono.",
	},
]

const MENSAJES = {
	"hana": {
		"jp": "はなです。あしたの じゅうにじに、うちで おひるを たべましょう。",
		"es": "Soy Hana. Mañana a las 12, almorcemos en mi casa.",
		"pregunta": "¿A qué hora es el almuerzo?",
		"opciones": [
			["12:00", true],
			["2:00", false],
			["10:00", false],
		],
	},
	"kenta": {
		"jp": "けんた だよ！ ごじに えきで まってる！",
		"es": "¡Soy Kenta! ¡Te espero a las 5 en la estación!",
		"pregunta": "¿Dónde te espera Kenta?",
		"opciones": [
			["En la estación", true],
			["En el río", false],
			["En la escuela", false],
		],
	},
	"tanaka": {
		"jp": "たなかだ。たのまれた もくざいが とどいた。",
		"es": "Soy Tanaka. Llegó la madera que pediste.",
		"pregunta": "¿Qué llegó?",
		"opciones": [
			["Madera", true],
			["Pescado", false],
			["Un libro", false],
		],
	},
	"daisuke": {
		"jp": "だいすけだ。あしたの あさ ろくじ、かわで まってる。",
		"es": "Soy Daisuke. Mañana a las 6 de la mañana te espero en el río.",
		"pregunta": "¿A qué hora en el río?",
		"opciones": [
			["6:00", true],
			["9:00", false],
			["4:00", false],
		],
	},
	"yuki": {
		"jp": "ゆきです！ あたらしい だんごを つくったよ。たべに きてね！",
		"es": "¡Soy Yuki! Hice dango nuevo. ¡Ven a comer!",
		"pregunta": "¿Qué preparó Yuki?",
		"opciones": [
			["Dango", true],
			["Ramen", false],
			["Té", false],
		],
	},
	"mori": {
		"jp": "もりです。しょるいに サインを おねがいします。",
		"es": "Soy Mori. Por favor, firme los documentos.",
		"pregunta": "¿Qué necesita Mori?",
		"opciones": [
			["Una firma", true],
			["Una foto", false],
			["Dinero", false],
		],
	},
	"rei": {
		"jp": "…れい。べつに ようじ ない。…おやすみ。",
		"es": "...Rei. No era nada. ...Buenas noches.",
		"pregunta": "¿Por qué llamó Rei?",
		"opciones": [
			["Por nada / para dar las buenas noches", true],
			["Para comprar algo", false],
			["Para pedir ayuda", false],
		],
	},
	"minori": {
		"jp": "みのりだよ！ モーちゃんの あかちゃんが うまれたの！",
		"es": "¡Soy Minori! ¡Nació el bebé de Moo-chan!",
		"pregunta": "¿Qué pasó en la granja?",
		"opciones": [
			["Nació un ternero", true],
			["Llovió mucho", false],
			["Se perdió un gato", false],
		],
	},
	"shiori": {
		"jp": "しおりです。かりた ほんの きげんは あした です。",
		"es": "Soy Shiori. El plazo del libro que pediste prestado es mañana.",
		"pregunta": "¿Cuándo hay que devolver el libro?",
		"opciones": [
			["Mañana", true],
			["Hoy", false],
			["En un mes", false],
		],
	},
	"emi": {
		"jp": "えみです。きんようびに じゅぎょうを みに きて ください。",
		"es": "Soy Emi. Por favor, ven a ver la clase el viernes.",
		"pregunta": "¿Qué día es la clase?",
		"opciones": [
			["El viernes", true],
			["El lunes", false],
			["El domingo", false],
		],
	},
}

const RAMEN = [
	{"jp": "ラーメン ひとつ ください。", "es": "Un ramen, por favor.", "objeto": "ramen", "precio": 600},
	{"jp": "そば ひとつ ください。", "es": "Un soba, por favor.", "objeto": "soba", "precio": 500},
]

const NUMEROS_JP = ["ぜろ", "いち", "に", "さん", "よん", "ご", "ろく", "なな", "はち", "きゅう"]

const RECETAS = [
	{
		"jp": "おにぎり",
		"es": "bola de arroz",
		"objeto": "onigiri",
		"pasos": [
			[
				"ごはんを たきます。",
				"Cocer el arroz",
				["Cortar el pescado", "Mezclar azúcar"],
			],
			[
				"しおを かけます。",
				"Echar sal",
				["Echar azúcar", "Freír un huevo"],
			],
			[
				"のりを まきます。",
				"Envolver con alga nori",
				["Hervir agua", "Cortar zanahoria"],
			],
		],
	},
	{
		"jp": "みそしる",
		"es": "sopa de miso",
		"objeto": "misoshiru",
		"pasos": [
			[
				"みずを わかします。",
				"Hervir agua",
				["Cocer arroz", "Freír un huevo"],
			],
			[
				"とうふを きります。",
				"Cortar el tofu",
				["Echar azúcar", "Envolver con nori"],
			],
			[
				"みそを いれます。",
				"Poner el miso",
				["Poner sal", "Mezclar huevos"],
			],
		],
	},
	{
		"jp": "たまごやき",
		"es": "tortilla japonesa",
		"objeto": "tamagoyaki",
		"pasos": [
			[
				"たまごを わります。",
				"Romper los huevos",
				["Cortar el tofu", "Hervir agua"],
			],
			[
				"さとうを いれて、まぜます。",
				"Poner azúcar y mezclar",
				["Poner miso", "Echar alga nori"],
			],
			[
				"フライパンで やきます。",
				"Freír en la sartén",
				["Cocer al vapor", "Cortar en cubos"],
			],
		],
	},
	{
		"jp": "はなの だんご",
		"es": "el dango del festival",
		"objeto": "dango_hana",
		"secreto": true,
		"pasos": [
			[
				"こめこに みずを いれます。",
				"Poner agua a la harina de arroz",
				["Poner sal al pescado", "Freír huevos"],
			],
			[
				"まるく します。",
				"Hacer bolitas",
				["Cortar en tiras", "Aplastar"],
			],
			[
				"ゆでて、くしに さします。",
				"Hervir y ensartar en palitos",
				["Freír en aceite", "Meter al horno"],
			],
			[
				"あまい たれを かけます。",
				"Echar la salsa dulce",
				["Echar salsa picante", "Echar leche"],
			],
		],
	},
]

const CUENTOS = [
	{
		"titulo": "ねこと さかな",
		"es": "El gato y el pez",
		"lineas": [
			["ねこが いました。", "Había un gato."],
			["ねこは さかなが すきです。", "Al gato le gusta el pescado."],
			["かわに いきました。", "Fue al río."],
			["でも、さかなは ともだちに なりました。", "Pero el pez se volvió su amigo."],
		],
		"preguntas": [
			[
				"ねこは なにが すきですか。",
				[
					["さかな", true],
					["いぬ", false],
					["やま", false],
				],
			],
			[
				"さかなは なにに なりましたか。",
				[
					["ともだち", true],
					["ごはん", false],
					["ほし", false],
				],
			],
		],
	},
	{
		"titulo": "ちいさな 木",
		"es": "El árbol pequeño",
		"lineas": [
			["山に ちいさな 木が ありました。", "En la montaña había un árbol pequeño."],
			["雨が ふりました。", "Llovió."],
			["日が でました。", "Salió el sol."],
			["木は 大きく なりました。", "El árbol se hizo grande."],
		],
		"preguntas": [
			[
				"木は どこに ありましたか。",
				[
					["山", true],
					["川", false],
					["口", false],
				],
			],
			[
				"さいごに 木は どう なりましたか。",
				[
					["大きく なった", true],
					["ちいさく なった", false],
					["きえた", false],
				],
			],
		],
	},
	{
		"titulo": "てがみ",
		"es": "La carta",
		"lineas": [
			["女の子が 手紙を 書きました。", "Una niña escribió una carta."],
			["「おとうさん、あいたい」", "«Papá, quiero verte»."],
			["手紙は 電車で とうきょうへ いきました。", "La carta fue en tren a Tokio."],
			["つぎの 日、おとうさんが かえって きました。", "Al día siguiente, papá volvió."],
		],
		"preguntas": [
			[
				"女の子は なにを 書きましたか。",
				[
					["手紙", true],
					["本", false],
					["名前", false],
				],
			],
			[
				"手紙は どこへ いきましたか。",
				[
					["とうきょう", true],
					["山", false],
					["川", false],
				],
			],
		],
	},
]

const CONJUNTOS = [
	{"jp": "あかい ゆかた", "es": "yukata rojo", "precio": 900, "estilo_ropa": 2, "ropa": 0, "accesorio": -1},
	{"jp": "あおい パーカー", "es": "sudadera azul", "precio": 600, "estilo_ropa": 1, "ropa": 1, "accesorio": -1},
	{"jp": "しろい ワンピース", "es": "vestido blanco", "precio": 800, "estilo_ropa": 3, "ropa": 5, "accesorio": 4},
	{"jp": "のうさぎょうぎ", "es": "overol de granja", "precio": 700, "estilo_ropa": 4, "ropa": 3, "accesorio": 5},
	{"jp": "スーツ", "es": "traje formal", "precio": 1500, "estilo_ropa": 5, "ropa": 4, "accesorio": -1},
	{"jp": "ぼうし セット", "es": "camiseta y gorra", "precio": 500, "estilo_ropa": 0, "ropa": 2, "accesorio": 2},
	{"jp": "とうきょうの くろい ふく", "es": "ropa negra de Tokio", "precio": 1800, "estilo_ropa": 1, "ropa": 4, "accesorio": 6, "tokio": true},
	{"jp": "マフラー と セーター", "es": "suéter y bufanda", "precio": 1200, "estilo_ropa": 1, "ropa": 3, "accesorio": 3, "tokio": true},
]
