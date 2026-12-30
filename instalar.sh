#!/usr/bin/env bash
# Bosquedesk by PRESIONLAB, para Omarchy.
#   bash instalar.sh                 pregunta qué poner y lo instala
#   bash instalar.sh --actualizar    trae lo nuevo y lo vuelve a poner
#   bash instalar.sh --quitar        lo quita y deja todo como estaba
#   --todo · --sin-mosaico · --con-arranque     sin preguntas
#   --caps-compose    con el arranque: Bloq Mayús = tecla compose en la contraseña del disco
set -u; umask 022; : "${HOME:?}"
URL=https://github.com/presionlab-code/bosquedesk.git
C="$HOME/.local/share/bosquedesk"; R="$C/repo"; G="$HOME/.local/state/bosquedesk"; BIN="$HOME/.local/bin"; U="$HOME/.config/systemd/user"
O="$HOME/.config/omarchy"; P="$O/plugins"; J="$O/shell.json"; H="$HOME/.config/hypr"; M="$O/extensions/omarchy-menu.jsonc"; MD="$HOME/.local/state/omarchy/workspace-layouts"
YO=${USER:-$(id -un)}; MODO=instalar; PREG=1; MOS=1; ARR=0; CAPS=""
case ${BOSQUEDESK_IDIOMA:-${LANG:-}} in es*) I=0;; *) I=1;; esac
t() { if [[ $I == 0 ]]; then printf '%s' "$1"; else printf '%s' "$2"; fi; }
for a in "$@"; do case $a in
  --actualizar) MODO=actualizar;; --quitar) MODO=quitar;; --todo) PREG=0; ARR=1;; --sin-mosaico) PREG=0; MOS=0;; --con-arranque) PREG=0; ARR=1;; --si) PREG=0;; --caps-compose) CAPS=--caps-compose;;
  *) sed -n '2,7s/^# \?//p' "$0" 2>/dev/null; exit 1;; esac; done
aqui="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd)"

