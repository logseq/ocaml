#!/bin/bash
# Diagnostic probe for MSVC detection on windows-11-arm runners.
cd /tmp
curl -fsSL -o msvs.tgz "https://github.com/logseq/msvs-tools/archive/c98cb8cfb5523bd9aaf7e9bc06e96545f2703ec0.tar.gz"
rm -rf msvs && mkdir msvs && cd msvs && tar xzf ../msvs.tgz --strip-components=1

echo "=== 1. vswhere enumeration ==="
VSW="$(cygpath "$(printenv 'ProgramFiles(x86)')\Microsoft Visual Studio\Installer\vswhere.exe")"
echo "vswhere: $VSW"
[ -x "$VSW" ] || { echo "VSWHERE MISSING"; exit 1; }
VSINSTALL=$("$VSW" -products '*' -property installationPath | head -1 | tr -d '\r')
echo "installationPath: $VSINSTALL"

echo "=== 2. vcvarsall direct arm64 test ==="
VCVARS=$(cygpath "$VSINSTALL\VC\Auxiliary\Build\vcvarsall.bat")
echo "vcvarsall: $VCVARS"
ls -la "$VCVARS" | head -1
WVC=$(cygpath -w "$VCVARS")
echo "--- vcvarsall arm64:"
cmd //c "\"$WVC\" arm64 >nul 2>&1 && echo VCVARS-ARM64-OK && where cl && where link" 2>&1 | tr -d '\r' | head -5
echo "--- vcvarsall x64:"
cmd //c "\"$WVC\" x64 >nul 2>&1 && echo VCVARS-X64-OK && where cl" 2>&1 | tr -d '\r' | head -3
echo "--- arm64 lib layout check:"
cmd //c "\"$WVC\" arm64 >nul 2>&1 && echo LIB=%LIB% && echo INCLUDE=%INCLUDE%" 2>&1 | tr -d '\r' | grep -E "^(LIB|INCLUDE)" | head -2 | cut -c1-300

echo "=== 3. msvs-detect --arch=arm64 -d2 ==="
bash ./msvs-detect -d2 --arch=arm64 > detect-out.txt 2> detect-err.txt
echo "rc=$?"
echo "--- debug stderr tail:"
tail -25 detect-err.txt
echo "--- stdout:"
cat detect-out.txt

echo "=== 4. msvs-opam arm64 (conf-msvcarm64 build simulation) ==="
bash ./msvs-opam arm64 conf-msvcarm64 ./msvs-detect > opam-out.txt 2>&1
echo "rc=$?"
tail -8 opam-out.txt
ls conf-msvcarm64.config* 2>/dev/null && head -20 conf-msvcarm64.config
