#!/usr/bin/env python3
"""Fa els sons de l'escriptori (sintetitzats aquí mateix, sense mostres de ningú). Torna'l a executar si el canvies."""
import math, os, random, struct, wave

R = 48000
AQUI = os.path.dirname(os.path.realpath(__file__))


def buit(s):
    return [0.0] * int(R * s)


def mescla(b, t, ona):
    i0 = int(R * t)
    for i, v in enumerate(ona):
        if i0 + i < len(b):
            b[i0 + i] += v


def campana(f, dur, vol=1.0, cau=7.0):
    """un to clar i rodó: harmònics discrets, atac de 6 ms i caiguda exponencial"""
    out = []
    for i in range(int(R * dur)):
        t = i / R
        a = min(1, t / .006) * math.exp(-cau * t / dur) * min(1, (dur - t) / .01)
        w = math.sin(2 * math.pi * f * t) + .13 * math.sin(2 * math.pi * 2.01 * f * t) * math.exp(-9 * t / dur) \
            + .035 * math.sin(2 * math.pi * 3.98 * f * t) * math.exp(-16 * t / dur)
        out.append(vol * a * w / 1.17)
    return out


def llisca(f0, f1, dur, vol=1.0):
    """to que puja o baixa"""
    out, fase = [], 0.0
    for i in range(int(R * dur)):
        k = i / (R * dur)
        fase += 2 * math.pi * (f0 * (f1 / f0) ** k) / R
        out.append(vol * math.sin(fase) * math.sin(math.pi * k) ** 1.4)
    return out


def paper(f0, f1, dur, vol=1.0, q=1.6, forma=lambda k: math.sin(math.pi * k) ** 1.2, llavor=1):
    """frec de paper: soroll filtrat en banda, amb la freqüència en moviment"""
    rnd = random.Random(llavor)
    out, baix, banda = [], 0.0, 0.0
    for i in range(int(R * dur)):
        k = i / (R * dur)
        f = f0 * (f1 / f0) ** k
        g = 2 * math.sin(math.pi * min(f, R / 7) / R)
        x = rnd.uniform(-1, 1)
        baix += g * banda
        alt = x - baix - banda / q
        banda += g * alt
        gra = .72 + .28 * rnd.random() if i % 90 < 45 else 1.0
        out.append(vol * banda * forma(k) * gra)
    return out


def clic(f, dur=.018, vol=1.0, llavor=3):
    rnd = random.Random(llavor)
    return [vol * math.exp(-i / (R * dur / 5)) * (.7 * math.sin(2 * math.pi * f * i / R) + .3 * rnd.uniform(-1, 1))
            for i in range(int(R * dur))]


