#!/usr/bin/env python3
"""Genera el tema de Kvantum CromVidre a partir de KvFlat (ve amb Kvantum).

El full d'estils del rice (rice/qt/crom.qss) ja vesteix botons, menús, camps i pestanyes per sobre de qualsevol estil.
Kvantum hi és pel que el full d'estils no toca: les files de les llistes que les aplicacions pinten soles (la barra de
llocs i la vista de fitxers del Dolphin) i el marc de la barra d'adreça. Aquí aquests elements es redibuixen com a la
resta del sistema: píndoles amb vora (blanca en passar-hi, l'accent quan estan triades). A més, les finestres tenen
el fons translúcid i Hyprland hi posa el desenfocament, però el text i les icones queden opacs.

Els colors són els de la paleta "posta": bin/paleta els recoloreja com la resta del rice.
  genera.py      escriu CromVidre/CromVidre.svg i CromVidre/CromVidre.kvconfig al costat d'aquest fitxer
"""
import os
import re
import xml.etree.ElementTree as ET

AQUI = os.path.dirname(os.path.realpath(__file__))
BASE = "/usr/share/Kvantum/KvFlat"
SURT = os.path.join(AQUI, "CromVidre")

# paleta posta (rice/paletes.json)
FONS, TEXT, ACCENT, FOSC, APAGAT = "#100c0a", "#f8e9dc", "#f2a66b", "#8c4a26", "#d6bba7"

F = 6           # mida dels cantons a l'SVG: la mateixa que el marc de [ItemView], perquè la vora quedi d'un píxel exacte
I = 8           # interior
SVG = "http://www.w3.org/2000/svg"
ET.register_namespace("", SVG)
for p, u in [("inkscape", "http://www.inkscape.org/namespaces/inkscape"), ("sodipodi", "http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd"),
             ("xlink", "http://www.w3.org/1999/xlink"), ("rdf", "http://www.w3.org/1999/02/22-rdf-syntax-ns#"),
             ("cc", "http://creativecommons.org/ns#"), ("dc", "http://purl.org/dc/elements/1.1/")]:
    ET.register_namespace(p, u)

# element -> (farciment, opacitat, vora, opacitat de la vora)
# Farciments opacs: Kvantum escala les nou peces per separat i, amb un farciment translúcid, les vores de les peces
# es dupliquen i es veuen com ratlles fines. Són els colors que donaven els translúcids sobre el panell fosc.
ESTATS = {
    "itemview-focused": ("#221d1a", 1, "#ffffff", .55),       # en passar-hi el ratolí
    "itemview-pressed": ("#7a4224", 1, ACCENT, 1.0),          # triat (l'accent fosc sobre el panell)
    "itemview-toggled": ("#5a311c", 1, ACCENT, .70),          # triat, amb la finestra sense focus
    "lineedit-normal": ("#0b0807", 1, "#ffffff", .25),
    "lineedit-focused": ("#0b0807", 1, "#ffffff", .85),
    # barres de progrés i la de l'espai del disc al Dolphin: com els controls de volum del panell (Fader.qml), un
    # canal fosc amb vora fina i el tros ple en el color del text
    "progress-normal": ("#0b0807", 1, "#ffffff", .30),
    "progress-pattern-normal": (TEXT, 1, TEXT, 1.0),
}


