# Genera musica y sonidos nuevos con numpy.
# Musica: templo, estacion, festival, montana. Sonidos: pasos, puertas, zorro, anuncio.
# Uso: python audio.py  (desde esta carpeta)
import numpy as np
import wave

SR = 22050
MUSICA = "../../assets/audio/musica/"
EFECTOS = "../../assets/audio/efectos/"
rng = np.random.default_rng(3)


def guardar(ruta, s, volumen=0.8):
    s = s / (np.max(np.abs(s)) + 1e-9) * volumen
    datos = (s * 32767).astype(np.int16)
    with wave.open(ruta, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(datos.tobytes())


def nota(n):
    # n en semitonos desde La 440
    return 440.0 * 2 ** (n / 12.0)


def envolvente(largo, ataque, caida):
    t = np.arange(largo) / SR
    e = np.minimum(1.0, t / max(ataque, 1e-4))
    return e * np.exp(-t / caida)


# ---------------- instrumentos ----------------

def koto(f, dur, brillo=0.5):
    n = int(SR * dur)
    p = max(2, int(SR / f))
    buf = rng.uniform(-1, 1, p)
    buf = buf * brillo + np.convolve(buf, np.ones(3) / 3, "same") * (1 - brillo)
    out = np.zeros(n)
    for i in range(n):
        out[i] = buf[i % p]
        buf[i % p] = 0.5 * (buf[i % p] + buf[(i + 1) % p]) * 0.996
    return out * envolvente(n, 0.002, dur * 0.6)


def shamisen(f, dur):
    s = koto(f, dur, 0.9)
    return s * envolvente(len(s), 0.001, 0.25)


def flauta(f, dur, vibrato=0.006, aire=0.08):
    n = int(SR * dur)
    t = np.arange(n) / SR
    vib = 1 + vibrato * np.sin(2 * np.pi * 5.2 * t) * np.minimum(1, t / 0.4)
    fase = 2 * np.pi * np.cumsum(f * vib) / SR
    s = np.sin(fase) + 0.25 * np.sin(2 * fase) + 0.08 * np.sin(3 * fase)
    ruido = np.convolve(rng.normal(0, 1, n), np.ones(6) / 6, "same")
    s = s + ruido * aire
    e = np.minimum(1, t / 0.09) * np.minimum(1, (dur - t) / 0.12)
    return s * np.clip(e, 0, 1)


def campana(f, dur, caida=1.2):
    n = int(SR * dur)
    t = np.arange(n) / SR
    s = np.zeros(n)
    for parcial, amp, c in [(1, 1, 1), (2.76, 0.5, 0.6), (5.4, 0.25, 0.35), (8.9, 0.12, 0.2)]:
        s += amp * np.sin(2 * np.pi * f * parcial * t) * np.exp(-t / (caida * c))
    return s * np.minimum(1, t / 0.003)


def kane(dur=5.0):
    # campana grande del templo
    n = int(SR * dur)
    t = np.arange(n) / SR
    s = np.zeros(n)
    for f, amp, c in [(98, 1, 3.5), (196.5, 0.5, 2.5), (268, 0.35, 2.0), (411, 0.2, 1.2), (612, 0.1, 0.8)]:
        s += amp * np.sin(2 * np.pi * f * t + 0.3 * np.sin(2 * np.pi * 1.5 * t)) * np.exp(-t / c)
    return s * np.minimum(1, t / 0.005)


def piano(f, dur):
    n = int(SR * dur)
    t = np.arange(n) / SR
    s = np.zeros(n)
    for k, amp in [(1, 1), (2, 0.4), (3, 0.18), (4, 0.08)]:
        s += amp * np.sin(2 * np.pi * f * k * t) * np.exp(-t * (1.6 + k * 0.9))
    return s * np.minimum(1, t / 0.004)


def pad(f, dur):
    n = int(SR * dur)
    t = np.arange(n) / SR
    s = np.zeros(n)
    for d in [-0.15, 0, 0.17]:
        s += np.sin(2 * np.pi * f * (1 + d / 100) * t)
    e = np.minimum(1, t / 1.2) * np.minimum(1, (dur - t) / 1.2)
    return s * np.clip(e, 0, 1) / 3


def taiko(dur=0.6, grave=True):
    n = int(SR * dur)
    t = np.arange(n) / SR
    f0 = 95 if grave else 160
    f = f0 * (1 + 0.6 * np.exp(-t * 25))
    s = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * (6 if grave else 10))
    s += rng.normal(0, 1, n) * np.exp(-t * 60) * 0.4
    return s


