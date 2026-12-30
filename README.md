<p align="center"><img src="docs/icono.png" alt="Un ciervo sobre una roca, con las montañas al atardecer" width="150"></p>

<h1 align="center">Bosquedesk</h1>

<p align="center">by <b>PRESIONLAB</b><br>
El mismo bosque desde que enciendes la computadora hasta que la apagas.<br>
Para <a href="https://omarchy.org"><b>Omarchy</b></a> · <a href="README.en.md">English</a></p>

<p align="center"><img src="docs/capturas/dia.webp" alt="El escritorio de día, al atardecer" width="100%"></p>
<p align="center"><img src="docs/capturas/noche.webp" alt="El escritorio de noche, al anochecer" width="100%"></p>

**En esta página:** [Por qué Omarchy](#por-qué-omarchy) · [Qué trae](#qué-trae) · [Instalar](#instalar) ·
[Actualizar y quitar](#actualizar-y-quitar) · [Ajustes](#ajustes) · [Si algo pasa](#si-algo-pasa) ·
[Por dentro](#por-dentro) · [Licencia](#licencia)

## Por qué Omarchy

Omarchy es el sistema operativo que uso y me gusta mucho. Es Arch Linux con Hyprland ya preparado: las
ventanas se acomodan solas en mosaico, casi todo se hace con el teclado y cada parte se puede cambiar.
Bosquedesk es mi manera de tenerlo: el sistema sigue siendo el mismo Omarchy, con otro paisaje y con las
ventanas siempre en mosaico.

Es un proyecto aparte, hecho por gusto, sin relación oficial con Omarchy. Si todavía no lo conoces,
empieza por [omarchy.org](https://omarchy.org).

## Qué trae

### Atardecer de día, anochecer de noche

El fondo cambia solo con la salida y la puesta del sol. Se calcula en tu computadora, sin internet, con la
ciudad de tu zona horaria.

### Hora, clima, calendario y ciudades en una sola ventana

Un botón en la barra en lugar de tres. Toca la hora y sale todo.

<p align="center"><img src="docs/capturas/hora.webp" alt="La ventana con la hora, el clima, el calendario y el reloj mundial" width="100%"></p>

- **Otra ciudad:** el **+** de «World clock». Para quitarla, pasa por encima y toca la **✕**.
- **Otro lugar para el clima:** toca su nombre.
- **Otro mes:** las flechas del calendario, o ← y → en el teclado.

### SUPER + Espacio: primero, solo el buscador

Escribe y los resultados salen debajo. Con la **flecha abajo** se abre el menú completo.

<p align="center">
  <img src="docs/capturas/buscador.webp" alt="Solo el buscador en el centro" width="49%">
  <img src="docs/capturas/menu.webp" alt="El menú completo" width="49%">
</p>

### El bloqueo

La hora va grande, detrás de las montañas y del ciervo.

<p align="center"><img src="docs/capturas/bloqueo.webp" alt="La pantalla de bloqueo" width="100%"></p>

### Íconos

36 íconos para las aplicaciones de Omarchy y las carpetas en naranja, todos dibujados para Bosquedesk. Las
demás aplicaciones conservan el suyo.

<p align="center"><img src="docs/capturas/iconos.webp" alt="Los íconos de Bosquedesk" width="85%"></p>

### Siempre mosaico (opcional)

- Todas las ventanas entran en el mosaico, también las que normalmente abren flotando.
- Sin dock y sin la barra de cerrar, agrandar y minimizar.
- Tocar un espacio de trabajo solo te lleva a él: no cambia su modo.
- Siguen encima el video flotante, tu cámara al grabar la pantalla y la vista previa de Archivos.
- Si un día necesitas una ventana suelta: **SUPER + T**.

### El arranque y el apagado (opcional)

Un paisaje quieto en el menú de arranque y en la contraseña del disco. Al entrar la contraseña, una luz
recorre las montañas por detrás del ciervo hasta que aparece el escritorio. Al apagar, anochece.

<p align="center"><img src="docs/capturas/arranque.webp" alt="La luz recorriendo las montañas durante el arranque" width="100%"></p>

## Instalar

Hace falta **Omarchy 4.6 o más nuevo**. En una terminal:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/presionlab-code/bosquedesk/main/instalar.sh)
```

Te pregunta qué quieres y guarda lo que tienes antes de cambiar nada.

<p align="center"><img src="docs/capturas/instalador.webp" alt="El instalador en la terminal" width="85%"></p>

| Parte | Viene marcada | Pide tu clave |
|---|---|---|
| Escritorio: tema, íconos, barra, menú, hora y bloqueo | siempre | no |
| Mosaico, sin dock ni barras de título | sí | no |
| Arranque y apagado | no | sí |

**Sobre el arranque:** cambia el menú de Limine y vuelve a armar la imagen con la que enciende la
computadora. Está hecho para el arranque normal de Omarchy y probado en una sola computadora, a 1920×1080.
Antes de ponerlo, ten una copia de lo importante. Si algo sale mal, entra por **Snapshots** en el menú de arranque
y quítalo.

Si ya habías hecho tu propia versión del menú, la barra, el reloj o el bloqueo de Omarchy, esa pieza no se toca.

Para escogerlo sin preguntas:

```bash
git clone https://github.com/presionlab-code/bosquedesk.git && cd bosquedesk
bash instalar.sh --si                # escritorio y mosaico
bash instalar.sh --sin-mosaico       # solo el escritorio
bash instalar.sh --todo              # también el arranque
```

Con `--caps-compose`, además, Bloq Mayús sirve de tecla *compose* en la contraseña del disco y el teclado
numérico siempre escribe números.

## Actualizar y quitar

En el menú de Omarchy: **Appearance → Bosquedesk → Update** o **Remove**. O en una terminal:

```bash
bosquedesk actualizar
bosquedesk quitar
```

Al quitarlo vuelven tu tema, tu barra, tu dock y tus modos de ventana, como estaban antes de instalar. La barra
que tenías con Bosquedesk se guarda en `~/.config/omarchy/shell.json.bosquedesk`.

## Ajustes

| Quiero… | Cómo |
|---|---|
| Ver a qué hora cambia el fondo | `bosquedesk cuando` |
| Usar el sol de otro lugar | `~/.config/bosquedesk.json` con `{"lat": 40.42, "lon": -3.70}` |
| Que una aplicación abra flotando | En `~/.config/hypr/hyprland.lua`, al final: `hl.window_rule({ match = { class = "^omacalc$" }, float = true })` |
| Quitar solo el mosaico | `bash ~/.local/share/bosquedesk/repo/instalar.sh --sin-mosaico` |
| Cambiar de tema un rato | Como siempre en Omarchy. Los íconos, la barra y los colores de la terminal vuelven a los tuyos |

## Si algo pasa

- **«Omarchy cambió menu: esa pieza se queda como viene»**: tu Omarchy es más nuevo que Bosquedesk. Todo lo
  demás funciona; esa parte se arregla con una actualización.
- **El instalador se detuvo**: dice por qué, y el detalle queda en `~/.local/state/bosquedesk/detalle.txt`.
- **Algo raro al encender**: `journalctl -b -t bosque-relevo` cuenta el paso del arranque al escritorio.
- **Quitar solo el arranque**: `sudo bash ~/.local/share/bosquedesk/repo/arranque/instalar.sh --quitar`

## Privacidad

Bosquedesk no recoge nada. El clima y la búsqueda de ciudades usan los mismos servicios que trae Omarchy.

## Por dentro

| Carpeta | Qué hay |
|---|---|
| `tema/` | Colores, fondos y las montañas recortadas para el bloqueo |
| `iconos/` | Íconos de Omarchy y carpetas |
| `extras/parches/` | Lo que cambia en el menú, los espacios de trabajo y el bloqueo de Omarchy |
| `extras/reloj/` | La ventana de hora, clima, calendario y ciudades |
| `extras/mosaico.lua` | Las reglas del mosaico |
| `extras/bin/` | El cambio de día y de noche, y el comando `bosquedesk` |
| `arranque/` | Menú de Limine, contraseña del disco, luz y apagado |
| `instalador/` | El paisaje que se ve al instalar |

Las piezas de Omarchy se copian de la versión que tengas y se les pone un parche encima: así conservan sus
arreglos. Para publicar una versión: sube el número de `VERSION`, guarda y haz push a `main`; de ahí lo toma **Update**.

## Licencia

Software libre bajo la **GNU GPL versión 3** ([LICENSE](LICENSE)). El nombre y el logo de PRESIONLAB son marca de
PRESIONLAB y no se deben modificar. Lo que viene de otros está en [LICENCIAS.md](LICENCIAS.md).

<p align="center">Hecho con gusto para <a href="https://omarchy.org">Omarchy</a> por <a href="https://github.com/indigo2121">@indigo2121</a> · PRESIONLAB</p>