# ---------- lo que hace falta ----------
no() { printf '\n  ✗ %s\n\n' "$1" >&2; exit 1; }
[[ $(id -u) != 0 || -n ${BOSQUEDESK_PRUEBA:-} ]] || no "$(t "Córrelo con tu usuario, sin sudo: la clave la pide cuando haga falta" "Run it as your own user, without sudo: it asks for the password when it needs it")"
command -v omarchy >/dev/null && [[ -d ${OMARCHY_PATH:=/usr/share/omarchy} ]] || no "$(t "Bosquedesk es para Omarchy, y aquí no lo encuentro (https://omarchy.org)" "Bosquedesk is made for Omarchy, which I can't find here (https://omarchy.org)")"
export OMARCHY_PATH; ver=$(omarchy version 2>/dev/null); ver=${ver%%-*}
[[ $MODO == quitar || $(printf '%s\n' 4.6 "$ver" | sort -V | head -1) == 4.6 ]] || no "$(t "Hace falta Omarchy 4.6 o más nuevo (tienes $ver). Corre: omarchy update" "Omarchy 4.6 or newer is needed (you have $ver). Run: omarchy update")"
for x in git jq patch python3; do command -v $x >/dev/null || no "$(t "Falta $x. Ponlo con: omarchy pkg add $x" "$x is missing. Add it with: omarchy pkg add $x")"; done

# ---------- traer Bosquedesk ----------
if [[ $MODO == actualizar && -d $R/.git && -z ${BOSQUEDESK_YA:-} ]]; then
  antes=$(<"$R/VERSION"); echo "  $(t "Buscando lo nuevo…" "Looking for updates…")"
  git -C "$R" pull -q --ff-only || no "$(t "No pude traer lo nuevo. ¿Hay internet?" "I couldn't get the update. Is there an internet connection?")"
  echo "  Bosquedesk $antes → $(<"$R/VERSION")"; BOSQUEDESK_YA=1 exec bash "$R/instalar.sh" "$@"
elif [[ $MODO != quitar && $aqui != "$R" ]]; then
  mkdir -p "$C"; rm -rf "${C:?}/repo.nuevo"
  if [[ -f $aqui/tema/colors.toml ]]; then cp -r "$aqui" "$C/repo.nuevo"
  else echo "  $(t "Trayendo Bosquedesk…" "Getting Bosquedesk…")"; git clone -q --depth 1 "$URL" "$C/repo.nuevo" || no "$(t "No pude traer Bosquedesk. ¿Hay internet?" "I couldn't get Bosquedesk. Is there an internet connection?")"; fi
  rm -rf "${C:?}/repo"; mv "$C/repo.nuevo" "$R"; exec bash "$R/instalar.sh" "$@"
fi
T=$(mktemp -d) || exit 1; REG=$T/detalle; : >"$REG"; TR=""

# ---------- la pantalla: el bosque de noche y una luz que recorre las montañas ----------
E=$'\033'; LLENA=0; FON="$E[0;48;2;11;3;18m"; CLA="$E[38;2;255;239;223m"; APA="$E[38;2;160;122;140m"; NAR="$E[38;2;255;106;69m"
tty_si() { { : </dev/tty; } 2>/dev/null && [[ -t 1 ]]; }
abre() { [[ $LLENA == 0 ]] || return 0; tty_si && [[ -z ${NO_COLOR:-} && ${TERM:-dumb} != @(dumb|linux|vt*) ]] || return 0
  ANTES=$(stty -g </dev/tty); pinta || return 0; LLENA=1; stty -echo -icanon min 1 time 0 </dev/tty; }
pinta() { local w n l AL AN; read -r AL AN < <(stty size </dev/tty); AR=""
  for w in 160 128 96 72 48; do n=$(wc -l <"$R/instalador/noche-$w.ans"); (( w <= AN && n + 11 <= AL )) && { AR=$w; FI=$n; break; }; done
  [[ -n $AR ]] || return 1; CX=$(((AN - AR) / 2)); CY=$(((AL - FI - 11) / 2)); TX=$((CX + 3)); TY=$((CY + FI + 2))
  printf '%s' "$E[?1049h$E[?25l$FON$E[2J"; n=1; while IFS= read -r l; do printf '%s' "$E[$((CY + n));$((CX + 1))H$l"; n=$((n + 1)); done <"$R/instalador/noche-$AR.ans"
  read -ra LUZ <"$R/instalador/noche-$AR.luz"; X=0
  en 0 0; printf '%s' "$E[1m${CLA}Bosquedesk$E[22m  ${APA}by $E[1m${CLA}PRESION$E[38;2;255;18;18mLAB$E[22m  $APA$(t "para Omarchy" "for Omarchy")"; }
en() { printf '%s' "$E[$((TY + $1));$((TX + $2))H$FON"; }
cierra() { [[ $LLENA == 1 ]] || return 0; LLENA=0; printf '%s' "$E[0m$E[?25h$E[?1049l"; stty "$ANTES" </dev/tty; }
sale() { cierra; [[ -z $TR ]] || kill "$TR" 2>/dev/null; rm -rf "${T:?}"; }
trap sale EXIT; trap 'exit 130' INT TERM HUP
camina() { local k f; for k in 1 2; do f=${LUZ[$X]:-0}; (( f )) && printf '%s' "$E[$((CY + f));$((CX + X + 1))H$E[0;1;38;2;255;190;120;48;2;90;30;50m━"; X=$((X + 1)); (( X < AR )) || { X=0; apaga; }; done; }
apaga() { local n=1 l; while IFS= read -r l; do printf '%s' "$E[$((CY + n));$((CX + 1))H$l"; n=$((n + 1)); done <"$R/instalador/noche-$AR.ans"; }
PASOS=(); HECHO=0
lista() { local n=0 p; for p in "${PASOS[@]}"; do en $((2 + n)) 0; if (( n < HECHO )); then printf '%s' "$E[38;2;163;191;107m✓ $CLA$p"; elif (( n == HECHO )); then printf '%s' "$NAR› $E[1m$CLA$p$E[22m"; else printf '%s' "$APA  $p"; fi; en $((2 + n)) 14; printf '%s' "$APA"; if (( n == HECHO )); then printf '%-28.28s' "${1:-}"; else printf '%28s' ''; fi; n=$((n + 1)); done; }
di() { printf '%s' "$1" >"$T/nota"; echo "· $1" >>"$REG"; }
falla() { printf '%s' "$1" >"$T/error"; exit 1; }
paso() { local r m k; rm -f "${T:?}/error" "${T:?}/nota"
  if [[ $LLENA == 1 ]]; then ( trap - EXIT; "$2" ) >>"$REG" 2>&1 & TR=$!; k=0; while kill -0 $TR 2>/dev/null || (( k < 12 )); do lista "$(cat "$T/nota" 2>/dev/null)"; camina; sleep .05; k=$((k + 1)); done; wait $TR; r=$?; TR=""
  else printf '  · %s…\n' "$1"; ( trap - EXIT; "$2" ) >>"$REG" 2>&1; r=$?; fi
  if [[ $r == 0 ]]; then HECHO=$((HECHO + 1)); [[ $LLENA == 1 ]] || printf '  ✓ %s\n' "$1"; return 0; fi
  m=$(cat "$T/error" 2>/dev/null); cierra; mkdir -p "$G"; cp "$REG" "$G/detalle.txt"; printf '\n  ✗ %s\n' "${m:-$(t "No se pudo terminar" "Could not finish"): $1}" >&2; tail -6 "$REG" | sed 's/^/    /' >&2; printf '  %s\n\n' "$(t "El detalle quedó en" "Details are in") $G/detalle.txt" >&2; exit 1; }

# ---------- qué se pone ----------
elige() { local k x v n r; while :; do n=0; for x in "$(t "Escritorio: tema, íconos, barra, menú y hora" "Desktop: theme, icons, bar, menu, clock")|1" "$(t "Siempre mosaico, sin dock ni títulos" "Always tiling, no dock or title bars")|$MOS" "$(t "Arranque y apagado (pide tu clave)" "Boot and shutdown (your password)")|$ARR"; do
      en $((2 + n)) 0; v=${x##*|}; if [[ $v == 1 ]]; then printf '%s' "$NAR●"; else printf '%s' "$APA○"; fi; printf '%s' "$CLA $((n + 1)) ${x%|*}"; n=$((n + 1)); done
    en 6 0; printf '%s' "$APA$(t "2 y 3 cambian · Enter instala · Q sale" "2, 3 toggle · Enter installs · Q quits")"
    while k=x; IFS= read -rsn1 -t .07 k </dev/tty; r=$?; (( r > 128 )); do camina; done
    case $k in 2) MOS=$((1 - MOS));; 3) ARR=$((1 - ARR));; q|Q) exit 0;; "") break;; esac; done
  for n in 2 3 4 6; do en $n 0; printf '%*s' $((AR - 3)) ''; done; }
