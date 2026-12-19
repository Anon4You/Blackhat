#!/usr/bin/env bash
# BlackHat v3 — course index
# bash · Termux + desktop Linux
# links: built-in ENTRIES below + "$XDG_CONFIG_HOME/blackhat/links.tsv" (CATEGORY|LABEL|URL[;MIRROR]...)
# ./BlackHat.sh --check           deep-probe every link, refresh health cache
# ./BlackHat.sh --list            flat table
# ./BlackHat.sh --add "CAT|LABEL|URL"  audit, then append to links.tsv (refuses dead/empty)

set -u

CONF_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/blackhat"
LINKS="$CONF_DIR/links.tsv"
HEALTH="${XDG_CACHE_HOME:-$HOME/.cache}/blackhat/health"
RECENT="$HOME/.blackhat_recent"

if [ -t 1 ]; then
  C_RESET=$'\033[0m'; C_B=$'\033[1m'; C_DIM=$'\033[2m'; C_C=$'\033[36m'
  C_RED=$'\033[31m'; C_YEL=$'\033[33m'; C_GRN=$'\033[32m'
else
  C_RESET=; C_B=; C_DIM=; C_C=; C_RED=; C_YEL=; C_GRN=
fi
W=$(tput cols 2>/dev/null || echo 80)
[ "${W:-0}" -lt 40 ] 2>/dev/null && W=40

IFS= read -r -d '' BANNER <<'EOF'
                  ...............
              .........................
           ......',,;;;;;;;;;;;;;;,'......
        ......,;:;,''.....''''''',;::;,......
      .....';c:,'........',,,'......,;cc:'.....
     ....':l;''.........',,,,'.......',;co:'....
    ....,lc,'....''.            .......'';ll,....
   ....,l:,'......'              ........',co,....
  ....,o:;,'.......               '......',;lo'....
  ...'ll:;,'..''..                ........',;ol....
 ....,oc::,'.'                         ...',,cd,....
 ....:oc::;,'''..                    .....'',:d;....
 ....:oc:::;,''.',;              .;'......'',cd;....
 ....,oc:::;,'.',co.             :l:......'',ld,....
  ....ll:::::;:lol;             ;lc,'..''',;lc....
  ....'lc::clollodo'             ;c:;,,,'',;ll'....
   ....,lccloool:,..             ...',;;;;;lo'....
    ....'clc;.         V 3.0            .'l:....
        . ..
             [BlaclHat by Alienkrishn]
EOF

# category | label | url (mirrors joined with ';'). --check verified non-empty.
ENTRIES=(
  # --- vaults ---
  "HACKING VAULTS|Hacking & PenTesting 161GB / 3800 files|https://mega.nz/folder/BX5SBKrY#Qw4AcfRRYMwheNDdrRlkkw"
  "HACKING VAULTS|Multi-course Mega vault 43GB / 1765 files|https://mega.nz/folder/jAxnEQzT#tg88N3mG4F2C2appZAnVDg"
  "HACKING VAULTS|Cracking Packs + Master Hack Pack 3.98GB|https://mega.nz/folder/w6B3ySAb#2KNFKHFiLYEE9iYp--Z68Q"

  # --- pentest / red team ---
  "PENTEST & RED TEAM|Pentester Academy 28GB|https://mega.nz/folder/CBk2hZ7Y#RcM7lTvA1Gilj2v_SIw6dg"
  "PENTEST & RED TEAM|Pentester Academy courses|https://mega.nz/folder/ywNSEIpL#9M3d6kGO7krpoLA20ak4Ow"
  "PENTEST & RED TEAM|Cyber Security Web App Defender (CWAD) 1.5GB|https://mega.nz/folder/cUx2mDDA#b-D0N6wiMcHtJjp313t-IQ"
  "PENTEST & RED TEAM|TCM Mobile Application Penetration Testing|https://mega.nz/folder/g2g0nKRT#2XcoogAEmY-0I2_e6H-EbA"

  # --- certs ---
  "CERTIFICATIONS|CISM 6.73GB|https://mega.nz/folder/sMwyURRA#ddMhnsrn4_JiSF6Zid7Ckg"
  "CERTIFICATIONS|CompTIA Network+ N10-007|https://mega.nz/folder/jw1mUS5Q#YHqTwianUlQoYT5pxWW36g"

  # --- books / docs ---
  "BOOKS & DOCS|Security Books (Google Drive)|https://drive.google.com/drive/folders/1TYQx-qNuvyeyHHHYz2u5vn0P2s1SRoBw"
  "BOOKS & DOCS|BlackHat Asia 2022 papers (Google Drive)|https://drive.google.com/drive/folders/1o6LIx1XYjdKE3N0psOI3yHqKZoqI4kao"
  "BOOKS & DOCS|Master Hack Pack 344MB (MediaFire)|https://www.mediafire.com/file/26csnk0gik0ic5q/Master_Hack_Pack.zip/file"
)

