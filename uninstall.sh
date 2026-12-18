#!/bin/bash
#
# Removes bashfig from the home directory. Handles both installation styles:
#
#   * "source" style (current): ~/.bashrc and ~/.vimrc contain a marked block
#     that sources ~/.bashfig/bashrc and ~/.bashfig/vimrc.
#   * "overwrite" style (legacy): ~/.bashrc and ~/.vimrc were replaced by
#     bashfig's copies and the originals were saved in ~/.bashfig/system
#     (or, in even older versions, ~/.bashrc_system).

# Change to script's directory.
cd "$(dirname "$0")"

BEGIN_MARKER=">>> bashfig >>>"
END_MARKER="<<< bashfig <<<"

has_source_block() {
  [ -f "$1" ] && grep -qF "$BEGIN_MARKER" "$1"
}

is_source_style() {
  has_source_block ~/.bashrc || has_source_block ~/.vimrc
}

is_overwrite_style() {
  [ -d ~/.bashfig/system ] || [ -f ~/.bashrc_system ]
}

# Removes the lines from BEGIN_MARKER through END_MARKER from a file.
# Writes back with cat so permissions and symlinks are preserved.
remove_source_block() {
  local file=$1
  has_source_block "$file" || return 0

  local tmp
  tmp=$(mktemp) || exit 1
  awk -v begin="$BEGIN_MARKER" -v end="$END_MARKER" '
    skip { if (index($0, end)) skip = 0; next }
    # Hold blank lines so the one install.sh adds before the block is dropped.
    /^$/ { blanks++; next }
    index($0, begin) { skip = 1; blanks = 0; next }
    { for (; blanks > 0; blanks--) print ""; print }
    END { for (; blanks > 0; blanks--) print "" }
  ' "$file" > "$tmp" && cat "$tmp" > "$file"
  rm -f "$tmp"
  echo "Removed bashfig from $file"
}

# If an installed file has local changes that differ from the repository copy,
# keep a backup so they are not lost.
backup_if_modified() {
  local installed=$1 repo=$2 backup=$3
  if [ -f "$installed" ] && ! cmp -s "$installed" "$repo"; then
    cp "$installed" "$backup"
    echo "$installed had local changes; saved a copy to $backup"
  fi
}

if ! is_source_style && ! is_overwrite_style; then
  echo "bashfig does not appear to be installed."
  exit 0
fi

if is_source_style; then
  echo "Uninstalling bashfig (source style)..."
  backup_if_modified ~/.bashfig/bashrc bashrc ~/.bashfig-bashrc.bak
  backup_if_modified ~/.bashfig/vimrc vimrc ~/.bashfig-vimrc.bak
  remove_source_block ~/.bashrc
  remove_source_block ~/.vimrc
fi

if is_overwrite_style; then
  echo "Uninstalling bashfig (legacy overwrite style)..."
  backup_if_modified ~/.bashrc bashrc ~/.bashfig-bashrc.bak
  backup_if_modified ~/.vimrc vimrc ~/.bashfig-vimrc.bak

  # Very old versions kept the original bashrc here.
  if [ -f ~/.bashrc_system ]; then
    mv ~/.bashrc_system ~/.bashrc
  elif [ -f ~/.bashfig/system/.bashrc ]; then
    cp ~/.bashfig/system/.bashrc ~/.bashrc
  else
    rm -f ~/.bashrc
  fi
  echo "Restored original ~/.bashrc"

  # The legacy bashrc sourced ~/.machine_profile for machine-specific settings.
  # Move those settings into the restored ~/.bashrc so they aren't lost.
  if [ -f ~/.machine_profile ]; then
    {
      echo ""
      echo "# Settings migrated from ~/.machine_profile by bashfig"
      cat ~/.machine_profile
    } >> ~/.bashrc
    mv ~/.machine_profile ~/.machine_profile.bashfig-migrated
    echo "Appended ~/.machine_profile to ~/.bashrc (original kept as ~/.machine_profile.bashfig-migrated)"
  fi

  if [ -f ~/.bashfig/system/.vimrc ]; then
    cp ~/.bashfig/system/.vimrc ~/.vimrc
    echo "Restored original ~/.vimrc"
  else
    rm -f ~/.vimrc
  fi
fi

rm -rf ~/.bashfig

echo "bashfig uninstalled."
