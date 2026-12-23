#!/usr/bin/env bash

# Usage: stress.sh [OPTIONS] wrongFile slowFile generatorFile testNum

set -euo pipefail
IFS=$'\n\t'

for arg in "$@"; 
do
    if [[ $arg == "--help" || $arg == "-h" ]]; then
        cat << EOM
Usage: stress.sh [OPTIONS] wrongFile slowFile generatorFile testNum

Options:
  -s, --skip
      Skips compilation of the 3 files provided, assuming that they have already been compiled.
  -h, --help
      Print help.
EOM
        exit 0
    fi
done

compileFlag=0
if [[ $1 == "--skip" || $1 == "-s" ]]; then
    compileFlag=1
    shift
fi

if [[ $# -ne 4 ]]; then
    echo "$# arguments given, expected 4."
    echo "Usage: stress.sh <wrong> <slow> <generator> <testNum>"
    exit 1
fi

# Check argument validity
for arg in "${@:1:3}"; 
do
    if [[ ! ($arg == *.cpp || $arg != *.* ) ]]; then
        echo "Input files must have .cpp or no file extension."
        exit 1
    fi
    if [[ ! -f $arg ]]; then
        echo "Input file $arg does not exist."
        exit 1
    fi
done

if ! [[ "$4" =~ ^[0-9]+$ ]]; then
    echo "Integer expected for 4th argument, number of tests."
    exit 1
fi

# Build the files (if needed).
binaries=()
for arg in "${@:1:3}"; 
do
    buildFile=${arg%.*} # Trim ".cpp" if present.
    if [[ $compileFlag == 0 ]]; then
        echo "Compiling $buildFile.cpp"
        g++ -std=c++17 -Wall -o "$(pwd)/bin/$buildFile" "$buildFile.cpp" 
    fi
    binaries+=("$(pwd)/bin/$buildFile")
done

# Check that binaries are there
for binary in "${binaries[@]}"; do
    if [[ ! -f $binary ]]; then
        echo "Binary $binary not present."
        exit 1
    fi
done

for ((testNum=0;testNum<$4;testNum++))
do
    ${binaries[2]} $testNum > input
    ${binaries[1]} < input > outSlow
    ${binaries[0]} < input > outWrong
    # cat outSlow
    # cat outWrong
    if ! (cmp --quiet "outWrong" "outSlow")
    then
        echo "Error found!"
        echo "Input:"
        cat input
        echo "Wrong Output:"
        cat outWrong
        echo "Slow Output:"
        cat outSlow
        exit
    fi
done
echo "Passed $4 tests"
