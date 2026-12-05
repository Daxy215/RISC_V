#!/usr/bin/env bash
set -Eeuo pipefail

# Gowin installation
GOWIN="$HOME/Documents/Gowin_V1.9.11.03_Education_Linux"
IDE="$GOWIN/IDE/bin"
PROG="$GOWIN/Programmer/bin"

# Tang Nano 20K settings
DEVICE="GW2AR-18C"
CABLE_INDEX=5

# Usage: ./gowin-build.sh project.gprj [sram|flash]
PROJECT="${1:-}"
MODE="${2:-sram}"

if [[ -z "$PROJECT" || ! -f "$PROJECT" ]]; then
    echo "Usage: $0 project.gprj [sram|flash]"
    exit 1
fi

if [[ "$MODE" != "sram" && "$MODE" != "flash" ]]; then
    echo "Mode must be sram or flash"
    exit 1
fi

PROJECT="$(realpath "$PROJECT")"
PROJECT_DIR="$(dirname "$PROJECT")"
PROJECT_NAME="$(basename "$PROJECT" .gprj)"

GWSH="$IDE/gw_sh"
PROGRAMMER="$PROG/programmer_cli"

if [[ ! -x "$GWSH" || ! -x "$PROGRAMMER" ]]; then
    echo "ERROR: Gowin executables not found."
    exit 1
fi

echo "======================================"
echo " Gowin FPGA Build"
echo " Project: $PROJECT_NAME"
echo " Device:  $DEVICE"
echo " Mode:    $MODE"
echo "======================================"

# Create Tcl build script
TCL_SCRIPT="$(mktemp --suffix=.tcl)"
trap 'rm -f "$TCL_SCRIPT"' EXIT

# Tcl brace quoting cannot safely represent paths containing braces.
if [[ "$PROJECT" == *'{'* || "$PROJECT" == *'}'* ]]; then
    echo "ERROR: Project path must not contain { or }"
    exit 1
fi

cat > "$TCL_SCRIPT" <<EOF
puts "Opening project..."
open_project {$PROJECT}

puts "Enabling SystemVerilog 2017..."
set_option -verilog_std sysv2017

puts "Setting top module to soc..."
set_option -top_module soc

puts "Running synthesis and place & route..."
run all

puts "Build completed."
EOF

# Run synthesis and PnR
echo
echo "[1/3] SYNTHESIS + PLACE AND ROUTE"

cd "$PROJECT_DIR"

echo "Removing previous synthesis and PnR outputs..."
rm -rf "$PROJECT_DIR/impl/gwsynthesis"
rm -rf "$PROJECT_DIR/impl/pnr"

export LD_LIBRARY_PATH="$IDE/../lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

"$GWSH" "$TCL_SCRIPT" 2>&1 | tee gowin-build.log

# Find generated bitstream
BITSTREAM="$PROJECT_DIR/impl/pnr/$PROJECT_NAME.fs"

if [[ ! -f "$BITSTREAM" ]]; then
    echo "Expected bitstream not found: $BITSTREAM"

    mapfile -t FS_FILES < <(
        find "$PROJECT_DIR/impl/pnr" -maxdepth 1 -type f -name '*.fs' 2>/dev/null
    )

    if [[ "${#FS_FILES[@]}" -eq 1 ]]; then
        BITSTREAM="${FS_FILES[0]}"
    else
        echo "Could not uniquely identify the generated bitstream."
        printf '%s\n' "${FS_FILES[@]}"
        exit 1
    fi
fi

echo
echo "Bitstream: $BITSTREAM"

# Program FPGA
echo
echo "[2/3] PROGRAMMING FPGA"

cd "$PROG"

if [[ "$MODE" == "sram" ]]; then
    echo "Programming FPGA SRAM (temporary configuration)..."

    sudo env LD_LIBRARY_PATH="$PROG" \
        "$PROGRAMMER" \
        --device "$DEVICE" \
        --run 2 \
        --fsFile "$BITSTREAM" \
        --cable-index "$CABLE_INDEX"

else
    echo "Programming external SPI flash (persistent configuration)..."

    read -r -p "This will erase/program external flash. Continue? [y/N] " ANSWER
    [[ "$ANSWER" =~ ^[Yy]$ ]] || exit 0

    sudo env LD_LIBRARY_PATH="$PROG" \
        "$PROGRAMMER" \
        --device "$DEVICE" \
        --run 36 \
        --spiaddr 0x000000 \
        --fsFile "$BITSTREAM" \
        --cable-index "$CABLE_INDEX"
fi

echo
echo "[3/3] DONE!"
echo "======================================"
echo " Build and programming successful."
echo "======================================"
