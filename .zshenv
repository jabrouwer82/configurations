source ~/.workenv.zsh # for work things that don't belong in github.

# PATH & FPATH Configuration
typeset -Ux fpath
fpath+=(
  "$HOME/.zsh/"
)
typeset -Ux path
path+=(
  "$HOME/.local/bin"
  "$HOME/bin"
  /usr/local/bin
)
case "$OSTYPE" in
  darwin*)
    if [[ -z ${HOMEBREW_PREFIX-} ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
    path=(
      "$HOME/Library/Application Support/Coursier/bin"
      "$HOMEBREW_PREFIX/opt/coreutils/libexec/gnubin"
      "$HOMEBREW_PREFIX/opt/mysql-client@8.4/bin"
      "$HOMEBREW_PREFIX/opt/mongodb-community@4.4/bin"
      "$HOMEBREW_PREFIX/opt/trash-cli/bin"
      "$PYENV_ROOT/bin"
      "$HOMEBREW_PREFIX/opt/ruby/bin"
      $path
    )
    fpath=(
      "$HOMEBREW_PREFIX/share/zsh/site-functions"
      $fpath
    )
    export PKG_CONFIG_PATH="$HOMEBREW_PREFIX/opt/homebrew/opt/ruby/lib/pkgconfig"
    export SDKMAN_DIR="${HOMEBREW_PREFIX:-/opt/homebrew}/opt/sdkman-cli/libexec"
  ;;
  linux*)
    path+=(
      "$HOME/.local/share/coursier/bin"
    )
  ;;
esac

# type jenv &> /dev/null && eval "$(jenv init -)"
type pyenv &> /dev/null && eval "$(pyenv init -)"
export PYENV_ROOT="$HOME/.pyenv"
#export NVM_DIR="$HOME/.nvm"
#[ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"

# Some common locations
export THIRDPARTY="$HOME/thirdparty"
export WORK="$HOME/work"
export PERS="$HOME/personal"
export CFG="$PERS/configurations"

# FZF configuration
export FZF_DEFAULT_COMMAND='rg --files --hidden'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"

# Less doesn't do anything if there's less than one page.
export LESS="-FRX $LESS"

export MANPATH="/usr/local/man:$MANPATH"

export LANG=en_US.UTF-8
export TERM=xterm-256color
export COLORTERM=truecolor
export PYTHONPATH="${PYTHONPATH}:$HOME/work/python"
export FZF_BASE=/usr/local/bin/fzf
export BAT_STYLE=changes,numbers

# This blocks the 10 second delay on git filter-branch, which is used by my backup script.
# It probably makes more sense to set this only in that script instead.
export FILTER_BRANCH_SQUELCH_WARNING=1

export EDITOR='nvr -cc split --remote-wait +"setlocal bufhidden=wipe"'
case "$OSTYPE" in
  darwin*)
    export HOMEBREW_NO_AUTO_UPDATE=1
    # export JAVA_HOME=/Library/Java/JavaVirtualMachines/jdk
    # export JAVA_HOME=/opt/homebrew/opt/openjdk/libexec/openjdk.jdk/Contents/Home
    # export JAVA_OPTS="-Djavax.net.ssl.trustStore=$HOME/.sdkman/candidates/java/current/lib/security/cacerts"
    export LDFLAGS="-L/usr/local/opt/openssl@1.1/lib -L/opt/homebrew/opt/mysql-client/lib -L/opt/homebrew/opt/ruby/lib"
    export CPPFLAGS="-I/usr/local/opt/openssl@1.1/include -I/opt/homebrew/opt/mysql-client/include -I/opt/homebrew/opt/ruby/include"
    export RIPGREP_CONFIG_PATH="$HOME/.ripgreprc"
    export KUBE_CPUS=6
    export KUBE_MEMORY=16384
    export REPO_USER=jabrouwer82
    export REPO_PASS=DpAsRTwudHSR6UTG
    # source /Users/jbrouwer/.nix-profile/etc/profile.d/nix.sh
  ;;
  linux*)
    export JAVA_HOME='/usr/lib/jvm/default/'
    export RIPGREP_CONFIG_PATH="/home/jbr/.ripgreprc"
    # source /home/jbr/.nix-profile/etc/profile.d/nix.sh
  ;;
esac

