#!/bin/bash
# Bosquedesk: menú de arranque, contraseña del disco y anochecer al apagar. Lo llama ../instalar.sh; solo:
#   sudo bash arranque/instalar.sh [--caps-compose]   lo pone
#   sudo bash arranque/instalar.sh --quitar           devuelve el arranque de antes
set -euo pipefail; umask 022
[[ $EUID == 0 ]] || { echo "Córrelo con sudo / Run it with sudo"; exit 1; }
export PATH="/usr/share/omarchy/bin:/usr/local/bin:/usr/bin:$PATH" OMARCHY_PATH=/usr/share/omarchy
r="$(dirname "$(realpath "$0")")"; g=/var/lib/bosque/antes; conf=/boot/limine.conf
for x in plymouth plymouth-set-default-theme omarchy-boot-rebuild mkinitcpio python3; do command -v $x >/dev/null || { echo "Falta $x: no toco nada / $x is missing: nothing was changed"; exit 1; }; done
[[ -f $conf && -d /etc/mkinitcpio.conf.d ]] && grep -q '^/' "$conf" || { echo "Este equipo no arranca con el Limine de Omarchy: no toco nada / This machine doesn't boot with Omarchy's Limine: nothing was changed"; exit 1; }
apariencia='^(interface_resolution|interface_branding|interface_branding_color|interface_help_[a-z_]*|wallpaper|wallpaper_style|backdrop|term_[a-z_]*):|^# (PRESIONLAB|Fondo negro|Bosque:|El paisaje)'
pon_apariencia() { # archivo con la apariencia nueva; no toca las entradas
  local t; t=$(mktemp); awk -v f="$1" -v q="$apariencia" 'BEGIN{while((getline l<f)>0)c=c l "\n"} !d&&/^\//{printf "%s\n",c;d=1} !d&&$0~q{next} {print} END{if(!d)exit 3}' "$conf" | cat -s >"$t"
  [[ $(grep -c '^ *path:' "$t") == $(grep -c '^ *path:' "$conf") ]] || { echo "El menú nuevo no cuadra; no toco nada"; rm -f "$t"; exit 1; }
  install -m644 "$t" "$conf.bosque-tmp"; mv "$conf.bosque-tmp" "$conf"; rm -f "$t"
}
# Limine centra la lista según el nombre más largo: el de la copia lleva espacios invisibles y así queda a la izquierda.
nombra_copia() {
  local t; t=$(mktemp); awk -v n="$1" '/^\/(Arranque anterior|Previous boot)/{$0="/" n} {print}' "$conf" >"$t"
  [[ $(wc -l <"$t") == $(wc -l <"$conf") ]] || { rm -f "$t"; return 1; }
  install -m644 "$t" "$conf.bosque-tmp"; mv "$conf.bosque-tmp" "$conf"; rm -f "$t"
}
if [[ ${1:-} == --quitar ]]; then
  [[ -d $g ]] || { echo "No hay copia de antes"; exit 1; }
  pon_apariencia "$g/apariencia.conf"; nombra_copia "Previous boot"
  if [[ -f $g/vconsole.conf ]]; then install -m644 "$g/vconsole.conf" /etc/vconsole.conf; fi
  if [[ -f $g/puse-hooks ]]; then rm -f /etc/mkinitcpio.conf.d/zz-bosque-plymouth.conf; fi
  systemctl disable --now bosque-apagado.path 2>/dev/null || true
  rm -f /etc/systemd/system/plymouth-quit{,-wait}.service.d/bosque.conf /etc/systemd/system/bosque-apagado.{path,service} /usr/local/bin/bosque-{relevo,apagado} /etc/limine-entry-tool.d/zz-bosque.conf
  [[ -f $g/shutdown.png ]] && install -m644 "$g/shutdown.png" /var/lib/omarchy/login/shutdown.png
  rm -f /etc/pacman.d/hooks/95-bosque-plymouth.hook /usr/local/bin/bosque-plymouth /etc/systemd/system/plymouth-{poweroff,reboot}.service.d/bosque.conf
  [[ -f $g/95-presionlab-plymouth.hook ]] && install -m644 "$g/95-presionlab-plymouth.hook" /etc/pacman.d/hooks/
  plymouth-set-default-theme "$(<"$g/plymouth")"; systemctl daemon-reload; omarchy-boot-rebuild
  if [[ -n ${SUDO_USER:-} ]]; then u=$(getent passwd "$SUDO_USER" | cut -d: -f6); [[ -z $u ]] || rm -f "${u:?}/.config/uwsm/env.d/20-bosque-entrada" "${u:?}/.local/share/bosque/amanecer.png"; fi
  rm -rf /usr/local/share/bosque /usr/share/plymouth/themes/bosque /boot/bosque-limine.png /boot/bosque.fnt "$g"; echo "Arranque de antes devuelto."; exit
