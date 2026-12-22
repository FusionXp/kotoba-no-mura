extends RefCounted

const NPCS = {
	"rei": {
		"nombre": "れい (Rei)",
		"mapa": "konbini",
		"pos": [196, 84],
		"desde": 11,
		"pareja": true,
		"estilo": {"piel": "#f6dcc8", "pelo": "#1e1a24", "peinado": 6, "estilo_ropa": 1, "ropa": "#2a2630", "pantalon": "#1e1e26", "accesorio": 6},
		"ociosas": [
			["rei", "...なに？", "...nani?", "...¿Qué?", "normal"],
			["rei", "いらっしゃいませー。", "irasshaimasee.", "Bienveniiido.", "normal"],
			["rei", "この まち、なにも ない。", "kono machi, nani mo nai.", "En este pueblo no hay nada.", "triste"],
			["rei", "とうきょうの おんがく、きく？", "Toukyou no ongaku, kiku?", "¿Escuchas música de Tokio?", "feliz"],
		],
	},
	"minori": {
		"nombre": "みのり (Minori)",
		"mapa": "granja",
		"pos": [276, 260],
		"desde": 3,
		"pareja": true,
		"estilo": {"piel": "#f0c8a0", "pelo": "#8a4a2a", "peinado": 5, "estilo_ropa": 4, "ropa": "#4a78b0", "pantalon": "#3d4a6b", "accesorio": 5},
		"ociosas": [
			["minori", "おはよう！ きょうも いい てんき！", "ohayou! kyou mo ii tenki!", "¡Buenos días! ¡Hoy también hace buen día!", "feliz"],
			["minori", "モーちゃん、ごはんだよ〜！", "Moo-chan, gohan da yo~!", "¡Moo-chan, hora de comer!", "feliz"],
			["minori", "はたけ、すき？", "hatake, suki?", "¿Te gusta la huerta?", "normal"],
			["minori", "♪ら〜ら〜ら〜", "ra~ra~ra~", "(Canta mientras trabaja.)", "feliz"],
		],
	},
	"shiori": {
		"nombre": "しおり (Shiori)",
		"mapa": "biblioteca",
		"pos": [252, 84],
		"desde": 17,
		"pareja": true,
		"estilo": {"piel": "#f8e0cc", "pelo": "#2e2a3a", "peinado": 1, "estilo_ropa": 3, "ropa": "#6a5a8a", "pantalon": "#3d4a6b", "accesorio": 1},
		"ociosas": [
			["shiori", "…こんにちは。", "...konnichiwa.", "...Buenas tardes.", "normal"],
			["shiori", "しずかに おねがいします。", "shizuka ni onegaishimasu.", "Silencio, por favor.", "normal"],
			["shiori", "この ほん、おすすめです。", "kono hon, osusume desu.", "Le recomiendo este libro.", "feliz"],
			["shiori", "あめの ひは、どくしょ びより です。", "ame no hi wa, dokusho biyori desu.", "Los días de lluvia son perfectos para leer.", "normal"],
		],
	},
	"ishida": {
		"nombre": "いしだ (Ishida)",
		"mapa": "granja",
		"pos": [380, 204],
		"desde": 3,
		"pareja": false,
		"estilo": {"piel": "#c89068", "pelo": "#7a7470", "peinado": 4, "estilo_ropa": 0, "ropa": "#a05a3a", "pantalon": "#5a4a3a", "accesorio": 8},
		"ociosas": [
			["ishida", "いたた… こしが…", "itata... koshi ga...", "Ay, ay... mi espalda...", "triste"],
			["ishida", "みのりを たのむ。", "Minori o tanomu.", "Te encargo a Minori.", "normal"],
			["ishida", "こめは いのちだ。", "kome wa inochi da.", "El arroz es vida.", "normal"],
		],
	},
}

