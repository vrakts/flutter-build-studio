#!/bin/bash
# Unpacks dist/release and opens the program, as a user would: it must still
# be running after a while. Leaves dist/screenshot.png. For the workflow.
set -euo pipefail
cd "$(dirname "$0")/.."
dir=dist/smoke
rm -rf "$dir"
mkdir -p "$dir"
case "$(uname)" in
  Linux)
    tar -C "$dir" -xzf dist/release/*.tar.gz
    ldd "$dir"/*/flutter_build_studio "$dir"/*/lib/*.so | grep "not found" && exit 1
    xvfb-run -a -s "-screen 0 1400x900x24" bash -c '
      "$0"/*/flutter_build_studio & pid=$!
      sleep 20
      import -window root dist/screenshot.png
      kill -0 $pid && kill $pid' "$dir"
    ;;
  Darwin)
    ditto -x -k dist/release/*.zip "$dir"
    app=$(echo "$dir"/*/*.app)
    open "$app"
    sleep 20
    screencapture -x dist/screenshot.png || true
    # By exact command: "pkill -f" also stopped this script.
    pid=$(ps -axo pid=,command= | awk '{ id = $1; sub(/^ *[0-9]+ /, "") } /^\/.*\/MacOS\/Flutter Build Studio/ { print id; exit }')
    echo "Running as: ${pid:-nothing}"
    if [ -z "$pid" ]; then
      echo "It is not running. Started directly, it says:"
      "$app/Contents/MacOS/Flutter Build Studio" & pid=$!
      sleep 8
      kill $pid && echo "Started directly, it runs."
      for f in ~/Library/Logs/DiagnosticReports/*lutter*; do echo "$f"; head -c 2500 "$f"; done
      exit 1
    fi
    kill "$pid"
    ;;
  *)
    powershell -NoProfile -Command '
      Expand-Archive dist/release/*.zip dist/smoke
      $p = Start-Process -PassThru (Get-Item dist/smoke/*/FlutterBuildStudio.exe)
      Start-Sleep 20
      Add-Type -AssemblyName System.Windows.Forms, System.Drawing
      try {
        $b = [Windows.Forms.Screen]::PrimaryScreen.Bounds
        $i = New-Object Drawing.Bitmap $b.Width, $b.Height
        [Drawing.Graphics]::FromImage($i).CopyFromScreen($b.Location, [Drawing.Point]::Empty, $b.Size)
        $i.Save("$PWD/dist/screenshot.png")
      } catch { "No screenshot: $_" }
      if ($p.HasExited) { exit 1 }
      Stop-Process $p.Id'
    ;;
esac
rm -rf "$dir"
echo "It opened and kept running."
