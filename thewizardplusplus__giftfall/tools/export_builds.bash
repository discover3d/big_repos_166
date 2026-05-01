#!/usr/bin/env bash

declare -r script_path="$(dirname "$0")"
rm --recursive --force "$script_path"/../builds/{linux,windows,macos}

cat "$script_path/../export_presets.cfg" \
  | grep --perl-regexp '^(name|export_path)=' \
  | sed --regexp-extended 's/^(name|export_path)=//;s/^"//;s/"$//' \
  | paste --serial --delimiters '\t\n' \
  | while read -r; do
    declare name="$(echo "$REPLY" | cut -f1)"
    declare export_path="$(echo "$REPLY" | cut -f2)"

    declare export_directory="$(dirname "$export_path")"
    mkdir --parents "$export_directory"

    godot --no-window --path "$script_path/.." --export "$name" "$export_path"
    cp "$script_path"/../LICENSE* "$export_directory"

    declare export_archive_path="$export_path.zip"
    zip --recurse-paths --junk-paths "$export_archive_path" "$export_directory"
  done
