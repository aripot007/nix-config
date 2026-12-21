# play: run a Windows game with umu (Proton) from its own folder under ~/Games.
#
#   play                         list games
#   play <game> [args...]        run the game's EXE (from play.env, or the only .exe in the folder)
#   play <game> <file.exe> [..]  run another exe in the game's prefix (installer, config tool)
#   play <game> winecfg|winetricks [..]  wine tools, inside the game's prefix
#
# <game> is a folder name under ~/Games or a path. Layout of a game folder:
#   play.env  optional, sourced as bash: EXE=relative/path.exe, plus any env vars
#             (LANG=ja_JP.UTF-8, PROTON_USE_WINED3D=1, GAMEID=umu-<steam id> for protonfixes)
#   pfx/      the wine prefix, created on first run
#   ...       game files, anywhere else in the folder

games="${PLAY_GAMES_DIR:-$HOME/Games}"

if [[ $# -eq 0 ]]; then
  for d in "$games"/*/; do
    [[ -d $d && $(basename "$d") != umu ]] && basename "$d"
  done
  exit 0
fi

if [[ $1 == */* || -d $1 && ! -d $games/$1 ]]; then
  dir="$(realpath "$1")"
else
  dir="$games/$1"
fi
shift
[[ -d $dir ]] || { echo "play: no game folder $dir" >&2; exit 1; }

EXE=""
if [[ -f $dir/play.env ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$dir/play.env"
  set +a
fi

export WINEPREFIX="$dir/pfx"
export GAMEID="${GAMEID:-umu-default}"
mkdir -p "$WINEPREFIX"

# An explicit exe or wine tool as the first argument overrides EXE.
if [[ $# -gt 0 && ($1 == *.exe || $1 == *.msi || $1 == *.bat || $1 == winecfg || $1 == winetricks || $1 == regedit) ]]; then
  target="$1"
  shift
  [[ -f $target ]] && target="$(realpath "$target")"
elif [[ -n $EXE ]]; then
  target="$dir/$EXE"
else
  mapfile -t exes < <(find "$dir" -path "$WINEPREFIX" -prune -o -iname '*.exe' -type f -print)
  if [[ ${#exes[@]} -ne 1 ]]; then
    echo "play: set EXE= in $dir/play.env; found ${#exes[@]} candidates:" >&2
    [[ ${#exes[@]} -gt 0 ]] && printf '  %s\n' "${exes[@]#"$dir"/}" >&2
    exit 1
  fi
  target="${exes[0]}"
fi

# Start from the exe's folder: many games load assets relative to the working directory.
[[ -f $target ]] && cd "$(dirname "$target")"
exec umu-run "$target" "$@"