if [ -f "$LINKS" ]; then
  while IFS= read -r line; do
    [ -z "$line" ] && continue
    case $line in \#*) continue ;; esac
    [[ $line == *"|"*"|"* ]] && ENTRIES+=("$line")
  done < "$LINKS"
fi

QUOTES=(
  "The quieter you become, the more you are able to hear. — Kali Linux"
  "There is no patch for human stupidity. — Kevin Mitnick"
  "Security is a process, not a product. — Bruce Schneier"
  "Amateurs hack systems, professionals hack people. — Bruce Schneier"
  "The only truly secure system is one that is powered off, cast in a block of concrete and sealed in a lead-lined room with armed guards. — Gene Spafford"
  "If you think technology can solve your security problems, then you don't understand the problems and you don't understand the technology. — Bruce Schneier"
  "The art of exploitation is patience."
  "Hack the planet. — Hackers, 1995"
  "Every system is perfectly designed to get the results it gets."
  "Recon is 90% of the job. The exploit is the easy part."
)

bye() {
  printf '\n  %s\n\n' "${QUOTES[RANDOM % ${#QUOTES[@]}]}"
  exit 0
}

trunc() { # text maxchars
  local s=$1 n=$2
  if (( ${#s} > n )); then printf '%s…' "${s:0:n-1}"; else printf '%s' "$s"; fi
}

open_url() {
  if command -v termux-open-url >/dev/null 2>&1; then termux-open-url "$1"
  elif command -v termux-open >/dev/null 2>&1; then termux-open "$1"
  elif command -v xdg-open >/dev/null 2>&1; then xdg-open "$1" >/dev/null 2>&1
  else printf 'no opener on this box. url:\n%s\n' "$1"
  fi
}

spinner() { # "$@" runs in the background while the cursor spins
  local frames='|/-\' i pid
  "$@" >/dev/null 2>&1 &
  pid=$!
  for i in 0 1 2 3 4 5 6 7 8 9 10 11; do
    printf '\r  [%s] opening document...' "${frames:i%4:1}"
    sleep 0.1
    if ! kill -0 "$pid" 2>/dev/null && [ "$i" -ge 5 ]; then break; fi
  done
  wait "$pid" 2>/dev/null
  printf '\r  [*] document handed to the browser\n'
}

splash() { # 2s boot message + spinner
  local frames='|/-\' i
  printf '\n  %sBlaclHat%s  loading course index\n' "$C_B" "$C_RESET"
  for ((i = 0; i < 20; i++)); do
    printf '\r  [%s] starting...' "${frames:i%4:1}"
    sleep 0.1
  done
  printf '\r  [*] ready          \n\n'
  sleep 0.2
}

# ---- link probing ----

# mega share listing returns every node in the tree: "t":0 = file, "s":bytes.
# empty shells answer like a live link but have zero files -> flagged EMPTY.
mega_probe() { # folder id -> "STATE FILES BYTES"
  local id=$1 r host n files bytes
  for n in 1 2 3; do
    for host in eu g; do
      r=$(curl -s -m 20 -X POST "https://$host.api.mega.co.nz/cs?id=0&n=$id" \
          -H 'Content-Type: application/json' -d '[{"a":"f","c":1,"r":1,"ca":1}]')
      case $r in
        '[{'*)
          files=$(printf '%s' "$r" | grep -o '"t":0' | wc -l)
          bytes=$(printf '%s' "$r" | grep -o '"s":[0-9]*' | cut -d: -f2 | awk '{s+=$1} END{print s+0}')
          if [ "$files" -eq 0 ]; then echo "EMPTY 0 0"; else echo "LIVE $files $bytes"; fi
          return ;;
        -9*)  echo "DEAD 0 0"; return ;;
        -16*) echo "BLOCKED 0 0"; return ;;
        -15*) sleep $((n * 5)) ;;
        *)    echo "ERR 0 0"; return ;;
      esac
    done
  done
  echo "THROTTLED 0 0"
}

