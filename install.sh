#!/bin/bash
#
# Installs bashfig by copying its settings into ~/.bashfig and adding a small
# marked block to ~/.bashrc and ~/.vimrc that sources them. Existing contents
# of ~/.bashrc and ~/.vimrc are left alone.

# Change to script's directory.
cd "$(dirname "$0")"

BEGIN_MARKER=">>> bashfig >>>"
END_MARKER="<<< bashfig <<<"

# Detect an existing installation of either style and remove it first.
if grep -qsF "$BEGIN_MARKER" ~/.bashrc ~/.vimrc \
   || [ -d ~/.bashfig ] || [ -f ~/.bashrc_system ]; then
  echo "bashfig is already installed; uninstalling the existing copy first."
  ./uninstall.sh || exit 1
fi

mkdir -p ~/.bashfig
cp bashrc ~/.bashfig/bashrc
cp vimrc ~/.bashfig/vimrc

touch ~/.bashrc ~/.vimrc

cat >> ~/.bashrc <<EOF

# $BEGIN_MARKER
if [ -f ~/.bashfig/bashrc ]; then
  source ~/.bashfig/bashrc
fi
# $END_MARKER
EOF

cat >> ~/.vimrc <<EOF

" $BEGIN_MARKER
if filereadable(expand('~/.bashfig/vimrc'))
  source ~/.bashfig/vimrc
endif
" $END_MARKER
EOF

echo "bashfig installed. Run 'source ~/.bashrc' to load it in this shell."