typeset -A JCOLORS=(
  jblack        '#00080A'
  jvdgrey       '#1F2426'
  jdgrey        '#343C41'
  jgrey         '#677881'
  jlgrey        '#A2BDCB'
  jvlgrey       '#C4D1D9'
  jwhite        '#E6EEF2'

  jblackblue    '#041219'
  jvdblue       '#082432'
  jdblue        '#0D3C54'
  jblue         '#1979A8'
  jlblue        '#26B7FF'
  jvlblue       '#8CBCD3'

  jblackcyan    '#041918'
  jvdcyan       '#083230'
  jdcyan        '#0D544E'
  jcyan         '#19A89C'
  jlcyan        '#75CAC3'
  jvlcyan       '#BAE4E1'

  jblackgreen   '#0D1911'
  jvdgreen      '#1A3222'
  jdgreen       '#2A5438'
  jgreen        '#54A870'
  jlgreen       '#7FFFAA'
  jvlgreen      '#B0EFC0'

  jblackpurple  '#110D19'
  jvdpurple     '#221A32'
  jdpurple      '#382A54'
  jpurple       '#7054A8'
  jlpurple      '#AA7FFF'
  jvlpurple     '#E5D9FF'

  jblackorange  '#190F04'
  jvdorange     '#321E08'
  jdorange      '#54300D'
  jorange       '#A86119'
  jlorange      '#FF9326'
  jvlorange     '#FFECD9'

  jblackyellow  '#191508'
  jvdyellow     '#322A10'
  jdyellow      '#544519'
  jyellow       '#A88B32'
  jlyellow      '#FFD24C'
  jvlyellow     '#FFF5D9'

  jblackred     '#190808'
  jvdred        '#321010'
  jdred         '#541919'
  jred          '#A83232'
  jlred         '#FF4C4C'
  jvlred        '#C48484'

  jblackmagenta '#190D12'
  jvdmagenta    '#321A24'
  jdmagenta     '#542A3D'
  jmagenta      '#A8547A'
  jlmagenta     '#FF7FB9'
  jvlmagenta    '#FFD9EA'
)

: ${XDG_CACHE_HOME:="$HOME/.cache"}
_JCACHE_DIR="$XDG_CACHE_HOME/jcolors"
_JCACHE_FILE="$_JCACHE_DIR/exports.zsh"

# Build cache if missing or if inputs changed (tracked by simple fingerprint)
# Fingerprint avoids external hashing tools for speed.
_jcolors_fingerprint() {
  # Join names and values in a stable order
  local -a names; names=(${(ok)JCOLORS})   # sorted keys
  local buf name
  for name in $names; do
    buf+="$name=${JCOLORS[$name]}"
  done
  print -r -- "$buf"
}

_jcolors_build_cache() {
  local fp="$(_jcolors_fingerprint)"
  mkdir -p -- "$_JCACHE_DIR" || { print -u2 "jcolors: cannot create cache dir $_JCACHE_DIR"; return 1; }

  local tmp="$_JCACHE_DIR/.exports.$$.$EPOCHREALTIME.zsh"
  {
    print -r -- "# AUTOGENERATED. Source this file; do not edit."
    print -r -- "typeset -g _JCACHE_FINGERPRINT=${(qqq)fp}"

    local name hex HEX r g b exa rg
    local -a names; names=(${(ok)JCOLORS})
    for name in $names; do
      HEX=${JCOLORS[$name]}

      # Base color (normalized)
      print -r -- "export $name=${(qqq)HEX}"

      # Derive …exa and …rg. If HEX is malformed, these arithmetic
      # expansions will error and the function will fail (desired).
      r=$((16#${HEX[2,3]}))
      g=$((16#${HEX[4,5]}))
      b=$((16#${HEX[6,7]}))

      exa="$r;$g;$b"
      rg="0x${HEX[2,3]},0x${HEX[4,5]},0x${HEX[6,7]}"

      print -r -- "export ${name}exa=${(qqq)exa}"
      print -r -- "export ${name}rg=${(qqq)rg}"
    done
  } >| "$tmp" || { print -u2 "jcolors: failed writing cache"; rm -f -- "$tmp"; return 1; }

  mv -f -- "$tmp" "$_JCACHE_FILE" || { print -u2 "jcolors: failed to finalize cache"; rm -f -- "$tmp"; return 1; }
}

# Initialize: source cache if present, otherwise build once.
jcolors_init() {
  setopt localoptions errreturn
  if [[ -f $_JCACHE_FILE ]]; then
    # shellcheck disable=SC1090
    source "$_JCACHE_FILE"
    return 0
  fi
  _jcolors_build_cache || return 1
  # shellcheck disable=SC1090
  source "$_JCACHE_FILE"
}

# Call during shell startup
jcolors_init || {
  print -u2 "jcolors: initialization failed; colors not exported"
  return 1
}

jcolors_rebuild() {
  setopt localoptions errreturn
  _jcolors_build_cache || return 1
  # shellcheck disable=SC1090
  source "$_JCACHE_FILE"
}

# Can't use variables in .ripgreprc, so this has to be an alias.
alias rg="rg --colors=line:fg:$jlbluerg --colors=line:style:nobold --colors=path:fg:$jlpurplerg --colors=path:style:nobold --colors=match:fg:$jblackrg --colors=match:bg:$jlyellowrg --colors=match:style:nobold"