probe() { # url -> "STATE FILES BYTES"
  local u=$1 id code
  case $u in
    *mega.nz/folder/*) id=${u##*/folder/}; id=${id%%[#?]*}; mega_probe "$id" ;;
    *mega.nz/#F!*)     id=${u##*#F!}; id=${id%%!*}; mega_probe "$id" ;;
    *)
      code=$(curl -s -o /dev/null -L -m 20 -A 'Mozilla/5.0' -w '%{http_code}' "$u")
      case $code in
        200) echo "LIVE - -" ;;
        404) echo "DEAD 0 0" ;;
        403) echo "BLOCKED 0 0" ;;
        *)   echo "HTTP $code 0 0" ;;
      esac ;;
  esac
}

probe_all() { # [v] ; fills $HEALTH with "STATE<TAB>URL"; with v prints the table too
  local verbose=${1-} e cat label url u out state rest bytes human
  mkdir -p "$(dirname "$HEALTH")"
  : > "$HEALTH.tmp"
  [ -n "$verbose" ] && printf '%-9s %-10s %-48s %s\n' STATE SIZE LABEL URL
  for e in "${ENTRIES[@]}"; do
    IFS='|' read -r cat label url <<< "$e"
    for u in ${url//;/ }; do
      out=$(probe "$u")
      state=${out%% *}
      rest=${out#* }
      bytes=${rest#* }
      printf '%s\t%s\n' "$state" "$u" >> "$HEALTH.tmp"
      if [ -n "$verbose" ]; then
        if [ "$bytes" = "-" ] || [ -z "$bytes" ]; then human='-'
        else human=$(awk -v b="$bytes" 'BEGIN{ if (b>=1073741824) printf "%.2f GiB", b/1073741824;
                                             else if (b>=1048576) printf "%.1f MiB", b/1048576;
                                             else if (b>0) printf "%d KiB", int(b/1024); else print "-"}')
        fi
        printf '%-9s %-10s %-48s %s\n' "$state" "$human" "$label" "$u"
      fi
      sleep 0.3
    done
  done
  mv "$HEALTH.tmp" "$HEALTH"
}

health_get() { # url -> state or empty
  [ -f "$HEALTH" ] || return 0
  awk -F'\t' -v u="$1" '$2==u{print $1; exit}' "$HEALTH" 2>/dev/null
}

tagged() { # label url(s) -> label with [dead]/[empty]/[blocked] tag when no mirror is live
  local label=$1 url=$2 u st bad='' anylive=0
  local -a us; IFS=';' read -ra us <<< "$url"
  for u in "${us[@]}"; do
    st=$(health_get "$u")
    if [ "$st" = LIVE ]; then anylive=1; break; fi
    [ -z "$bad" ] && bad=$st
  done
  local text; text=$(trunc "$label" $((W - 16)))
  if [ "$anylive" = 1 ] || [ -z "$bad" ]; then printf '%s%s%s' "$C_B" "$text" "$C_RESET"; return; fi
  case $bad in
    DEAD)    printf '%s%s%s %s[dead]%s' "$C_DIM" "$text" "$C_RESET" "$C_RED" "$C_RESET" ;;
    EMPTY)   printf '%s%s%s %s[empty]%s' "$C_DIM" "$text" "$C_RESET" "$C_YEL" "$C_RESET" ;;
    BLOCKED) printf '%s%s%s %s[blocked]%s' "$C_DIM" "$text" "$C_RESET" "$C_YEL" "$C_RESET" ;;
    *)       printf '%s%s%s %s[%s]%s' "$C_DIM" "$text" "$C_RESET" "$C_YEL" "${bad:-?}" "$C_RESET" ;;
  esac
}