def peces(nom, x0, y0, fons, fa, vora, va, F=F):
    """les nou peces que Kvantum fa servir per a un element: interior, quatre costats i quatre cantons.
    F és la mida dels cantons a l'SVG: la que tindran a la pantalla, perquè la vora quedi d'un píxel"""
    g = ET.Element(f"{{{SVG}}}g", {"id": nom + "-grup"})
    W = 2 * F + I

    def el(tag, ident, **at):
        e = ET.SubElement(g, f"{{{SVG}}}{tag}", {k.replace("_", "-"): str(v) for k, v in at.items()})
        if ident:
            e.set("id", ident)
        return e

    def caixa(ident, x, y, w, h):     # el grup d'una peça; el rectangle invisible en marca la mida exacta
        p = ET.SubElement(g, f"{{{SVG}}}g", {"id": ident})
        # sense farciment ni vora: amb fill-opacity="0" Kvantum el pintava negre (quadrats foscos als cantons)
        ET.SubElement(p, f"{{{SVG}}}rect", {"x": str(x), "y": str(y), "width": str(w), "height": str(h), "fill": "none", "stroke": "none"})
        return p

    def sub(p, tag, **at):
        return ET.SubElement(p, f"{{{SVG}}}{tag}", {k.replace("_", "-"): str(v) for k, v in at.items()})

    # interior
    # Cada peça s'estén B cap a les seves veïnes (no cap a fora): amb l'escala 1,25 les juntes cauen entre píxels i,
    # sense solapar-se, s'hi veia el fons com una línia fosca. El rectangle de mida continua marcant la peça exacta.
    B = 1.2
    p = caixa(nom, x0 + F, y0 + F, I, I)
    sub(p, "rect", x=x0 + F - B, y=y0 + F - B, width=I + 2 * B, height=I + 2 * B, fill=fons, fill_opacity=fa)
    # costats: el farciment i, a la vora de fora, una línia d'un píxel
    for costat, (x, y, w, h), (lx, ly, lw, lh) in [
        ("top", (x0 + F, y0, I, F), (x0 + F, y0, I, 1)),
        ("bottom", (x0 + F, y0 + F + I, I, F), (x0 + F, y0 + W - 1, I, 1)),
        ("left", (x0, y0 + F, F, I), (x0, y0 + F, 1, I)),
        ("right", (x0 + F + I, y0 + F, F, I), (x0 + W - 1, y0 + F, 1, I)),
    ]:
        p = caixa(f"{nom}-{costat}", x, y, w, h)
        # el farciment, a tota la peça; i el solapament: cap a l'interior (endins) i cap als cantons (al llarg), però
        # deixant lliure la franja de la vora, que s'allarga igual perquè no hi quedi cap buit
        sub(p, "rect", x=x, y=y, width=w, height=h, fill=fons, fill_opacity=fa)
        if costat in ("top", "bottom"):
            fy = y + 1.5 if costat == "top" else y - B
            sub(p, "rect", x=x - B, y=fy, width=w + 2 * B, height=h - 1.5 + B, fill=fons, fill_opacity=fa)
            sub(p, "rect", x=lx - B, y=ly, width=lw + 2 * B, height=lh, fill=vora, fill_opacity=va)
        else:
            fx = x + 1.5 if costat == "left" else x - B
            sub(p, "rect", x=fx, y=y - B, width=w - 1.5 + B, height=h + 2 * B, fill=fons, fill_opacity=fa)
            sub(p, "rect", x=lx, y=ly - B, width=lw, height=lh + 2 * B, fill=vora, fill_opacity=va)
    # cantons: un quart de cercle de radi F, amb l'arc de la vora
    for cantó, (cx, cy), (ax, ay), (bx, by), sweep in [
        ("topleft", (x0 + F, y0 + F), (x0, y0 + F), (x0 + F, y0), 1),
        ("topright", (x0 + F + I, y0 + F), (x0 + F + I, y0), (x0 + W, y0 + F), 1),
        ("bottomright", (x0 + F + I, y0 + F + I), (x0 + W, y0 + F + I), (x0 + F + I, y0 + W), 1),
        ("bottomleft", (x0 + F, y0 + F + I), (x0 + F, y0 + W), (x0, y0 + F + I), 1),
    ]:
        x, y = min(cx, ax, bx), min(cy, ay, by)
        p = caixa(f"{nom}-{cantó}", x, y, F, F)
        sub(p, "path", d=f"M {cx},{cy} L {ax},{ay} A {F},{F} 0 0 {sweep} {bx},{by} Z", fill=fons, fill_opacity=fa)
        # el solapament cap als dos costats veïns: una franja a cada costat interior, sense tocar la vora de fora
        sx, sy = (1 if cx > x + F / 2 else -1), (1 if cy > y + F / 2 else -1)     # cap on queda l'interior
        ex = cx if sx > 0 else cx - B
        ey = cy if sy > 0 else cy - B
        sub(p, "rect", x=ex, y=min(cy, cy - sy * (F - 1.5)), width=B, height=F - 1.5 + B, fill=fons, fill_opacity=fa)
        sub(p, "rect", x=min(cx, cx - sx * (F - 1.5)), y=ey, width=F - 1.5 + B, height=B, fill=fons, fill_opacity=fa)
        r = F - .5
        # l'arc de la vora, mig píxel cap endins
        def cap_dins(px, py):
            dx, dy = px - cx, py - cy
            d = (dx * dx + dy * dy) ** .5 or 1
            return cx + dx / d * r, cy + dy / d * r
        (a2x, a2y), (b2x, b2y) = cap_dins(ax, ay), cap_dins(bx, by)
        sub(p, "path", d=f"M {a2x},{a2y} A {r},{r} 0 0 {sweep} {b2x},{b2y}", fill="none", stroke=vora, stroke_opacity=va, stroke_width=1)
    return g


