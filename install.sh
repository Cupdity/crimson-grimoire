#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
config=${XDG_CONFIG_HOME:-"$HOME/.config"}
state=${XDG_STATE_HOME:-"$HOME/.local/state"}/crimson-grimoire
components=(bspwm sxhkd polybar picom kitty rofi dunst cava crimson-grimoire)
packages=(xorg-server xorg-xinit xorg-xrandr xorg-xsetroot bspwm sxhkd polybar
  picom kitty rofi dunst cava feh maim xclip xss-lock i3lock imagemagick
  ttf-jetbrains-mono ttf-dejavu zsh git python libnotify pacman-contrib
  networkmanager wireguard-tools wireplumber curl)

install_packages=1
blackarch=0
dry_run=0
restore=
while (( $# )); do
  case $1 in
    --no-packages) install_packages=0 ;;
    --blackarch) blackarch=1 ;;
    --dry-run) dry_run=1 ;;
    --restore) restore=${2:?Supply a backup directory}; shift ;;
    -h|--help)
      echo 'Usage: ./install.sh [--no-packages] [--dry-run] [--blackarch] | --restore BACKUP'
      exit ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done

if (( EUID == 0 )); then
  echo 'Run as your normal desktop user.' >&2
  exit 1
fi

if (( dry_run )); then
  if [[ -n $restore ]]; then
    printf 'Would restore configs from %s to %s\n' "$restore" "$config"
  else
    printf 'Would link these configs in %s: %s\n' "$config" "${components[*]}"
    printf 'Backup destination: %s/backups\n' "$state"
    (( ! install_packages )) || printf 'Arch packages: %s\n' "${packages[*]}"
    (( ! blackarch )) || echo 'Would separately verify and request confirmation for the BlackArch installer.'
  fi
  exit
fi

mkdir -p -- "$config" "$state"
exec 9>"$state/install.lock"
flock -n 9 || { echo 'Another install or restore is running.' >&2; exit 1; }

if [[ -n $restore ]]; then
  [[ -f $restore/installed ]] || { echo 'Backup manifest is missing.' >&2; exit 1; }
  for component in "${components[@]}"; do
    grep -Fxq -- "$component" "$restore/installed" || continue
    target=$config/$component
    if [[ ! -L $target || $(readlink -- "$target") != "$repo/config/$component" ]]; then
      printf 'Restore stopped because %s has changed since installation.\n' "$target" >&2
      exit 1
    fi
  done
  for component in "${components[@]}"; do
    grep -Fxq -- "$component" "$restore/installed" || continue
    target=$config/$component
    unlink -- "$target"
    if [[ -e $restore/$component || -L $restore/$component ]]; then
      if ! mv -T -- "$restore/$component" "$target"; then
        ln -s -- "$repo/config/$component" "$target"
        exit 1
      fi
    fi
    sed -i "/^$component$/d" "$restore/installed"
  done
  echo 'Previous configuration restored.'
  exit
fi

if (( install_packages || blackarch )); then
  command -v pacman >/dev/null && command -v sudo >/dev/null ||
    { echo 'Arch Linux and sudo are required for package changes.' >&2; exit 1; }
fi

if (( install_packages )); then
  sudo pacman -Syu --needed "${packages[@]}"
fi

if (( blackarch )); then
  [[ -t 0 ]] || { echo '--blackarch requires interactive confirmation.' >&2; exit 1; }
  strap=$(mktemp)
  trap 'rm -f -- "$strap"' EXIT
  curl --proto '=https' --proto-redir '=https' -fsSL https://blackarch.org/strap.sh -o "$strap"
  actual=$(sha1sum -- "$strap")
  actual=${actual%% *}
  printf 'Downloaded SHA-1: %s\n' "$actual"
  echo 'Compare with the current value at https://blackarch.org/downloads.html.'
  read -r -p 'Paste the published SHA-1 to verify the download: ' expected
  [[ ${expected,,} == "$actual" ]] || { echo 'Checksum mismatch.' >&2; exit 1; }
  read -r -p 'Add the BlackArch package repository? [y/N] ' confirm
  [[ $confirm == [yY] ]] || exit 1
  sudo /bin/bash "$strap"
  rm -f -- "$strap"
  trap - EXIT
fi

mkdir -p -- "$state/backups"
backup=$(mktemp -d "$state/backups/$(date +%Y%m%d-%H%M%S)-XXXXXX")
touch "$backup/installed"
changed=()
rollback() {
  local component target
  for component in "${changed[@]}"; do
    target=$config/$component
    if [[ -L $target && $(readlink -- "$target") == "$repo/config/$component" ]]; then
      unlink -- "$target"
    fi
    if [[ -e $backup/$component || -L $backup/$component ]]; then
      mv -T -- "$backup/$component" "$target"
    fi
  done
}
trap 'rollback; exit 1' ERR
trap 'rollback; exit 130' INT
trap 'rollback; exit 143' TERM

for component in "${components[@]}"; do
  source_path=$repo/config/$component
  target=$config/$component
  if [[ -L $target && $(readlink -- "$target") == "$source_path" ]]; then
    continue
  fi
  if [[ -e $target || -L $target ]]; then
    mv -T -- "$target" "$backup/$component"
  fi
  changed+=("$component")
  ln -sT -- "$source_path" "$target"
  printf '%s\n' "$component" >> "$backup/installed"
done
trap - ERR INT TERM

if (( ${#changed[@]} )); then
  printf 'Configs linked. Rollback: %s/install.sh --restore %q\n' "$repo" "$backup"
else
  rm -- "$backup/installed"
  rmdir -- "$backup"
  echo 'Configs are already linked.'
fi
echo 'Select bspwm (X11) in your login manager, or see README.md for startx.'