pick_url() { # url(s) -> first LIVE mirror, else first
  local url=$1 u st first
  local -a us; IFS=';' read -ra us <<< "$url"
  first=${us[0]}
  for u in "${us[@]}"; do
    st=$(health_get "$u")
    [ "$st" = LIVE ] && { printf '%s' "$u"; return; }
  done
  printf '%s' "$first"
}

open_entry() { # cat label urls
  local cat=$1 label=$2 urls=$3 url line
  url=$(pick_url "$urls")
  spinner open_url "$url"
  line="$cat|$label|$urls"
  mkdir -p "$(dirname "$RECENT")"
  touch "$RECENT"
  { printf '%s\n' "$line"; grep -Fvx -- "$line" "$RECENT" 2>/dev/null; } | head -n 20 > "$RECENT.tmp"
  mv "$RECENT.tmp" "$RECENT"
  sleep 0.6
}

# ---- menus ----

cur_cats=(); cur_names=(); cur_urls=()

run_submenu() { # title show_cat ; uses cur_*
  local title=$1 show_cat=${2:-0} total=${#cur_names[@]} per=10 page=0 start end i sub idx
  while :; do
    clear
    printf '%s\n\n' "$BANNER"
    printf ' %s%s%s  (%d)\n\n' "$C_B" "$title" "$C_RESET" "$total"
    start=$((page * per)); end=$((start + per - 1))
    (( end >= total )) && end=$((total - 1))
    for ((i = start; i <= end; i++)); do
      if [ "$show_cat" = 1 ]; then
        printf ' %s{%d}%s %s%s%s · %s\n' "$C_C" $((i + 1)) "$C_RESET" \
          "$C_DIM" "${cur_cats[$i]}" "$C_RESET" "$(tagged "${cur_names[$i]}" "${cur_urls[$i]}")"
      else
        printf ' %s{%d}%s %s\n' "$C_C" $((i + 1)) "$C_RESET" "$(tagged "${cur_names[$i]}" "${cur_urls[$i]}")"
      fi
    done
    if (( total > per )); then
      printf '\n %s[n]ext  [p]rev  page %d/%d%s\n' "$C_DIM" $((page + 1)) $(((total + per - 1) / per)) "$C_RESET"
    fi
    printf ' %s{0} BACK%s\n\n' "$C_C" "$C_RESET"
    read -rp 'ENTER YOUR CHOICE : ' sub || bye
    case $sub in
      0|b|B) return ;;
      q|Q) bye ;;
      n|N) (( page < (total - 1) / per )) && page=$((page + 1)); continue ;;
      p|P) (( page > 0 )) && page=$((page - 1)); continue ;;
    esac
    if [[ $sub =~ ^[0-9]+$ ]] && (( sub >= 1 && sub <= total )); then
      idx=$((sub - 1))
      open_entry "${cur_cats[$idx]}" "${cur_names[$idx]}" "${cur_urls[$idx]}"
      continue
    fi
    echo 'andha hai kya lawde!!'; sleep 1
  done
}