fi
if [[ ! -d $g ]]; then
  install -d "$g"; cp "$conf" "$g/limine.conf"; plymouth-set-default-theme >"$g/plymouth"
  awk -v q="$apariencia" '/^\//{exit} $0~q' "$conf" >"$g/apariencia.conf"
  [[ -f /etc/pacman.d/hooks/95-presionlab-plymouth.hook ]] && mv /etc/pacman.d/hooks/95-presionlab-plymouth.hook "$g/"
fi
if [[ ${1:-} == --caps-compose ]]; then
  echo "› Teclado de la contraseña: Bloq Mayús = compose y números de la derecha siempre activos"
  [[ -f $g/vconsole.conf ]] || cp /etc/vconsole.conf "$g/"
  opc=terminate:ctrl_alt_bksp,compose:caps,numpad:mac
  if grep -q '^XKBOPTIONS=' /etc/vconsole.conf; then sed -i "s/^XKBOPTIONS=.*/XKBOPTIONS=$opc/" /etc/vconsole.conf; else echo "XKBOPTIONS=$opc" >>/etc/vconsole.conf; fi
fi
echo "› Contraseña y anochecer"
rm -rf /usr/share/plymouth/themes/bosque; install -d /usr/share/plymouth/themes/bosque /etc/pacman.d/hooks
install -m644 "$r"/plymouth/bosque/* /usr/share/plymouth/themes/bosque/
# Si ya hay un ajuste que ponga plymouth en lugar de omarchy-splash, basta con ese
if ! grep -lqs 'omarchy-splash.*=plymouth\|omarchy-splash ]] &&' /etc/mkinitcpio.conf.d/zz-*.conf; then install -m644 "$r/zz-bosque-plymouth.conf" /etc/mkinitcpio.conf.d/; touch "$g/puse-hooks"; fi
install -m755 "$r/bosque-plymouth" /usr/local/bin/; install -m644 "$r/95-bosque-plymouth.hook" /etc/pacman.d/hooks/
for u in poweroff reboot; do install -D -m644 "$r/systemd/bosque.conf" "/etc/systemd/system/plymouth-$u.service.d/bosque.conf"; done
install -D -m644 "$r/relevo/atardecer.png" /usr/local/share/bosque/atardecer.png
if [[ -n ${SUDO_USER:-} ]]; then # la misma imagen, hasta que aparece el escritorio
  casa=$(getent passwd "$SUDO_USER" | cut -d: -f6)/.local/share/bosque
  install -d -o "$SUDO_USER" -g "$(id -gn "$SUDO_USER")" "$casa"; install -m644 -o "$SUDO_USER" -g "$(id -gn "$SUDO_USER")" "$r/relevo/amanecer.png" "$casa/"
  e=${casa%/.local/share/bosque}/.config/uwsm/env.d; install -d -o "$SUDO_USER" -g "$(id -gn "$SUDO_USER")" "$e"; install -m644 -o "$SUDO_USER" -g "$(id -gn "$SUDO_USER")" "$r/20-bosque-entrada" "$e/"
fi
install -m755 "$r"/relevo/bosque-{relevo,apagado} /usr/local/bin/; install -m644 "$r"/relevo/bosque-apagado.{path,service} /etc/systemd/system/
for u in quit quit-wait; do install -D -m644 "$r/relevo/plymouth-$u.conf" "/etc/systemd/system/plymouth-$u.service.d/bosque.conf"; done
[[ -f $g/shutdown.png ]] || cp /var/lib/omarchy/login/shutdown.png "$g/" 2>/dev/null || true
plymouth-set-default-theme bosque; systemctl daemon-reload
systemctl enable --now bosque-apagado.path; /usr/local/bin/bosque-apagado || true
echo "› Menú de arranque"
install -m644 "$r/limine/bosque-limine.png" /boot/; install -m644 "$r/limine/bosque.fnt" /boot/; pon_apariencia "$r/limine/limine-colores.conf"
nombra_copia "Previous boot$(printf '\u200b%.0s' {1..52})"
echo "› Imagen de arranque"; omarchy-boot-rebuild
echo "Listo: se ve en el próximo encendido."