pregunta() { local r; printf '\n  Bosquedesk by PRESIONLAB\n\n'; read -rp "  $(t "¿Todas las ventanas en mosaico, sin dock? [S/n]" "Every window tiled, no dock? [Y/n]") " r </dev/tty; [[ $r == [nN]* ]] && MOS=0
  read -rp "  $(t "¿También el arranque y el apagado? Pide tu clave [s/N]" "Boot and shutdown too? Asks for your password [y/N]") " r </dev/tty; [[ $r == [sSyY]* ]] && ARR=1; return 0; }

# ---------- los pasos ----------
nota() { echo "$1" >>"$T/notas"; echo "! $1"; }
nuestra() { grep -qxF "$1" "$G/piezas" 2>/dev/null; }
# pieza id archivo-de-Omarchy parche: copia la de Omarchy y le pone lo de Bosquedesk. Si tú ya tenías una tuya, no se toca.
pieza() { local id=$1 f=$OMARCHY_PATH/shell/plugins/$2 par=$3 d="$P/$YO.$1" n; n=$(basename "$f")
  if [[ -d $d ]] && ! nuestra "$id"; then nota "$(t "Tu propia versión de $id se quedó como estaba" "Your own $id was left as it was")"; return 0; fi
  if [[ -n $par ]] && ! patch -s -F2 -o "$T/$n" "$f" "$R/extras/parches/$par"; then nota "$(t "Omarchy cambió $id: esa pieza se queda como viene" "Omarchy changed $id: that piece stays stock")"; return 0; fi
  [[ -d $d ]] || { PATH="$T/calla:$PATH" omarchy plugin clone "omarchy.$id" || falla "$(t "No pude copiar la pieza $id de Omarchy" "Could not clone Omarchy's $id")"; echo "$id" >>"$G/piezas"; }
  [[ -z $par ]] || install -m644 "$T/$n" "$d/$n"; }
bloque() { # archivo-jsonc trozos...: los pone entre marcas al principio, para que lo tuyo mande
  local f=$1; shift; [[ -f $f ]] || { mkdir -p "$(dirname "$f")"; echo '{}' >"$f"; }
  python3 -I - "$f" "$@" <<'Y'
import json, re, sys
f, *trozos = sys.argv[1:]; t = open(f).read()
t = re.sub(r"\n  // >>> Bosquedesk.*?// <<< Bosquedesk[^\n]*", "", t, flags=re.S)
def limpio(s):  # sin comentarios, respetando los textos
    return re.sub(r'"(?:\\.|[^"\\])*"|//[^\n]*|/\*.*?\*/', lambda m: m[0] if m[0][0] == '"' else " " * len(m[0]), s, flags=re.S)
def lee(s): return json.loads(re.sub(r",(\s*[}\]])", r"\1", limpio(s)))
antes = lee(t)
if trozos:
    i = limpio(t).index("{") + 1; b = "".join(open(x).read() for x in trozos).rstrip()
    if not antes: b = b.rstrip(",")
    t = t[:i] + "\n  // >>> Bosquedesk\n" + b + "\n  // <<< Bosquedesk" + t[i:]
    despues = lee(t); assert all(despues[k] == v for k, v in antes.items())
open(f, "w").write(t)
Y
}
carga() { grep -qF "require(\"hypr.$1\")" "$H/hyprland.lua" || printf '\n-- Bosquedesk\nrequire("hypr.%s")\n' "$1" >>"$H/hyprland.lua"; }
descarga() { python3 -I - "$H/hyprland.lua" "$1" <<'Y'
import sys
f, n = sys.argv[1:]; t = open(f).read(); q = '\n-- Bosquedesk\nrequire("hypr.%s")\n' % n
if q in t: open(f, "w").write(t.replace(q, ""))
Y
  rm -f "${H:?}/${1:?}.lua"; }
guarda() { [[ -f $G/antes/listo ]] && return 0; mkdir -p "$G/antes"; di "$(t "Guardando lo que tienes" "Saving what you have")"
  cp "$HOME/.local/state/omarchy/current/theme.name" "$G/antes/tema" || return 1; [[ ! -f $J ]] || cp -L "$J" "$G/antes/shell.json" || return 1
  [[ ! -d $MD ]] || cp -r "$MD" "$G/antes/modos"; omarchy dock visibility >"$G/antes/dock"; touch "$G/antes/listo"; }
escritorio() { guarda || falla "$(t "No pude guardar lo que tienes; no toqué nada" "Could not save your setup; nothing was changed")"; [[ -f $H/hyprland.lua ]] || falla "$(t "No encuentro ~/.config/hypr/hyprland.lua" "~/.config/hypr/hyprland.lua not found")"
  di "$(t "Tema, íconos y letra" "Theme, icons and font")"; local n
  mkdir -p "$BIN" "$U" "$O/themes" "$O/icons/bosquedesk" "$HOME/.local/share/icons" "$HOME/.local/share/fonts/bosquedesk"
  rm -rf "${O:?}/themes/bosquedesk" "${HOME:?}/.local/share/icons/Bosquedesk"; cp -r "$R/tema" "$O/themes/bosquedesk"; cp "$R"/iconos/omarchy/*.svg "$O/icons/bosquedesk/"; cp -r "$R/iconos/gtk/Bosquedesk" "$HOME/.local/share/icons/"
  cp "$R"/extras/fuentes/*.ttf "$HOME/.local/share/fonts/bosquedesk/"; fc-cache -f "$HOME/.local/share/fonts/bosquedesk"; install -m755 "$R"/extras/bin/bosquedesk{,-cielo,-cambia} "$BIN/"
  mkdir -p "$T/calla"; ln -sf /usr/bin/true "$T/calla/omarchy-notification-send" # clonar avisa cuatro veces en pantalla
  di "$(t "Barra, menú y hora" "Bar, menu and clock")"; touch "$G/piezas"; pieza menu menu/Menu.qml Menu.patch; pieza lock lock/LockView.qml LockView.patch; pieza workspaces bar/widgets/Workspaces.qml Workspaces.patch; pieza clock panels/clock/Panel.qml ""
  if nuestra clock; then cp "$R"/extras/reloj/* "$P/$YO.clock/"; install -m644 "$R/extras/bosquedesk.lua" "$H/"; carga bosquedesk; fi
  n=$(jq --arg u "$YO" --argjson menu "$(nuestra menu && echo true || echo false)" --argjson reloj "$(nuestra clock && echo true || echo false)" -f "$R/extras/barra.jq" "$J") && [[ -n $n ]] && printf '%s\n' "$n" >"$J"
  di "$(t "De día y de noche" "Day and night")"; cp "$R"/extras/systemd/* "$U/"; systemctl --user daemon-reload; systemctl --user enable --now bosquedesk-cielo.timer
  omarchy hook install theme-set "$R/extras/bin/20-bosquedesk" || falla "$(t "No pude poner el cambio automático" "Could not install the theme hook")"
  local b=("$R/extras/menu.jsonc"); [[ $MOS == 0 ]] || b+=("$R/extras/menu-mosaico.jsonc"); bloque "$M" "${b[@]}" || nota "$(t "No entendí tu omarchy-menu.jsonc: Bosquedesk no sale en el menú" "Could not read your omarchy-menu.jsonc: Bosquedesk is not in the menu")"
  di "$(t "Aplicando el tema" "Applying the theme")"; omarchy theme set bosquedesk || falla "$(t "Omarchy no pudo aplicar el tema" "Omarchy could not apply the theme")"; timeout 20 omarchy restart shell; return 0; }
mosaico() { if [[ $MOS == 1 ]]; then di "$(t "Todo en mosaico" "Everything tiled")"; install -m644 "$R/extras/mosaico.lua" "$H/bosquedesk-mosaico.lua"; carga bosquedesk-mosaico; omarchy dock visibility off
    rm -f "${MD:?}"/*.lua; echo 1 >"$G/mosaico"
  elif [[ -f $G/mosaico ]]; then sin_mosaico; fi
  local e; hyprctl reload >/dev/null; sleep 1; e=$(hyprctl configerrors 2>/dev/null | grep -v '^ *$' | head -3); [[ -z $e ]] || nota "Hyprland: $e"; return 0; }
sin_mosaico() { descarga bosquedesk-mosaico; omarchy dock visibility "$(cat "$G/antes/dock" 2>/dev/null || echo hidden)"; cp "$G/antes/modos/"*.lua "$MD/" 2>/dev/null; rm -f "${G:?}/mosaico"; }
huella() { (cd "$R/arranque" && find . -type f | sort | xargs sha256sum | sha256sum); }
arranque() { di "$(t "Tarda alrededor de un minuto" "This takes about a minute")"; sudo -n bash "$R/arranque/instalar.sh" $CAPS || falla "$(t "El arranque no se pudo cambiar" "Could not change the boot screens")"; huella >"$G/arranque"; }

quita() { local tema x r; [[ -f $G/antes/listo ]] || no "$(t "Bosquedesk no está instalado aquí" "Bosquedesk is not installed here")"
  if tty_si; then read -rp "  $(t "¿Quitar Bosquedesk y volver a lo de antes? [s/N]" "Remove Bosquedesk and go back to what you had? [y/N]") " r </dev/tty; [[ $r == [sSyY]* ]] || exit 0; fi
  if [[ -f $G/arranque ]]; then echo "  $(t "El arranque de antes (pide tu clave)…" "Previous boot screens (asks for your password)…")"; sudo bash "$R/arranque/instalar.sh" --quitar || no "$(t "No pude devolver el arranque; no quité nada más" "Could not restore the boot screens; nothing else was removed")"; fi
  systemctl --user disable --now bosquedesk-cielo.timer 2>/dev/null
  tema=$(<"$G/antes/tema"); [[ -d $O/themes/$tema || -d $OMARCHY_PATH/themes/$tema ]] || tema=tokyo-night
  if [[ $(<"$HOME/.local/state/omarchy/current/theme.name") == bosquedesk ]]; then omarchy theme set "$tema"; "$BIN/bosquedesk-cambia" salir; fi
  [[ ! -f $G/mosaico ]] || sin_mosaico; descarga bosquedesk; bloque "$M"
  while read -r x; do omarchy plugin remove "$YO.$x" --yes; rm -rf "${P:?}/.$YO.${x:?}.bak."*; done <"$G/piezas"
  if [[ -f $G/antes/shell.json ]]; then cp "$J" "$J.bosquedesk"; cp "$G/antes/shell.json" "$J"; fi
  rm -rf "${O:?}/themes/bosquedesk" "${O:?}/icons/bosquedesk" "${HOME:?}/.local/share/icons/Bosquedesk" "${HOME:?}/.local/share/fonts/bosquedesk"
  rm -f "${O:?}/hooks/theme-set.d/20-bosquedesk" "${U:?}"/bosquedesk-cielo.{service,timer} "${BIN:?}"/bosquedesk{,-cielo,-cambia}
  rm -rf "${HOME:?}/.local/state/bosquedesk" "${HOME:?}/.local/share/bosquedesk"; systemctl --user daemon-reload; hyprctl reload >/dev/null; timeout 20 omarchy restart shell
  printf '\n  ✓ %s\n\n' "$(t "Bosquedesk quitado: todo quedó como estaba. Tu barra de ahora se guardó en shell.json.bosquedesk" "Bosquedesk removed: everything is back. Your current bar was saved as shell.json.bosquedesk")"; exit 0; }

[[ $MODO != quitar ]] || quita
if [[ $MODO == actualizar ]]; then PREG=0; [[ -f $G/mosaico ]] || MOS=0; [[ -f $G/arranque && $(<"$G/arranque") != "$(huella)" ]] && ARR=1; fi # el arranque solo si cambió
if [[ $PREG == 1 ]]; then tty_si || no "$(t "Sin terminal, dime qué poner: --todo, --sin-mosaico o --si" "Without a terminal, say what to install: --todo, --sin-mosaico or --si")"; abre; if [[ $LLENA == 1 ]]; then elige; else pregunta; fi; fi
if [[ $ARR == 1 ]] && ! sudo -n true 2>/dev/null; then cierra; printf '\n  %s\n' "$(t "Tu clave, para el arranque:" "Your password, for the boot screens:")"; sudo -v || exit 1; fi
abre; PASOS=("$(t Escritorio Desktop)" "$(t Ventanas Windows)"); [[ $ARR == 0 ]] || PASOS+=("$(t Arranque Boot)")
mkdir -p "$G"; paso "${PASOS[0]}" escritorio; paso "${PASOS[1]}" mosaico; [[ $ARR == 0 ]] || paso "${PASOS[2]}" arranque
if [[ $LLENA == 1 ]]; then lista ""; en 6 0; printf '%s' "$E[1m$CLA$(t "Listo." "Done.")"; for _ in {1..30}; do camina; sleep .04; done; cierra; fi
printf '\n  ✓ Bosquedesk %s %s\n' "$(<"$R/VERSION")" "$(t "está puesto." "is in place.")"; [[ ! -s $T/notas ]] || sed 's/^/  · /' "$T/notas"
[[ $ARR == 0 ]] || echo "  $(t "El arranque nuevo se ve al volver a encender." "The new boot screens show the next time you start.")"
printf '  %s\n\n' "$(t "Para actualizar o quitar: menú de Omarchy → Appearance → Bosquedesk, o escribe bosquedesk" "Update or remove: Omarchy menu → Appearance → Bosquedesk, or type bosquedesk")"