const EVENTOS = {
	"rei": [
		{
			"nivel": 2,
			"lineas": [
				["rei", "…まだ いるんだ。", "...mada iru n da.", "...Sigues aquí.", "normal"],
				["rei", "みんな すぐ いなくなる のに。", "minna sugu inaku naru noni.", "Aunque todos se van enseguida.", "normal"],
				["", "", "", "Una chica de negro te mira por encima de sus audífonos. Es la hija de Tanaka.", "normal"],
				["rei", "れい。…なまえ だけ。", "Rei. ...namae dake.", "Rei. ...Solo mi nombre.", "normal"],
			],
		},
		{
			"nivel": 3,
			"lineas": [
				["", "", "", "Rei dibuja en un cuaderno detrás de la caja. Ves vestidos negros con encaje.", "normal"],
				["rei", "…みないで。", "...minaide.", "...No mires.", "normal"],
				["rei", "…べつに。ただの らくがき。", "...betsu ni. tada no rakugaki.", "...No es nada. Solo garabatos.", "normal"],
				["hige", "", "", "Esos no son garabatos. Son diseños de moda.", "normal"],
			],
		},
		{
			"nivel": 4,
			"lineas": [
				["", "", "", "Rei te lleva a la azotea del konbini. Se ven todas las estrellas.", "normal"],
				["rei", "とうきょうで ファッションを べんきょうしたい。", "Toukyou de fasshon o benkyou shitai.", "Quiero estudiar moda en Tokio.", "normal"],
				["rei", "でも おとうさんは だめって。とうきょうで こわれたから。", "demo otousan wa dame tte. Toukyou de kowareta kara.", "Pero papá dice que no. Porque Tokio lo destruyó.", "normal"],
			],
		},
		{
			"nivel": 5,
			"lineas": [
				["rei", "あんたは にげないんだね。", "anta wa nigenai n da ne.", "Tú no huyes, ¿verdad?", "feliz"],
				["rei", "…ともだち、かな。", "...tomodachi, kana.", "...Somos amigos, supongo.", "feliz"],
				["", "", "", "Rei sonríe por primera vez. Ahora puedes invitarla a salir (dale algo que le guste y elige «Invitar a una cita»).", "normal"],
			],
		},
	],
	"minori": [
		{
			"nivel": 1,
			"lineas": [
				["minori", "あ！ あたらしい ひと！", "a! atarashii hito!", "¡Ah! ¡Una persona nueva!", "sorprendido"],
				["minori", "みのりです！ はたけ、てつだって くれる？", "Minori desu! hatake, tetsudatte kureru?", "¡Soy Minori! ¿Me ayudas con la huerta?", "feliz"],
				["hige", "", "", "Esta granja es de la familia Ishida. Aprende las palabras del campo con ella.", "normal"],
				["leccion", "granja"],
			],
		},
		{
			"nivel": 3,
			"lineas": [
				["minori", "この こは モーちゃん。あの こは コッコ。", "kono ko wa Moo-chan. ano ko wa Kokko.", "Esta es Moo-chan. Aquella es Kokko.", "feliz"],
				["minori", "みんな なまえが あるの。かぞく だから。", "minna namae ga aru no. kazoku dakara.", "Todos tienen nombre. Porque son familia.", "feliz"],
			],
		},
		{
			"nivel": 4,
			"lineas": [
				["", "", "", "Minori está sentada sola junto al establo.", "normal"],
				["minori", "…おとうさんの こし、わるいの。", "...otousan no koshi, warui no.", "...Papá está mal de la espalda.", "triste"],
				["minori", "しゃっきんも あって… この のうじょう、なくなるかも。", "shakkin mo atte... kono noujou, nakunaru kamo.", "Y hay deudas... quizás perdamos la granja.", "normal"],
				["minori", "でも だいじょうぶ！ わらって いれば！", "demo daijoubu! waratte ireba!", "¡Pero está bien! ¡Si sonrío!", "feliz"],
			],
		},
		{
			"nivel": 5,
			"lineas": [
				["minori", "あなたが きて くれて、よかった。", "anata ga kite kurete, yokatta.", "Qué bueno que viniste.", "feliz"],
				["minori", "また いっしょに はたらこうね！", "mata issho ni hatarakou ne!", "¡Trabajemos juntos otra vez!", "feliz"],
				["", "", "", "Ahora puedes invitar a Minori a una cita.", "normal"],
			],
		},
	],
	"shiori": [
		{
			"nivel": 2,
			"lineas": [
				["shiori", "…もりの むすめの、しおりと もうします。", "...Mori no musume no, Shiori to moushimasu.", "...Soy Shiori, la hija de Mori.", "normal"],
				["shiori", "としょかんへ ようこそ。…だれも こないんですけど。", "toshokan e youkoso. ...daremo konai n desu kedo.", "Bienvenido a la biblioteca. ...Aunque nunca viene nadie.", "triste"],
				["leccion", "lectura"],
			],
		},
		{
			"nivel": 3,
			"lineas": [
				["shiori", "この ほん… よんで みませんか。", "kono hon... yonde mimasen ka.", "Este libro... ¿no le gustaría leerlo?", "feliz"],
				["", "", "", "Te presta un libro de cuentos con letras grandes. Puedes leer cuentos en el estante de la biblioteca.", "normal"],
			],
		},
		{
			"nivel": 4,
			"lineas": [
				["shiori", "ちちは わたしに ちょうちょうに なって ほしいんです。", "chichi wa watashi ni chouchou ni natte hoshii n desu.", "Mi padre quiere que yo sea alcaldesa.", "normal"],
				["shiori", "でも ほんとうは… しょうせつを かいて います。ひみつ です。", "demo hontou wa... shousetsu o kaite imasu. himitsu desu.", "Pero en realidad... escribo novelas. Es un secreto.", "normal"],
			],
		},
		{
			"nivel": 5,
			"lineas": [
				["shiori", "あたらしい しょうせつの しゅじんこうは… がいこくから きた ひと です。", "atarashii shousetsu no shujinkou wa... gaikoku kara kita hito desu.", "El protagonista de mi nueva novela... es alguien que vino del extranjero.", "feliz"],
				["shiori", "…あなたの ことです。", "...anata no koto desu.", "...Es usted.", "feliz"],
				["", "", "", "Ahora puedes invitar a Shiori a una cita.", "normal"],
			],
		},
	],
	"ishida": [
		{
			"nivel": 2,
			"lineas": [
				["ishida", "いしだ ごろうだ。みのりの ちちおやだ。", "Ishida Gorou da. Minori no chichioya da.", "Soy Ishida Gorou. El padre de Minori.", "normal"],
				["ishida", "…こしが わるくてな。たすかるよ。", "...koshi ga warukute na. tasukaru yo.", "...Tengo mala la espalda. Me ayudas mucho.", "triste"],
			],
		},
	],
}

