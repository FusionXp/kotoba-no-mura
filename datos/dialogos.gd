# Frases de cada vecino segun donde esta.
# Formato de cada frase: [japones, romaji, español, expresion]

const LUGAR = {
	"hana": {
		"pueblo": [
			["さんぽは きもちいいわね。", "sanpo wa kimochi ii wa ne.", "Pasear se siente bien, ¿no?", "feliz"],
			["はなに みずを あげたの。", "hana ni mizu o ageta no.", "Les di agua a las flores.", "feliz"],
		],
		"casa_hana": [
			["いらっしゃい。おちゃ、のむ？", "irasshai. ocha, nomu?", "Bienvenido. ¿Quieres té?", "feliz"],
			["これは おっとの しゃしん。", "kore wa otto no shashin.", "Esta es la foto de mi esposo.", "normal"],
			["こたつは あったかいでしょう。", "kotatsu wa attakai deshou.", "El kotatsu está calentito, ¿verdad?", "feliz"],
		],
		"hana_cocina": [
			["みそしるの においが するでしょう。", "misoshiru no nioi ga suru deshou.", "Huele a sopa de miso, ¿verdad?", "feliz"],
			["いっしょに つくる？", "issho ni tsukuru?", "¿Cocinamos juntos?", "feliz"],
		],
	},
	"tanaka": {
		"pueblo": [
			["きょうも はたらくぞ。", "kyou mo hataraku zo.", "Hoy también a trabajar.", "normal"],
			["やたいの ラーメンは うまいぞ。", "yatai no raamen wa umai zo.", "El ramen del puesto está buenísimo.", "feliz"],
		],
		"casa_tanaka": [
			["おう、よく きたな。すわれ。", "ou, yoku kita na. suware.", "Oh, viniste. Siéntate.", "feliz"],
			["むかしは ラーメンやを やってた。", "mukashi wa raamen'ya o yatteta.", "Antes tenía una tienda de ramen.", "normal"],
		],
	},
	"daisuke": {
		"pueblo": [
			["きょうは さかなが よく つれる。", "kyou wa sakana ga yoku tsureru.", "Hoy pican bien los peces.", "feliz"],
			["かわの おとが すきなんだ。", "kawa no oto ga suki nanda.", "Me gusta el sonido del río.", "normal"],
		],
		"casa_daisuke": [
			["この さかな、みて！ おおきいだろう。", "kono sakana, mite! ookii darou.", "¡Mira este pez! Es enorme, ¿no?", "feliz"],
			["つりざおは ぼくの たからものだ。", "tsurizao wa boku no takaramono da.", "Mis cañas de pescar son mi tesoro.", "feliz"],
		],
		"montana": [
			["こおりの うえで つりを するんだ。", "koori no ue de tsuri o surun da.", "Aquí se pesca encima del hielo.", "feliz"],
			["わかさぎは てんぷらが いちばん！", "wakasagi wa tenpura ga ichiban!", "¡Las わかさぎ son mejores en tempura!", "feliz"],
			["さむい！ でも たのしい！", "samui! demo tanoshii!", "¡Qué frío! ¡Pero qué divertido!", "sorprendido"],
		],
	},
	"yuki": {
		"pueblo": [
			["だんご、いかがですか！", "dango, ikaga desu ka!", "¡¿Quiere dango?!", "sorprendido"],
			["きょうは あまい においが するでしょ。", "kyou wa amai nioi ga suru desho.", "Hoy huele dulce, ¿verdad?", "feliz"],
		],
		"colina": [
			["おてらの かね、きれいな おとね。", "otera no kane, kirei na oto ne.", "La campana del templo suena bonito.", "feliz"],
		],
		"montana": [
			["おんせん、だいすき！", "onsen, daisuki!", "¡Me encanta el onsen!", "feliz"],
			["ゆきが ふわふわ！", "yuki ga fuwafuwa!", "¡La nieve está esponjosita!", "feliz"],
			["ゆきだるま、いっしょに つくろう！", "yukidaruma, issho ni tsukurou!", "¡Hagamos un muñeco de nieve juntos!", "feliz"],
		],
		"casa_yuki": [
			["あしたの だんごを じゅんびちゅう！", "ashita no dango o junbichuu!", "¡Preparando los dango de mañana!", "feliz"],
			["おばあちゃんの レシピなの。", "obaachan no reshipi na no.", "Es la receta de mi abuela.", "normal"],
		],
	},
	"mori": {
		"pueblo": [
			["まちを みまわって いるんです。", "machi o mimawatte iru n desu.", "Estoy recorriendo el pueblo.", "normal"],
		],
		"municipio": [
			["ごようけんは なんですか。", "goyouken wa nan desu ka.", "¿En qué le puedo ayudar?", "normal"],
		],
		"oficina": [
			["しょるいが たくさん ありますね…。", "shorui ga takusan arimasu ne...", "Cuántos papeles, ¿no?...", "normal"],
			["むかしの むらは にぎやかでした。", "mukashi no mura wa nigiyaka deshita.", "Antes el pueblo era muy animado.", "normal"],
		],
		"casa_mori": [
			["しょどうは こころを しずかに します。", "shodou wa kokoro o shizuka ni shimasu.", "La caligrafía calma el corazón.", "feliz"],
			["いごを しませんか。", "igo o shimasen ka.", "¿Jugamos al go?", "feliz"],
		],
	},
	"emi": {
		"pueblo": [
			["こどもたちに なにを おしえようかな。", "kodomotachi ni nani o oshieyou kana.", "¿Qué les enseñaré a los niños?", "normal"],
		],
		"escuela": [
			["きょうの じゅぎょうは かんじです！", "kyou no jugyou wa kanji desu!", "¡La clase de hoy es de kanji!", "feliz"],
			["しゅくだいは しましたか？", "shukudai wa shimashita ka?", "¿Hiciste la tarea?", "normal"],
		],
		"sala_infantil": [
			["えほんを よむのが すきなの。", "ehon o yomu no ga suki na no.", "Me encanta leer cuentos ilustrados.", "feliz"],
			["しずかに ね。", "shizuka ni ne.", "Silencio, ¿sí?", "normal"],
		],
		"casa_emi": [
			["ピアノ、すこし ひけるのよ。", "piano, sukoshi hikeru no yo.", "Sé tocar un poco el piano.", "feliz"],
		],
	},
	"ryou": {
		"pueblo": [
			["…ねむい。", "...nemui.", "...Tengo sueño.", "normal"],
			["えきは しずかで いい。", "eki wa shizuka de ii.", "La estación es tranquila, me gusta.", "normal"],
		],
		"konbini": [
			["よるの コンビニは おちつく。", "yoru no konbini wa ochitsuku.", "La konbini de noche me tranquiliza.", "normal"],
		],
		"aoba": [
			["テレビ、いっしょに みる？", "terebi, issho ni miru?", "¿Vemos la tele juntos?", "normal"],
		],
	},
	"rei": {
		"konbini": [
			["いらっしゃいませー。", "irasshaimase.", "¡Bienvenido!", "normal"],
			["レジは まかせて。", "reji wa makasete.", "Déjame la caja a mí.", "feliz"],
		],
		"pueblo": [
			["しごと、おわったー！", "shigoto, owatta!", "¡Terminé el trabajo!", "feliz"],
			["かわの そば、すき。", "kawa no soba, suki.", "Me gusta estar junto al río.", "normal"],
		],
		"aoba": [
			["ここ、わたしの アパート。せまいでしょ。", "koko, watashi no apaato. semai desho.", "Este es mi departamento. Pequeño, ¿no?", "normal"],
		],
	},
	"shiori": {
		"biblioteca": [
			["しずかに おねがいします。", "shizuka ni onegai shimasu.", "Silencio, por favor.", "normal"],
			["この ほん、おすすめです。", "kono hon, osusume desu.", "Te recomiendo este libro.", "feliz"],
		],
		"pueblo": [
			["ほんを よみながら さんぽ…。", "hon o yominagara sanpo...", "Paseando mientras leo...", "normal"],
		],
		"aoba": [
			["へやは ほんで いっぱいです。", "heya wa hon de ippai desu.", "Mi cuarto está lleno de libros.", "normal"],
		],
	},
	"minori": {
		"granja": [
			["きょうも いい てんき！ はたけ びより！", "kyou mo ii tenki! hatake biyori!", "¡Buen clima! ¡Día perfecto para el campo!", "feliz"],
			["にわとりに えさを あげた？", "niwatori ni esa o ageta?", "¿Les diste de comer a las gallinas?", "normal"],
		],
		"ishida_cocina": [
			["ごはん、もうすぐ できるよ！", "gohan, mousugu dekiru yo!", "¡La comida ya casi está!", "feliz"],
			["やさいは ぜんぶ うちの はたけの！", "yasai wa zenbu uchi no hatake no!", "¡Todas las verduras son de nuestro huerto!", "feliz"],
		],
		"casa_ishida": [
			["いろりの ひって おちつくね。", "irori no hi tte ochitsuku ne.", "El fuego del irori relaja, ¿no?", "feliz"],
		],
	},
	"ishida": {
		"granja": [
			["たんぼは いのちだ。", "tanbo wa inochi da.", "El arrozal es la vida.", "normal"],
		],
		"establo": [
			["うしは やさしい どうぶつだ。", "ushi wa yasashii doubutsu da.", "Las vacas son animales dulces.", "feliz"],
		],
		"casa_ishida": [
			["おちゃでも のんで いけ。", "ocha demo nonde ike.", "Tómate un té antes de irte.", "normal"],
		],
	},
}

