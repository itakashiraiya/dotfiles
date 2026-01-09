[[ $- == *i* ]] || return
source "$HOME/.config/bashrc/init"

: <<'COMMENT'
# opam configuration
test -r /home/viktor/.opam/opam-init/init.sh && . /home/viktor/.opam/opam-init/init.sh > /dev/null 2> /dev/null || true
COMMENT