const CITAS = {
	"rei": [
		{
			"titulo": "Estrellas en la azotea",
			"antes": [
				["", "", "", "Por la noche, Rei te espera en la azotea con dos latas de té.", "normal"],
				["rei", "でんわ ばんごう… おしえて。よる、はなしたい。", "denwa bangou... oshiete. yoru, hanashitai.", "Tu número... dámelo. Quiero hablar en las noches.", "normal"],
				["hige", "", "", "Repasa cómo se habla por teléfono.", "normal"],
			],
			"leccion": "telefono",
			"repaso": ["telefono", "numeros"],
			"rondas": 8,
			"minimo": 5,
			"despues": [
				["rei", "…へんな ひと。でも すき、かも。", "...hen na hito. demo suki, kamo.", "...Eres raro. Pero me gustas, tal vez.", "feliz"],
				["", "", "", "Rei te llamará algunas noches. Ahora puedes viajar a Tokio desde la estación.", "normal"],
			],
		},
		{
			"titulo": "Un día en Harajuku",
			"antes": [
				["", "", "", "Viajan juntos en tren a Tokio. Rei mira por la ventana sin parpadear.", "normal"],
				["rei", "みて！ ビルが たくさん！", "mite! biru ga takusan!", "¡Mira! ¡Cuántos edificios!", "feliz"],
			],
			"leccion": "tokio",
			"repaso": ["tokio", "adjetivos"],
			"rondas": 8,
			"minimo": 5,
			"despues": [
				["rei", "いつか ここに わたしの みせを だす。", "itsuka koko ni watashi no mise o dasu.", "Algún día pondré mi tienda aquí.", "feliz"],
				["rei", "…となりに いて くれる？", "...tonari ni ite kureru?", "...¿Estarás a mi lado?", "feliz"],
			],
		},
		{
			"titulo": "Hablar con papá",
			"antes": [
				["rei", "きょう、おとうさんと はなす。…いっしょに いて。", "kyou, otousan to hanasu. ...issho ni ite.", "Hoy hablaré con papá. ...Quédate conmigo.", "normal"],
				["", "", "", "Tanaka escucha con los brazos cruzados.", "normal"],
				["hige", "", "", "Ayúdala con palabras de familia y japonés formal.", "normal"],
			],
			"leccion": "",
			"repaso": ["familia", "formal", "verbos"],
			"rondas": 10,
			"minimo": 6,
			"despues": [
				["tanaka", "…れい。とうきょうへ いきなさい。", "...Rei. Toukyou e ikinasai.", "...Rei. Ve a Tokio.", "normal"],
				["tanaka", "ただし、まいしゅう でんわ しろ。", "tadashi, maishuu denwa shiro.", "Pero llámame cada semana.", "normal"],
				["rei", "おとうさん…！ ありがとう！", "otousan...! arigatou!", "¡Papá...! ¡Gracias!", "feliz"],
			],
		},
	],
	"minori": [
		{
			"titulo": "Cuidar a los animales",
			"antes": [
				["minori", "いっしょに どうぶつの せわ、しよう！", "issho ni doubutsu no sewa, shiyou!", "¡Cuidemos juntos a los animales!", "feliz"],
			],
			"leccion": "",
			"repaso": ["granja"],
			"rondas": 8,
			"minimo": 5,
			"despues": [
				["minori", "モーちゃんも あなたが すきだって！", "Moo-chan mo anata ga suki datte!", "¡Moo-chan dice que también le gustas!", "feliz"],
			],
		},
		{
			"titulo": "El arrozal de Hana",
			"antes": [
				["", "", "", "Con permiso de Hana, limpian juntos el viejo arrozal de su esposo.", "normal"],
				["hana", "あの ひとも よろこぶわ。", "ano hito mo yorokobu wa.", "Él también estaría feliz.", "normal"],
				["minori", "なえを うえよう！", "nae o ueyou!", "¡Plantemos los brotes!", "feliz"],
			],
			"leccion": "",
			"repaso": ["granja", "rio"],
			"rondas": 8,
			"minimo": 5,
			"despues": [
				["minori", "どろだらけ！ あはは！", "dorodarake! ahaha!", "¡Estamos llenos de lodo! ¡Jajaja!", "feliz"],
				["minori", "…あなたと いると、げんきに なる。", "...anata to iru to, genki ni naru.", "...Cuando estoy contigo me lleno de energía.", "feliz"],
			],
		},
		{
			"titulo": "Vender en el matsuri",
			"antes": [
				["minori", "やさいを まつりで うろう！ しゃっきん、かえせるかも！", "yasai o matsuri de urou! shakkin, kaeseru kamo!", "¡Vendamos verduras en el festival! ¡Quizás paguemos la deuda!", "feliz"],
				["hige", "", "", "Necesitas números y precios.", "normal"],
			],
			"leccion": "",
			"repaso": ["numeros", "konbini", "cocina"],
			"rondas": 10,
			"minimo": 6,
			"despues": [
				["", "", "", "¡Vendieron todo! Hasta los turistas preguntaron por la granja.", "normal"],
				["ishida", "…ありがとう。のうじょうは だいじょうぶだ。", "...arigatou. noujou wa daijoubu da.", "...Gracias. La granja estará bien.", "normal"],
				["minori", "ぜんぶ あなたの おかげ！", "zenbu anata no okage!", "¡Todo es gracias a ti!", "feliz"],
			],
		},
	],
	"shiori": [
		{
			"titulo": "Leer juntos",
			"antes": [
				["shiori", "いっしょに ほんを よみませんか。", "issho ni hon o yomimasen ka.", "¿Leemos un libro juntos?", "feliz"],
			],
			"leccion": "",
			"repaso": ["lectura", "kanji1"],
			"rondas": 8,
			"minimo": 5,
			"despues": [
				["shiori", "あなたと よむと、ことばが あたたかく なります。", "anata to yomu to, kotoba ga atatakaku narimasu.", "Cuando leo con usted, las palabras se vuelven cálidas.", "feliz"],
			],
		},
		{
			"titulo": "Una carta a mano",
			"antes": [
				["shiori", "てがみを かいて くれませんか。…わたしに。", "tegami o kaite kuremasen ka. ...watashi ni.", "¿Me escribiría una carta? ...A mí.", "normal"],
				["hige", "", "", "Para una carta hace falta japonés formal y la forma ます.", "normal"],
			],
			"leccion": "",
			"repaso": ["formal", "masu", "lectura"],
			"rondas": 8,
			"minimo": 5,
			"despues": [
				["shiori", "…たいせつに します。いっしょう。", "...taisetsu ni shimasu. isshou.", "...La guardaré. Toda la vida.", "feliz"],
			],
		},
		{
			"titulo": "La biblioteca reabre",
			"antes": [
				["shiori", "としょかんを また ひらきたいです。スピーチを てつだって ください。", "toshokan o mata hirakitai desu. supiichi o tetsudatte kudasai.", "Quiero reabrir la biblioteca. Ayúdeme con el discurso.", "normal"],
				["mori", "しおり… なにを している。", "Shiori... nani o shite iru.", "Shiori... ¿qué estás haciendo?", "normal"],
			],
			"leccion": "",
			"repaso": ["kanji1", "kanji2", "lectura"],
			"rondas": 10,
			"minimo": 6,
			"despues": [
				["shiori", "おとうさん。わたしは じぶんで みちを えらびます。", "otousan. watashi wa jibun de michi o erabimasu.", "Papá. Yo elegiré mi propio camino.", "normal"],
				["mori", "…りっぱに なったな。", "...rippa ni natta na.", "...Te has vuelto admirable.", "feliz"],
				["shiori", "…ありがとう。となりに いて くれて。", "...arigatou. tonari ni ite kurete.", "...Gracias por estar a mi lado.", "feliz"],
			],
		},
	],
}