def ka(dur=0.08):
    n = int(SR * dur)
    t = np.arange(n) / SR
    ruido = rng.normal(0, 1, n)
    ruido = ruido - np.convolve(ruido, np.ones(4) / 4, "same")
    return (ruido + np.sin(2 * np.pi * 1800 * t) * 0.5) * np.exp(-t * 70)


def chappa(dur=0.35):
    n = int(SR * dur)
    t = np.arange(n) / SR
    ruido = rng.normal(0, 1, n)
    ruido = ruido - np.convolve(ruido, np.ones(3) / 3, "same")
    s = ruido + 0.3 * np.sin(2 * np.pi * 3100 * t) + 0.3 * np.sin(2 * np.pi * 4700 * t)
    return s * np.exp(-t * 12)


def escobilla(dur=0.12):
    n = int(SR * dur)
    t = np.arange(n) / SR
    ruido = rng.normal(0, 1, n)
    ruido = ruido - np.convolve(ruido, np.ones(5) / 5, "same")
    return ruido * np.exp(-t * 30) * 0.5


# ---------------- mezcla ----------------

class Pista:
    def __init__(self, segundos):
        self.s = np.zeros(int(SR * (segundos + 6)))
        self.largo = int(SR * segundos)

    def poner(self, sonido, tiempo, vol=1.0):
        i = int(tiempo * SR)
        fin = min(len(self.s), i + len(sonido))
        self.s[i:fin] += sonido[:fin - i] * vol

    def eco(self, retraso=0.28, cantidad=0.3, veces=4):
        r = int(retraso * SR)
        seco = self.s.copy()
        for k in range(1, veces + 1):
            self.s[r * k:] += seco[:-r * k] * (cantidad ** k)

    def reverb(self, cantidad=0.25):
        seco = self.s.copy()
        for retraso, g in [(0.031, 0.5), (0.047, 0.45), (0.071, 0.4), (0.113, 0.35), (0.167, 0.3), (0.229, 0.25)]:
            r = int(retraso * SR)
            self.s[r:] += seco[:-r] * g * cantidad

    def bucle(self):
        # la cola del final se suma al principio para que el bucle no se corte
        salida = self.s[:self.largo].copy()
        cola = self.s[self.largo:]
        salida[:len(cola)] += cola[:self.largo]
        return salida


# escalas (semitonos desde La 440)
IN = [-12, -11, -7, -5, -4, 0, 1, 5, 7, 8, 12, 13, 17]          # La Sib Re Mi Fa
YO = [-7, -5, -2, 0, 2, 5, 7, 10, 12, 14, 17, 19]                # Re Mi Sol La Si
MAYOR_PENTA = [-9, -7, -5, -2, 0, 3, 5, 7, 10, 12, 15, 17, 19]  # Do Re Mi Sol La


def templo():
    bpm = 60
    b = 60 / bpm
    compases = 12
    p = Pista(compases * 4 * b)
    arpegio = [0, 2, 4, 5, 4, 2]
    raices = [0, 0, 2, 1, 0, 0, 3, 2, 0, 1, 2, 0]
    for c in range(compases):
        r = raices[c]
        for i in range(8):
            idx = r + arpegio[i % len(arpegio)]
            if (c + i) % 7 == 6:
                continue
            p.poner(koto(nota(IN[idx]), 2.0, 0.4), (c * 4 + i * 0.5) * b, 0.35)
        p.poner(pad(nota(IN[r] - 12), 4 * b + 1.0), c * 4 * b, 0.25)
    melodia = [(8, 2), (7, 1), (5, 1), (4, 3), (2, 1), (4, 2), (5, 2), (7, 4),
               (8, 1), (10, 1), (8, 2), (7, 2), (5, 2), (4, 4), (2, 2), (0, 2), (2, 4)]
    t = 4 * 4 * b
    for idx, dur in melodia:
        if t + dur * b > compases * 4 * b:
            break
        p.poner(flauta(nota(IN[idx]), dur * b * 0.95, 0.008, 0.12), t, 0.3)
        t += dur * b
    for c in [0, 6]:
        p.poner(kane(6.0), c * 4 * b, 0.35)
    p.reverb(0.5)
    p.eco(0.5, 0.25, 3)
    return p.bucle()