def ataronja(c):
    """un blau (to entre 180° i 240°) passa al to de l'accent posta amb la mateixa lluminositat; la resta, igual"""
    import colorsys
    r, g, b = (int(c[i:i + 2], 16) / 255 for i in (0, 2, 4))
    h, l, s = colorsys.rgb_to_hls(r, g, b)
    if not (180 / 360 <= h <= 240 / 360 and s > .2):
        return c
    r, g, b = colorsys.hls_to_rgb(26 / 360, l, max(s, .75))
    return "%02x%02x%02x" % tuple(round(x * 255) for x in (r, g, b))


def svg():
    arbre = ET.parse(os.path.join(BASE, "KvFlat.svg"))
    arrel = arbre.getroot()
    treure = tuple(ESTATS) + ("itemview-normal", "lineedit-disabled", "progress-pattern-disabled")
    pares = {c: p for p in arrel.iter() for c in p}
    for e in list(arrel.iter()):
        i = e.get("id", "")
        if any(i == t or i.startswith(t + "-") for t in treure) and e in pares:
            pares[e].remove(e)
    # els elements nous, en una filera a sota de tot
    y0 = 3000
    for n, nom in enumerate(ESTATS):
        # els camps són píndoles (frame.expansion=30 a [LineEdit]): cantons de 15
        mida = 15 if nom.startswith("lineedit") else 7 if nom.startswith("progress") else F      # = el marc a la pantalla
        arrel.append(peces(nom, 40 + n * 60, y0, *ESTATS[nom], F=mida))
    # la resta d'elements de KvFlat (barres de progrés, caselles, controls lliscants…) tenen l'accent blau: al taronja posta
    for e in arrel.iter():
        for at in ("style", "fill", "stroke", "stop-color", "flood-color"):
            v = e.get(at)
            if v:
                e.set(at, re.sub(r"#([0-9a-fA-F]{6})\b", lambda m: "#" + ataronja(m[1]), v))
    os.makedirs(SURT, exist_ok=True)
    arbre.write(os.path.join(SURT, "CromVidre.svg"), xml_declaration=True, encoding="utf-8")