def desa(nom, b, pic):
    m = max(abs(v) for v in b) or 1
    fi = int(R * .004)
    for i in range(fi):
        b[-1 - i] *= i / fi
    with wave.open(os.path.join(AQUI, nom + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(R)
        w.writeframes(b"".join(struct.pack("<h", int(v / m * pic * 32767)) for v in b))


def so(nom, dur, pic, *parts):
    b = buit(dur)
    for t, ona in parts:
        mescla(b, t, ona)
    desa(nom, b, pic * .8)


# notificació: dues notes de vidre
so("avis", .62, .72, (0, campana(987.8, .36, .9)), (.1, campana(1318.5, .52, 1)))
# panell lateral: un sol "flap" de paper, net. Tres parts molt curtes:
#  - el fregament d'aire mentre el full gira (soroll agut que creix, 0,12 s)
#  - l'espetec sec quan el full queda tibant (atac instantani, 1-2 ms d'esclat ample i un cos de paper a ~1,8 kHz)
#  - una cua de 4 o 5 vibracions del full que s'apaguen de pressa
# Sense greus ni reverberació perquè quedi nítid.
def espetec(vol, f=1800, llavor=60):
    rnd = random.Random(llavor)
    out, y1, y2 = [], 0.0, 0.0
    r = .965
    c = 2 * r * math.cos(2 * math.pi * f / R)
    for i in range(int(R * .03)):
        t = i / R
        x = rnd.uniform(-1, 1) * (math.exp(-t / .0012) + .25 * math.exp(-t / .006))
        y = x + c * y1 - r * r * y2
        y2, y1 = y1, y
        out.append(vol * (.55 * x + .09 * y))
    return out


def flap(dur_aire, vol, llavor, f=1800, cua=5, puja=True):
    rnd = random.Random(llavor)
    total = dur_aire + .09
    out = buit(total)
    fr = (1500, 4800) if puja else (4200, 1600)
    mescla(out, 0, paper(fr[0], fr[1], dur_aire, .32 * vol, 2.0, lambda k: k ** 2.2, llavor))
    mescla(out, dur_aire, espetec(vol, f, llavor + 1))
    t = dur_aire
    for j in range(cua):                                # el full que vibra un instant després del cop
        t += rnd.uniform(.0075, .0105) * (1 + .18 * j)
        mescla(out, t, espetec(vol * .42 * .6 ** j, f * rnd.uniform(.85, 1.15), llavor + 2 + j))
    xp = yp = 0.0
    for i, v in enumerate(out):                        # passa-alts a ~700 Hz: res de fang
        yp = .91 * (yp + v - xp)
        xp, out[i] = v, yp
    return out


so("panell-obre", .26, .66, (0, flap(.12, 1.0, 61, 1900)))
so("panell-tanca", .24, .5, (0, flap(.1, .8, 70, 1500, 3, False)))
# pàgines dels ginys: quatre fulls, un per columna
rapid = lambda k: min(1, k / .08) * (1 - k) ** 2.2
so("ginys-obre", .46, .6, *[(i * .062, paper(900 + 250 * i, 2000 + 300 * i, .13, .65, 1.9, rapid, 10 + i)) for i in range(4)],
   *[(i * .062 + .01, campana(784 * 2 ** (i * 4 / 12), .1, .16)) for i in range(4)])
so("ginys-tanca", .44, .5, *[(i * .058, paper(2500 - 330 * i, 1000 - 140 * i, .12, .65, 1.9, rapid, 20 + i)) for i in range(4)],
   *[(i * .058 + .01, campana(1244.5 * 2 ** (-i * 4 / 12), .09, .14)) for i in range(4)])
# menús, finestres i mode edició
so("menu", .07, .34, (0, clic(1500, .014, .35)), (.002, campana(1174.7, .065, .7)))
# el mateix gest a la inversa: més greu i més suau, una quarta per sota
so("menu-tanca", .065, .28, (0, clic(1150, .012, .28)), (.002, campana(880, .058, .6)))
so("finestra", .17, .4, (0, campana(1174.7, .1, .8)), (.05, campana(1760, .115, .8)))
so("edicio", .2, .42, (0, clic(1500, .025)), (.06, clic(2400, .025, .9)), (.065, campana(1568, .12, .4)))
so("apagada", .42, .5, (0, campana(880, .26, .9)), (.12, campana(587.3, .3, 1)))
# volum, captura, corrent i bateria
so("volum", .075, .38, (0, campana(1046.5, .072, 1, 9)))
so("captura", .2, .62, (0, clic(3200, .03, 1)), (.012, paper(5000, 3000, .05, .5, 1.4, rapid, 31)), (.085, clic(1900, .04, .8, 5)))
so("endollat", .34, .5, (0, campana(659.3, .16, .8)), (.085, campana(987.8, .25, 1)))
so("desendollat", .34, .44, (0, campana(987.8, .16, .8)), (.085, campana(659.3, .25, 1)))
so("bateria", .66, .72, *[(i * .2, campana(740, .2, 1, 5)) for i in range(3)])
# passar per sobre d'un botó i canviar d'escriptori: molt curts
so("sobre", .035, .24, (0, campana(1568, .032, 1, 8)), (0, clic(2100, .006, .12)))
so("escriptori", .1, .36, (0, paper(900, 2100, .075, .5, 1.6, rapid, 41)), (.018, campana(932.3, .075, .65)))
# gestor de fons: s'obre la barra inclinada i surten les targetes; passar-ne una; posar-lo
so("fons-obre", .54, .55, (0, paper(380, 1900, .34, .55, 1.7, llavor=51)),
   *[(.1 + i * .07, campana(f, .26, .3)) for i, f in enumerate((587.3, 880, 1174.7))])
so("fons-tanca", .32, .44, (0, paper(1700, 420, .24, .55, 1.7, llavor=52)), (.03, campana(880, .13, .25)), (.12, campana(587.3, .18, .3)))
so("fons-passa", .06, .34, (0, paper(2300, 1200, .045, .8, 2.2, rapid, 53)), (.004, campana(698.5, .052, .45)))
so("fons-posa", .42, .55, (0, clic(1200, .02, .3)), (.01, campana(784, .3, .8)), (.08, campana(1174.7, .33, .7)))
# paletes: cada llengüeta que passa i l'acord en triar-ne una
so("paleta-passa", .07, .32, (0, campana(1318.5, .065, .8, 8)), (0, clic(2600, .008, .15)))
so("paleta-posa", .56, .55, *[(i * .055, campana(f, .34, .75 - i * .08)) for i, f in enumerate((659.3, 830.6, 987.8, 1318.5))])
# obrir un terminal: dues tecles i un cursor que s'encén
so("terminal", .24, .46, (0, clic(1700, .018, .55, 61)), (.045, clic(2300, .018, .5, 62)), (.095, campana(880, .06, .45)), (.135, campana(1318.5, .1, .7)))
# tancar un terminal: el mateix d'obrir-lo, del revés
so("terminal-tanca", .22, .42, (0, campana(1318.5, .06, .55)), (.045, campana(880, .09, .6)), (.115, clic(2000, .018, .5, 63)), (.155, clic(1400, .018, .45, 64)))
# finestra que es fa més gran o més petita
so("amplia", .16, .4, (0, llisca(330, 740, .12, .45)), (.01, paper(800, 1900, .1, .3, 1.8, rapid, 71)), (.095, campana(987.8, .06, .4)))
so("redueix", .16, .38, (0, llisca(740, 330, .12, .45)), (.01, paper(1900, 800, .1, .3, 1.8, rapid, 72)), (.095, campana(587.3, .06, .4)))
# pàgines del panell: passar full endavant (entrar a música, temps…) i enrere (tornar als controls).
# Un sol gest curt i agut, com el flap del panell però més petit: un frec que puja (o baixa) i un toc sec al final
so("pagina", .11, .3, (0, paper(800, 2600, .075, .55, 1.8, rapid, 81)), (.068, clic(2000, .008, .4, 82)))
so("pagina-torna", .11, .28, (0, paper(2400, 750, .075, .55, 1.8, rapid, 83)), (.068, clic(1500, .008, .35, 84)))
# interruptors del panell (Wi-Fi, Bluetooth…): un clic net d'interruptor; encendre és més agut que apagar
so("commuta", .05, .3, (0, clic(2400, .01, .6, 85)), (.004, campana(1318.5, .04, .35, 10)))
so("commuta-off", .05, .28, (0, clic(1700, .01, .55, 86)), (.004, campana(987.8, .04, .3, 10)))
