# bin/ のコマンドが共有する前処理（内部用。PATH には置かない）
# 読み込む前に $self へスクリプトの実体のパスを入れておく

[ "$(id -u)" -ne 0 ] || { echo "Run as a normal user." >&2; exit 1; }
: "${HOME:?HOME is not set}"

USER=$(id -un)
DOTFILES=$(CDPATH= cd -P -- "$(dirname "$self")/.." && pwd -P)
# Flakes が未設定の環境でも、このプロセスに限り有効にする
NIX_CONFIG="extra-experimental-features = nix-command flakes${NIX_CONFIG:+
$NIX_CONFIG}"
export USER DOTFILES NIX_CONFIG

cd "$DOTFILES"
