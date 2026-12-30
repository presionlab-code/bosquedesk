# Hace bosque.fnt, la letra del menú: Terminus negrita 8x16 (licencia OFL) en celdas de 26 de alto. Uso: python3 fuente.py
import gzip,os
os.chdir(os.path.dirname(os.path.abspath(__file__)));ALTO=26
d=gzip.open('terminus/ter-116b.psf.gz').read()
h,n=(4,16) if d[:2]==b'\x36\x04' else (int.from_bytes(d[8:12],'little'),int.from_bytes(d[20:24],'little'))
assert n==16
a=(ALTO-16)//2;f=[bytes(a)+d[h+i*16:h+i*16+16]+bytes(ALTO-16-a) for i in range(256)]
# Sin corchetes ni ramas: solo la sangría, como en el concepto
for i in (0x5b,0x5d,0xb3,0xc3,0xc0,0xc4,0x10): f[i]=bytes(ALTO)
open('bosque.fnt','wb').write(b''.join(f))
