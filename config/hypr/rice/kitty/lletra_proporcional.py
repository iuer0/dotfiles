# Watcher de kitty: la lletra s'encongeix en proporció a l'amplada de la finestra.
import os

from kitty.fast_data_types import get_options, get_os_window_size, os_window_font_size

AMPLADA_REF = 1560   # píxels lògics: a partir d'aquí, lletra normal (font_size)
MIDA_MINIMA = 7.0    # per sota d'això no es llegeix


def on_resize(boss, window, data):
    wid = window.os_window_id
    geo = get_os_window_size(wid)
    if not geo or geo['width'] <= 0:
        return
    base = get_options().font_size
    mida = base * min(1.0, geo['width'] / AMPLADA_REF)
    mida = max(MIDA_MINIMA, round(mida * 2) / 2)   # passos de mig punt
    actual = os_window_font_size(wid)
    if os.environ.get('LLETRA_DEBUG'):
        print(f"lletra: amplada={geo['width']} mida={actual}->{mida}", flush=True)
    if actual and abs(actual - mida) >= 0.25:
        boss._change_font_size({wid: mida})