const CONFESION = {
	"rei": {
		"antes": [
			["", "", "", "Le das el omamori de en-musubi a Rei. Ella se quita los audífonos.", "normal"],
			["rei", "これ… えんむすびの おまもり…？", "kore... enmusubi no omamori...?", "", "normal"],
			["rei", "わたし、とうきょうに いく。それでも いいの？", "watashi, Toukyou ni iku. sore demo ii no?", "", "normal"],
		],
		"preguntas": [
			{
				"jp": "とうきょうに いっても、まって くれる？",
				"opciones": [
					["うん。でんわ する。まってる。", true],
					["とうきょうは きらい。", false],
					["きょうは あめ です。", false],
				],
			},
			{
				"jp": "わたしの こと… すき？",
				"opciones": [
					["だいすき だよ。", true],
					["おにぎりが すき。", false],
					["わかりません。", false],
				],
			},
		],
		"si": [
			["rei", "…ばか。わたしも、だいすき。", "...baka. watashi mo, daisuki.", "...Tonto. Yo también te quiero muchísimo.", "feliz"],
			["", "", "", "Rei y tú ahora son pareja.", "normal"],
		],
		"no": [
			["rei", "…え？ なに それ。", "...e? nani sore.", "...¿Eh? ¿Qué fue eso?", "sorprendido"],
			["", "", "", "Rei no entendió tu respuesta. Repasa e inténtalo otro día.", "normal"],
		],
	},
	"minori": {
		"antes": [
			["", "", "", "Al atardecer, en el arrozal, le das el omamori a Minori.", "normal"],
			["minori", "え…！ これって…", "e...! kore tte...", "", "normal"],
			["minori", "わたし、ずっと この まちに いるよ。のうじょうと いっしょに。", "watashi, zutto kono machi ni iru yo. noujou to issho ni.", "", "normal"],
		],
		"preguntas": [
			{
				"jp": "あなたも ここに いて くれる？",
				"opciones": [
					["うん。いっしょに いたい。", true],
					["あした かえります。", false],
					["うしは おおきい です。", false],
				],
			},
			{
				"jp": "わたしの こと、すき？",
				"opciones": [
					["だいすき です。", true],
					["にんじんが すき。", false],
					["いいえ。", false],
				],
			},
		],
		"si": [
			["minori", "うれしい…！ わたしも だいすき！", "ureshii...! watashi mo daisuki!", "¡Qué felicidad...! ¡Yo también te quiero!", "feliz"],
			["", "", "", "Minori y tú ahora son pareja.", "normal"],
		],
		"no": [
			["minori", "…え？ よく わからない よ。", "...e? yoku wakaranai yo.", "...¿Eh? No entendí bien.", "sorprendido"],
			["", "", "", "Minori no entendió tu respuesta. Repasa e inténtalo otro día.", "normal"],
		],
	},
	"shiori": {
		"antes": [
			["", "", "", "Entre los estantes, le das el omamori a Shiori. Se le caen los lentes.", "normal"],
			["shiori", "こ、これは… えんむすびの…", "ko, kore wa... enmusubi no...", "", "normal"],
			["shiori", "わたしの しょうせつの さいごは まだ かいて いません。", "watashi no shousetsu no saigo wa mada kaite imasen.", "", "normal"],
		],
		"preguntas": [
			{
				"jp": "いっしょに さいごを かいて くれますか。",
				"opciones": [
					["はい。いっしょに かきたいです。", true],
					["ほんは たかいです。", false],
					["さようなら。", false],
				],
			},
			{
				"jp": "わたしを… すきですか。",
				"opciones": [
					["はい。あなたが すきです。", true],
					["としょかんが すきです。", false],
					["いいえ、けっこうです。", false],
				],
			},
		],
		"si": [
			["shiori", "…しあわせです。わたしも、あなたが すきです。", "...shiawase desu. watashi mo, anata ga suki desu.", "...Soy feliz. Yo también lo quiero.", "feliz"],
			["", "", "", "Shiori y tú ahora son pareja.", "normal"],
		],
		"no": [
			["shiori", "…すみません。よく わかりませんでした。", "...sumimasen. yoku wakarimasen deshita.", "...Perdón. No lo entendí bien.", "triste"],
			["", "", "", "Shiori no entendió tu respuesta. Repasa e inténtalo otro día.", "normal"],
		],
	},
}

