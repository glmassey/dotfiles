#!/usr/bin/env bash
# Builds the kit from kit/manifest: dist/kit-linux-x86_64.tar.gz and dist/kit-linux-aarch64.tar.gz, each with its
# .sha256 beside it. Every download is checked against the manifest's checksum, and the build stops on a mismatch.
# Runs on Linux and macOS; it only downloads and repacks, so it builds both architectures anywhere.
set -euo pipefail
cd "$(dirname "$0")/.."
sum() { if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
rm -rf dist
mkdir -p dist
for arch in x86_64 aarch64; do
    stage=$work/$arch/kit
    mkdir -p "$stage/bin"
    : > "$stage/VERSIONS"
    grep -v '^ *#' kit/manifest | grep -v '^ *$' | while read -r tool version a sha url take; do
        [ "$a" = "$arch" ] || continue
        file=$work/$arch-$tool.download
        curl -fsSL -o "$file" "$url"
        got=$(sum "$file")
        [ "$got" = "$sha" ] || { echo "$tool $arch: checksum is $got, the manifest says $sha" >&2; exit 1; }
        case $take in
            raw) install -m 755 "$file" "$stage/bin/$tool" ;;
            file:*) mkdir -p "$work/$arch-$tool"
                    tar -xzf "$file" -C "$work/$arch-$tool"
                    install -m 755 "$work/$arch-$tool/${take#file:}" "$stage/bin/$tool" ;;
            tree:*) mkdir -p "$work/$arch-$tool"
                    tar -xzf "$file" -C "$work/$arch-$tool"
                    mv "$work/$arch-$tool/${take#tree:}" "$stage/$tool"
                    ln -s "../$tool/bin/$tool" "$stage/bin/$tool" ;;
            *) echo "$tool: unknown take '$take'" >&2; exit 1 ;;
        esac
        echo "$tool $version" >> "$stage/VERSIONS"
    done
    [ -s "$stage/VERSIONS" ] || { echo "nothing in the manifest for $arch" >&2; exit 1; }
    cp bashrc init.lua "$stage/"
    out=dist/kit-linux-$arch.tar.gz
    COPYFILE_DISABLE=1 tar --no-xattrs -czf "$out" -C "$work/$arch" kit
    echo "$(sum "$out")  kit-linux-$arch.tar.gz" > "$out.sha256"
    echo "built $out ($(du -h "$out" | cut -f1 | tr -d ' ')): $(cut -d' ' -f1 "$stage/VERSIONS" | tr '\n' ' ')"
done
