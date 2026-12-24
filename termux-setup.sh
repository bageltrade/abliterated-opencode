#!/data/data/com.termux/files/usr/bin/bash
# ABLITERATED for OpenCode — FULL Termux bootstrap (run this in bare Termux).
# Installs Ubuntu via proot-distro, installs opencode + ABLITERATED inside it,
# and drops the `abl` command on the Termux side that tunnels into the distro.
#   after this:   abl run "task"        (headless, works right from Termux)
#                 proot-distro login ubuntu   (then: oc  — for the interactive TUI)
set -e
RAW="https://raw.githubusercontent.com/bageltrade/abliterated-opencode/main/oc-setup.sh"

echo "[*] updating Termux packages..."
pkg update -y
pkg install -y proot-distro curl git

echo "[*] installing Ubuntu distro (one-time, ~25MB)..."
proot-distro install ubuntu 2>/dev/null || echo "[=] ubuntu already installed"

echo "[*] installing opencode + ABLITERATED inside Ubuntu..."
proot-distro login ubuntu -- bash -c "apt-get update -y && apt-get install -y curl ca-certificates && curl -fsSL $RAW | bash"

echo "[*] creating Termux-side 'abl' and 'oc' commands (both tunnel into Ubuntu)..."
for name in abl oc; do
  cat > "$PREFIX/bin/$name" <<'SH'
#!/data/data/com.termux/files/usr/bin/sh
exec proot-distro login ubuntu -- /root/.local/bin/oc "$@"
SH
  chmod +x "$PREFIX/bin/$name"
done

echo
echo "[+] DONE. Usage from Termux:"
echo "    abl run 'hello world — plan then build'            # headless one-shot"
echo "    oc run 'task'                                      # same thing (oc == abl on the Termux side)"
echo "    abl run --agent abliterated -m opencode/deepseek-v4.1-flash-free 'task'"
echo "    abl models                                          # list free models"
echo "    proot-distro login ubuntu                           # interactive shell -> type: oc (full TUI)"