def kvconfig():
    t = open(os.path.join(BASE, "KvFlat.kvconfig"), encoding="utf-8").read()
    t = t.replace("author=Tsu Jan", "author=Tsu Jan (KvFlat); retocat per al rice crom fosc")
    t = t.replace("comment=A dark flat theme inspired by Breeze", "comment=CromVidre: KvFlat amb les llistes i els camps del rice, fons translúcid")
    general = {
        "translucent_windows": "true",       # el fons de les finestres translúcid; Hyprland hi desenfoca el que hi ha darrere
        "reduce_window_opacity": "18",
        "blurring": "false",                 # ja ho fa Hyprland
        "popup_blurring": "false",
        # aplicacions que s'han de quedar opaques (vídeo, imatge, màquines virtuals)
        "opaque": "kaffeine,kmplayer,subtitlecomposer,kdenlive,vlc,avidemux,avidemux2_qt4,avidemux3_qt4,avidemux3_qt5,kamoso,QtCreator,VirtualBox,VirtualBoxVM,trojita,dragon,digikam,lyx,krita,obs,smplayer,mpv,gimp,shotcut",
    }
    for k, v in general.items():
        if re.search(rf"(?m)^{k}=", t):
            t = re.sub(rf"(?m)^{k}=.*$", f"{k}={v}", t)
        else:
            t = t.replace("[%General]\n", f"[%General]\n{k}={v}\n", 1)
    colors = {
        "window.color": FONS, "base.color": "#0b0807", "alt.base.color": "#15100d", "button.color": "#1c1714",
        "light.color": "#2a221e", "mid.light.color": "#221b18", "dark.color": "#050403", "mid.color": "#171210",
        "highlight.color": FOSC, "inactive.highlight.color": "#6a3a20", "text.color": TEXT, "window.text.color": TEXT,
        "button.text.color": TEXT, "disabled.text.color": "#8c7f76", "tooltip.text.color": TEXT,
        "highlight.text.color": "#ffffff", "link.color": ACCENT, "link.visited.color": "#e0a99a",
    }
    for k, v in colors.items():
        t = re.sub(rf"(?m)^{re.escape(k)}=.*$", f"{k}={v}", t)
    # els textos de les seccions (KvFlat els fa blancs o blau cel en passar-hi): els de la paleta
    t = re.sub(r"(?m)^(text\.(?:normal|focus|press|toggle)\.color)=.*$", lambda m: f"{m[1]}={TEXT}", t)
    # files de llista i camps arrodonits: els cantons poden créixer fins a la meitat d'aquesta mida
    def secció(nom, claus):
        nonlocal t
        m = re.search(rf"(?ms)^\[{nom}\]\n(.*?)(?=^\[|\Z)", t)
        if not m:                            # la secció no hi és: s'afegeix al final
            t = t.rstrip("\n") + f"\n\n[{nom}]\n"
            m = re.search(rf"(?ms)^\[{nom}\]\n(.*?)(?=^\[|\Z)", t)
        cos = m[1]
        for k, v in claus.items():
            if re.search(rf"(?m)^{re.escape(k)}=", cos):
                cos = re.sub(rf"(?m)^{re.escape(k)}=.*$", f"{k}={v}", cos)
            else:
                cos = cos.rstrip("\n") + f"\n{k}={v}\n"
        t = t[:m.start(1)] + cos + t[m.end(1):]
    secció("ItemView", {"frame.top": "6", "frame.bottom": "6", "frame.left": "6", "frame.right": "6",
                        "text.margin.left": "6", "text.margin.right": "6"})
    secció("Focus", {"frame": "false"})       # sense el requadre de punts del focus
    secció("LineEdit", {"frame.expansion": "30"})
    # píndoles: marc de 7 a dalt i a baix (una barra de 14 queda rodona del tot)
    secció("Progressbar", {"frame": "true", "frame.top": "7", "frame.bottom": "7", "frame.left": "7", "frame.right": "7"})
    secció("ProgressbarContents", {"frame.top": "7", "frame.bottom": "7", "frame.left": "7", "frame.right": "7"})
    open(os.path.join(SURT, "CromVidre.kvconfig"), "w", encoding="utf-8").write(t)


if __name__ == "__main__":
    svg()
    kvconfig()
    print("fet:", SURT)