const FINALES = {
	"rei": {
		"con": ["Rei se fue a estudiar moda a Tokio con la bendición de su padre.", "Cada noche suena el viejo teléfono negro: «もしもし… わたし».", "En Año Nuevo volvió con un abrigo diseñado por ella. Ahora tiene una tiendita de ropa en el pueblo,", "y sus amigos de Tokio empiezan a visitar Kotobamura."],
		"sin": "Rei estudia moda en Tokio. A veces te manda una postal: «げんき？»",
	},
	"minori": {
		"con": ["La granja Ishida se salvó. Los turistas vienen a comprar verduras y arroz.", "En primavera hubo una boda tradicional en el santuario.", "Hige durmió toda la ceremonia en el regazo de Ishida.", "Moo-chan llevaba una flor en la oreja."],
		"sin": "Minori salvó la granja con ayuda de todo el pueblo. Sigue siendo tu mejor vecina.",
	},
	"shiori": {
		"con": ["La novela de Shiori se publicó: «言葉の村». Trata de alguien que llega a un pueblo que se apaga.", "La biblioteca reabrió y siempre está llena de niños.", "Shiori se presentó a alcaldesa por decisión propia, y ganó.", "Tú estás a su lado."],
		"sin": "Shiori publicó su novela. En la dedicatoria dice: «para mi primer lector».",
	},
}
