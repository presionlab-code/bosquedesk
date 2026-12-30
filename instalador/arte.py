"""Convierte el paisaje de noche en cuadritos de terminal, un archivo por ancho. Uso: arte.py paisaje.png frente.png bosque.script salida/"""
import re, subprocess, sys
fondo, frente, guion, sal = sys.argv[1:]
alto_corte = 760  # de 1080: arriba el cielo, abajo los pinos oscuros que no hacen falta
desde = 190
cresta = [int(y) for _, y in sorted((int(i), y) for i, y in re.findall(r"cresta\[(\d+)\] = (\d+);", open(guion).read()))]
def rgb(f, w, h, canal):
    return subprocess.run(["magick", f, "-crop", f"1920x{alto_corte}+0+{desde}", "+repage", "-filter", "Lanczos", "-resize", f"{w}x{h}!", "-depth", "8", canal + ":-"], check=True, capture_output=True).stdout
for w in (160, 128, 96, 72, 48):
    filas = round(w * alto_corte / 1920 / 2); h = filas * 2; d = rgb(fondo, w, h, "rgb"); out = []
    p = lambda x, y: "%d;%d;%d" % tuple(d[(y * w + x) * 3:(y * w + x) * 3 + 3])
    for f in range(filas):
        l = ""; antes = None
        for x in range(w):
            c = (p(x, 2 * f), p(x, 2 * f + 1))
            if c != antes: l += f"\033[38;2;{c[0]};48;2;{c[1]}m"; antes = c
            l += "▀"
        out.append(l + "\033[0m")
    open(f"{sal}/noche-{w}.ans", "w").write("\n".join(out) + "\n")
    # Por dónde pasa la luz: fila de cada columna, o 0 si el ciervo o los pinos la tapan
    al = rgb(frente, w, h, "rgba"); camino = []
    for x in range(w):
        y = cresta[min(len(cresta) - 1, round(x * 1920 / w / 12))]; py = min(h - 1, max(0, round((y - desde) * h / alto_corte)))
        tapa = al[(py * w + x) * 4 + 3] > 128
        camino.append(0 if tapa else py // 2 + 1)
    open(f"{sal}/noche-{w}.luz", "w").write(" ".join(map(str, camino)) + "\n")