def estacion():
    bpm = 84
    b = 60 / bpm
    compases = 16
    p = Pista(compases * 4 * b)
    # pequeño "eki melody" al inicio de cada vuelta
    jingle = [(7, 0.5), (9, 0.5), (11, 0.5), (12, 1.0), (9, 0.5), (12, 1.5)]
    acordes = [[0, 4, 7], [-3, 0, 4], [-7, -3, 0], [-5, -1, 2]]
    for c in range(compases):
        ac = acordes[(c // 2) % 4]
        p.poner(piano(nota(ac[0] - 24 + 3), 4 * b), c * 4 * b, 0.35)
        for i in range(4):
            for k, n in enumerate(ac):
                p.poner(piano(nota(n + 3), 1.2), (c * 4 + i) * b + k * 0.02, 0.12)
            p.poner(escobilla(), (c * 4 + i + 0.5) * b, 0.25)
    t = 0.0
    for n, d in jingle:
        p.poner(campana(nota(MAYOR_PENTA[n] + 3), 1.5, 0.6), t, 0.4)
        t += d * b
    melodia = [(5, 1), (6, 1), (7, 2), (6, 1), (5, 1), (4, 2), (3, 1), (4, 1), (5, 2), (2, 2),
               (5, 1), (6, 1), (7, 1), (9, 1), (8, 2), (7, 1), (6, 1), (5, 4), (4, 2), (5, 2), (3, 4)]
    t = 8 * b * 2
    for n, d in melodia:
        if t + d * b > compases * 4 * b:
            break
        p.poner(piano(nota(MAYOR_PENTA[n] + 15), d * b + 0.4), t, 0.3)
        t += d * b
    p.reverb(0.35)
    return p.bucle()


def festival():
    bpm = 120
    b = 60 / bpm
    compases = 16
    p = Pista(compases * 4 * b)
    patron = [(0, "don"), (1, "don"), (2, "ka"), (2.5, "ka"), (3, "don"), (3.5, "do")]
    for c in range(compases):
        for t, tipo in patron:
            tt = (c * 4 + t) * b
            if tipo == "don":
                p.poner(taiko(0.6, True), tt, 0.7)
            elif tipo == "do":
                p.poner(taiko(0.4, False), tt, 0.4)
            else:
                p.poner(ka(), tt, 0.35)
        for i in range(4):
            p.poner(chappa(), (c * 4 + i + 0.5) * b, 0.12 if i % 2 else 0.2)
        for i, n in enumerate([0, 7, 5, 7]):
            p.poner(shamisen(nota(YO[n % len(YO)] - 12), 0.4), (c * 4 + i) * b, 0.3)
    frase = [(7, 1), (8, 0.5), (7, 0.5), (5, 1), (4, 1), (5, 0.5), (7, 0.5), (8, 1), (10, 2),
             (8, 1), (7, 1), (5, 1), (4, 0.5), (2, 0.5), (4, 2), (5, 2)]
    t = 4 * 4 * b
    vuelta = 0
    while t < compases * 4 * b - 2:
        for n, d in frase:
            if t + d * b > compases * 4 * b:
                break
            p.poner(flauta(nota(YO[n] + 12), d * b * 0.9, 0.012, 0.15), t, 0.32)
            t += d * b
        vuelta += 1
    p.reverb(0.2)
    return p.bucle()


def montana():
    bpm = 70
    b = 60 / bpm
    compases = 14
    p = Pista(compases * 4 * b)
    acordes = [[-12, -5, 0, 3], [-14, -7, -2, 2], [-16, -9, -4, 0], [-14, -7, -2, 3]]
    for c in range(compases):
        ac = acordes[(c // 2) % 4]
        for n in ac[:2]:
            p.poner(pad(nota(n), 4 * b + 1.5), c * 4 * b, 0.22)
        for i in range(8):
            if (i + c) % 3 == 2:
                continue
            n = ac[1 + (i % 3)] + 24
            p.poner(campana(nota(n), 2.0, 0.7), (c * 4 + i * 0.5) * b, 0.12)
    melodia = [(12, 2), (10, 1), (7, 1), (8, 3), (5, 1), (7, 2), (3, 2), (5, 4),
               (12, 2), (15, 2), (14, 1), (12, 1), (10, 2), (7, 4), (8, 2), (7, 2), (5, 4)]
    t = 4 * 4 * b
    for n, d in melodia:
        if t + d * b > compases * 4 * b:
            break
        p.poner(flauta(nota(n - 2), d * b * 0.95, 0.007, 0.1), t, 0.28)
        t += d * b
    p.reverb(0.55)
    p.eco(0.43, 0.3, 4)
    return p.bucle()


# ---------------- sonidos ----------------

def paso(tipo):
    n = int(SR * 0.12)
    t = np.arange(n) / SR
    ruido = rng.normal(0, 1, n)
    if tipo == "tierra":
        s = np.convolve(ruido, np.ones(8) / 8, "same") * np.exp(-t * 45)
    elif tipo == "madera":
        s = np.sin(2 * np.pi * 180 * t) * np.exp(-t * 40) + np.convolve(ruido, np.ones(3) / 3, "same") * np.exp(-t * 80) * 0.5
    else:
        # nieve: crujido
        granos = np.zeros(n)
        for k in range(14):
            i = int(rng.integers(0, n - 50))
            granos[i:i + 30] += rng.normal(0, 1, 30) * np.exp(-np.arange(30) / 6)
        s = (np.convolve(ruido, np.ones(4) / 4, "same") * 0.6 + granos) * np.exp(-t * 18)
    return s


def puerta_corrediza():
    n = int(SR * 0.55)
    t = np.arange(n) / SR
    ruido = np.convolve(rng.normal(0, 1, n), np.ones(12) / 12, "same")
    roce = ruido * np.sin(np.pi * t / t[-1]) * (1 + 0.3 * np.sin(2 * np.pi * 23 * t))
    golpe = np.zeros(n)
    i = int(SR * 0.47)
    golpe[i:] = np.sin(2 * np.pi * 140 * t[:n - i]) * np.exp(-t[:n - i] * 40)
    return roce + golpe * 0.6


def zorro():
    s = np.zeros(int(SR * 0.7))
    for inicio in [0.0, 0.3]:
        n = int(SR * 0.16)
        t = np.arange(n) / SR
        f = 900 + 500 * np.exp(-t * 20) - 300 * t
        voz = np.sin(2 * np.pi * np.cumsum(f) / SR) + 0.4 * np.sin(4 * np.pi * np.cumsum(f) / SR)
        voz *= np.minimum(1, t / 0.01) * np.exp(-t * 14)
        i = int(inicio * SR)
        s[i:i + n] += voz
    return s


def anuncio():
    # "pin pon" de la estacion
    s = np.zeros(int(SR * 1.6))
    for t0, n in [(0.0, nota(7)), (0.35, nota(3))]:
        c = campana(n, 1.2, 0.5)
        i = int(t0 * SR)
        s[i:i + len(c)] += c
    return s


def konbini_puerta():
    # la melodia de la puerta del konbini (original, no es la de ninguna tienda real)
    s = np.zeros(int(SR * 2.4))
    for k, n in enumerate([12, 7, 9, 4, 5, 9, 12, 11]):
        c = campana(nota(n), 0.6, 0.25)
        i = int(k * 0.2 * SR)
        s[i:i + len(c)] += c
    return s


def chaimu():
    # la campanita de la escuela (melodia de Westminster, de dominio publico)
    s = np.zeros(int(SR * 8.5))
    frases = [[-5, -1, -3, -10], [-5, -3, -1, -5], [-1, -5, -3, -10], [-10, -3, -1, -5]]
    t = 0.0
    for f in frases:
        for k, n in enumerate(f):
            c = campana(nota(n + 12), 1.8, 0.8)
            i = int(t * SR)
            fin = min(len(s), i + len(c))
            s[i:fin] += c[:fin - i]
            t += 0.42 if k < 3 else 0.7
    return s


if __name__ == "__main__":
    guardar(MUSICA + "templo.wav", templo())
    guardar(MUSICA + "estacion.wav", estacion())
    guardar(MUSICA + "festival.wav", festival())
    guardar(MUSICA + "montana.wav", montana())
    guardar(EFECTOS + "paso_tierra.wav", paso("tierra"), 0.5)
    guardar(EFECTOS + "paso_madera.wav", paso("madera"), 0.5)
    guardar(EFECTOS + "paso_nieve.wav", paso("nieve"), 0.5)
    guardar(EFECTOS + "puerta_corrediza.wav", puerta_corrediza(), 0.6)
    guardar(EFECTOS + "zorro.wav", zorro(), 0.6)
    guardar(EFECTOS + "anuncio.wav", anuncio(), 0.6)
    guardar(EFECTOS + "konbini_puerta.wav", konbini_puerta(), 0.5)
    guardar(EFECTOS + "chaimu.wav", chaimu(), 0.6)
    print("listo")