load_recent() {
  cur_cats=(); cur_names=(); cur_urls=()
  [ -s "$RECENT" ] || return 1
  local c l u
  while IFS='|' read -r c l u; do
    [ -z "${u:-}" ] && continue
    cur_cats+=("$c"); cur_names+=("$l"); cur_urls+=("$u")
  done < "$RECENT"
  [ ${#cur_names[@]} -gt 0 ]
}

search_entries() { # word
  local q=${1,,} e cat label url
  cur_cats=(); cur_names=(); cur_urls=()
  for e in "${ENTRIES[@]}"; do
    IFS='|' read -r cat label url <<< "$e"
    if [[ ${cat,,} == *"$q"* || ${label,,} == *"$q"* ]]; then
      cur_cats+=("$cat"); cur_names+=("$label"); cur_urls+=("$url")
    fi
  done
  [ ${#cur_names[@]} -gt 0 ]
}

add_link() { # "CAT|LABEL|URL[;MIRROR]"
  local spec=${1-} cat label url out state u ok=0
  IFS='|' read -r cat label url <<< "$spec"
  if [ -z "${cat:-}" ] || [ -z "${label:-}" ] || [ -z "${url:-}" ]; then
    echo 'usage: BlackHat.sh --add "CATEGORY|LABEL|URL[;MIRROR]..."'; exit 1
  fi
  for u in ${url//;/ }; do
    out=$(probe "$u"); state=${out%% *}
    printf '%-9s %s\n' "$state" "$u"
    [ "$state" = LIVE ] && ok=1
  done
  if [ "$ok" -ne 1 ]; then
    echo 'refused: no LIVE url (empty/dead shares are not added)'; exit 1
  fi
  mkdir -p "$CONF_DIR"
  printf '%s|%s|%s\n' "$cat" "$label" "$url" >> "$LINKS"
  echo "added -> $LINKS"
}

case ${1-} in
  --check) probe_all v; exit 0 ;;
  --list)
    for e in "${ENTRIES[@]}"; do IFS='|' read -r c l u <<< "$e"
      printf '%-22s %-48s %s\n' "$(trunc "$c" 22)" "$(trunc "$l" 48)" "$u"
    done
    exit 0 ;;
  --add) add_link "${2-}"; exit 0 ;;
esac

# unique categories in first-seen order
cats=()
for e in "${ENTRIES[@]}"; do
  c=${e%%|*}
  [[ " ${cats[*]-} " == *" $c "* ]] || cats+=("$c")
done

if ! ping -c 1 -W 3 1.1.1.1 >/dev/null 2>&1; then
  printf 'Internet tera baap on karega madarchod!!\n'
  exit 1
fi

trap bye INT TERM

splash

if [ ! -f "$HEALTH" ]; then
  printf 'building link health cache (first run, one moment)...\n'
  probe_all
fi

while :; do
  clear
  printf '%s\n\n' "$BANNER"
  i=1
  for c in "${cats[@]}"; do
    printf ' %s{%d}%s %s\n' "$C_C" "$i" "$C_RESET" "$(trunc "$c" $((W - 8)))"
    i=$((i + 1))
  done
  printf ' %s{R}%s RECENT\n' "$C_C" "$C_RESET"
  printf ' %s{0}%s EXIT\n\n' "$C_C" "$C_RESET"
  printf '%s  search: type any word  ·  r recheck links  ·  q quit%s\n\n' "$C_DIM" "$C_RESET"
  read -rp 'ENTER YOUR CHOICE : ' chs || bye

  case $chs in
    '') continue ;;
    0|q|Q) bye ;;
    r) printf ' rechecking links (this takes a bit)...\n'; probe_all; continue ;;
    R) if load_recent; then run_submenu 'RECENT' 1; else echo ' no history yet'; sleep 1; fi; continue ;;
  esac

  if [[ $chs =~ ^[0-9]+$ ]]; then
    if (( chs >= 1 && chs <= ${#cats[@]} )); then
      cat=${cats[$((chs - 1))]}
      cur_cats=(); cur_names=(); cur_urls=()
      for e in "${ENTRIES[@]}"; do
        [[ ${e%%|*} == "$cat" ]] || continue
        rest=${e#*|}
        cur_cats+=("$cat")
        cur_names+=("${rest%%|*}")
        cur_urls+=("${rest#*|}")
      done
      run_submenu "$cat" 0
      continue
    fi
    echo 'andha hai kya lawde!!'; sleep 1; continue
  fi

  if search_entries "$chs"; then
    run_submenu "search: $chs" 1
  else
    echo ' no match'; sleep 1
  fi
done
