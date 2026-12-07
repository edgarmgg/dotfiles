#!/usr/bin/env bash
# Módulo de VPN para Waybar: icono encendido si hay alguna conexión VPN/WireGuard activa en NetworkManager.
#   vpn.sh          imprime el estado en JSON (lo llama Waybar cada pocos segundos)
#   vpn.sh toggle   enciende o apaga la conexión $VPN (por defecto WARP)
set -u

VPN=${VPN:-WARP}

activas() { nmcli -t -f NAME,TYPE connection show --active | awk -F: '$2=="vpn" || $2=="wireguard" {print $1}'; }

case "${1:-}" in
  toggle)
    if activas | grep -qx "$VPN"; then nmcli connection down "$VPN"; else nmcli connection up "$VPN"; fi >/dev/null
    pkill -RTMIN+8 waybar   # refresca el módulo al momento
    ;;
  *)
    nombres=$(activas | paste -sd, -)
    if [[ -n $nombres ]]; then
      printf '{"text":"󰦝","class":"on","tooltip":"VPN: %s"}\n' "$nombres"
    else
      printf '{"text":"󰦞","class":"off","tooltip":"VPN apagada (clic: %s)"}\n' "$VPN"
    fi
    ;;
esac
