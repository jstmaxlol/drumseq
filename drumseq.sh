#!/usr/bin/env bash

BPM=160
LOOP=0
VERBOSE=0
SEQ_PRE=()
SEQ_LOOP=()
TMPDIR=$(mktemp -d)
KITDIR=""

usage() {
    command -v figlet >/dev/null 2>&1 && figlet drumseq || printf "==drumseq==\n===========\n"

    echo "usage: drumseq [options] [pattern]"
    echo
    echo "options:"
    echo "  -x           loop pattern indefinitely"
    echo "  -bpm=VAL     set tempo in BPM (default 120)"
    echo "  -v           verbose mode (print info)"
    echo "  -d DIR       use drum kit from DIR instead of generating sounds"
    echo
    echo "pattern elements:"
    echo "  k   kick            (kick.wav)"
    echo "  s   snare           (snare.wav)"
    echo "  ch  closed hi-hat   (chihat.wav)"
    echo "  h   open hi-hat     (ohihat.wav)"
    echo
    echo "notes:"
    echo "  press 'q' at any time to quit"
    echo
    echo "split sequence example:"
    echo "  drumseq -x -v -bpm=120 k k s - k k k s"
    echo "  => plays 'k k s' once, then loops 'k k k s' indefinitely"
    exit 1
}

cleanup() {
    [ $VERBOSE -eq 1 ] && echo "=> cleaning up temporary drum files .."
    [ -z "$KITDIR" ] && rm -rf "$TMPDIR"
}
trap cleanup EXIT

if [ $# -eq 0 ]; then
    usage
fi

# --- parse options first ---
SEQ_ARGS=()
while [ $# -gt 0 ]; do
    case "$1" in
        -x) LOOP=1 ;;
        -v) VERBOSE=1 ;;
        -bpm=*) BPM="${1#*=}" ;;
        -d) KITDIR="$2"; shift ;;
        -h|--help) usage ;;
        --) shift; break ;; # end of options
        *) SEQ_ARGS+=("$1") ;; # everything else goes to sequences
    esac
    shift
done

# --- parse sequences from SEQ_ARGS ---
PARSE_LOOP=0
for arg in "${SEQ_ARGS[@]}"; do
    if [ "$arg" = "-" ]; then
        PARSE_LOOP=1
        continue
    fi
    if [ $PARSE_LOOP -eq 0 ]; then
        SEQ_PRE+=("$arg")
    else
        SEQ_LOOP+=("$arg")
    fi
done

# fallback: if no '-' was provided, loop sequence = pre-sequence
if [ ${#SEQ_LOOP[@]} -eq 0 ]; then
    SEQ_LOOP=("${SEQ_PRE[@]}")
fi

command -v figlet >/dev/null 2>&1 && figlet drumseq || printf "==drumseq==\n===========\n"

# --- drum durations (for reference only) ---
dur_k=0.15
dur_s=0.1
dur_h=1
dur_ch=0.02
dur_oh=0.07

# --- generate or load drum sounds ---
declare -A DRUMS
if [ -n "$KITDIR" ]; then
    [ $VERBOSE -eq 1 ] && echo "=> using drum kit from $KITDIR"
    DRUMS[k]="$KITDIR/kick.wav"
    DRUMS[s]="$KITDIR/snare.wav"
    DRUMS[h]="$KITDIR/ohihat.wav"
    DRUMS[ch]="$KITDIR/chihat.wav"
else
    [ $VERBOSE -eq 1 ] && echo "=> generating drum sounds in $TMPDIR..."
    sox -n -r 44100 -c 1 "$TMPDIR/kick.wav" synth $dur_k sine 60-40 fade 0 $dur_k 0.03
    # improved 707 snare
    sox -n -r 44100 -c 1 "$TMPDIR/snare.wav" \
        synth 0.04 sine 180 fade 0 0.04 0.005 \
        synth 0.06 whitenoise band -n 1500 2500 fade 0 0.06 0 |
    sox - -n gain -n -3 "$TMPDIR/snare.wav"
    sox -n -r 44100 -c 1 "$TMPDIR/ohihat.wav" synth $dur_h whitenoise highpass 7000 fade 0 0.4 0.3
    sox -n -r 44100 -c 1 "$TMPDIR/chihat.wav" synth $dur_ch whitenoise highpass 7000 fade 0 0.01 0

    DRUMS[k]="$TMPDIR/kick.wav"
    DRUMS[s]="$TMPDIR/snare.wav"
    DRUMS[h]="$TMPDIR/ohihat.wav"
    DRUMS[ch]="$TMPDIR/chihat.wav"
fi

play_drum() {
    local d=$1
    local file=${DRUMS[$d]}
    if [ ! -f "$file" ]; then
        echo "=> error: drum file '$file' missing!"
        return
    fi
    [ $VERBOSE -eq 1 ] && echo "=> playing $d ($file)"
    aplay -q "$file" &  # background so the tempo grid stays exact
}

DELAY=$(awk "BEGIN {print 60/$BPM}")

run_seq() {
    local SEQ=("$@")
    for d in "${SEQ[@]}"; do
        if read -t 0.01 -n1 key; then
            [ "$key" = "q" ] && exit
        fi
        play_drum $d
        sleep $DELAY
    done
}

# --- play first sequence once ---
if [ ${#SEQ_PRE[@]} -gt 0 ]; then
    [ $VERBOSE -eq 1 ] && echo "=> playing initial sequence once..."
    run_seq "${SEQ_PRE[@]}"
fi

# --- loop sequence if requested ---
if [ $LOOP -eq 1 ]; then
    [ $VERBOSE -eq 1 ] && echo "=> looping sequence at $BPM BPM..."
    while true; do
        run_seq "${SEQ_LOOP[@]}"
    done
else
    [ $VERBOSE -eq 1 ] && echo "=> sequence finished."
fi