# cuando llueve
const LLUVIA = [
	["あめですね。", "ame desu ne.", "Está lloviendo, ¿verdad?", "normal"],
	["かさを わすれないでね。", "kasa o wasurenaide ne.", "No olvides el paraguas.", "normal"],
	["あめの ひは うちで ゆっくり。", "ame no hi wa uchi de yukkuri.", "Los días de lluvia, a descansar en casa.", "feliz"],
]

# fin de semana
const FINDE = [
	["きょうは やすみです！", "kyou wa yasumi desu!", "¡Hoy es día de descanso!", "feliz"],
	["しゅうまつは のんびり したいね。", "shuumatsu wa nonbiri shitai ne.", "El fin de semana quiero relajarme.", "feliz"],
]

# frases de cada festival
const FESTIVAL = {
	"hanami": [
		["さくらが きれいですね！", "sakura ga kirei desu ne!", "¡Qué bonitos los cerezos!", "feliz"],
		["おべんとう、もってきた？", "obentou, mottekita?", "¿Trajiste bentō?", "feliz"],
	],
	"tanabata": [
		["たんざくに ねがいを かいた？", "tanzaku ni negai o kaita?", "¿Escribiste tu deseo en un tanzaku?", "feliz"],
		["ほしが きれい…。", "hoshi ga kirei...", "Las estrellas están preciosas...", "feliz"],
	],
	"tsukimi": [
		["まんげつだ！ つきが まるい！", "mangetsu da! tsuki ga marui!", "¡Luna llena! ¡La luna está redonda!", "feliz"],
		["つきみだんごを たべよう。", "tsukimi dango o tabeyou.", "Comamos dango de tsukimi.", "feliz"],
	],
	"yukimi": [
		["ゆきだるまを つくろう！", "yukidaruma o tsukurou!", "¡Hagamos un muñeco de nieve!", "feliz"],
		["さむいけど たのしいね。", "samui kedo tanoshii ne.", "Hace frío, pero es divertido.", "feliz"],
	],
}
