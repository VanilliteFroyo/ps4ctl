#!/bin/bash

set -euo pipefail

TEMP_CRIT="/sys/class/hwmon/hwmon0/temp1_crit"

set_temp_threshold() {
    local temp="$1"

    if [[ ! "$temp" =~ ^[0-9]+$ ]]; then
        echo "error: temperature must be an integer in millicelsius." >&2
        exit 1
    fi

    if [[ ! -w "$TEMP_CRIT" ]]; then
        echo "error: use doas/sudo or just run as root. smh" >&2
        exit 1
    fi

    printf '%s\n' "$temp" > "$TEMP_CRIT"
    echo "fan temperature threshold set to ${temp}."
}

set_cpu_settings() {
    local governor="$1"
    local freq="$2"

    case "$governor" in
        performance|schedutil)
            ;;
        *)
            echo "error: invalid governor '$governor'." >&2
            echo "Available governors: performance|schedutil" >&2
            exit 1
            ;;
    esac

    if ! command -v cpupower >/dev/null 2>&1; then
        echo "error: run yay -S cpupower, then come back" >&2
        exit 1
    fi

    cpupower frequency-set \
        -g "$governor" \
        -d "$freq" \
        -u "$freq"

    echo "CPU governor set to $governor"
    echo "CPU frequency set to $freq"
}

set_led() {
    local led="$1"
    local led_path

    case "$led" in
        blue)
            led_path="/sys/class/leds/ps4:blue:status/brightness"
            ;;
        orange_blue)
            led_path="/sys/class/leds/ps4:orange_blue:status/brightness"
            ;;
        orange_white_blue)
            led_path="/sys/class/leds/ps4:orange_white_blue:status/brightness"
            ;;
        pink_blue)
            led_path="/sys/class/leds/ps4:pink_blue:status/brightness"
            ;;
        purple)
            led_path="/sys/class/leds/ps4:purple:status/brightness"
            ;;
        white)
            led_path="/sys/class/leds/ps4:white:status/brightness"
            ;;
        orange)
            led_path="/sys/class/leds/ps4:orange:status/brightness"
            ;;
        orange_white)
            led_path="/sys/class/leds/ps4:orange_white:status/brightness"
            ;;
        pink)
            led_path="/sys/class/leds/ps4:pink:status/brightness"
            ;;
        pulsate_orange)
            led_path="/sys/class/leds/ps4:pulsate_orange:status/brightness"
            ;;
        violet_blue)
            led_path="/sys/class/leds/ps4:violet_blue:status/brightness"
            ;;
        white_blue)
            led_path="/sys/class/leds/ps4:white_blue:status/brightness"
            ;;
        *)
            echo "error: invalid LED '$led'." >&2
            echo "Available LEDs:" >&2
            echo "  blue" >&2
            echo "  orange_blue" >&2
            echo "  orange_white_blue" >&2
            echo "  pink_blue" >&2
            echo "  purple" >&2
            echo "  white" >&2
            echo "  orange" >&2
            echo "  orange_white" >&2
            echo "  pink" >&2
            echo "  pulsate_orange" >&2
            echo "  violet_blue" >&2
            echo "  white_blue" >&2
            exit 1
            ;;
    esac

    if [[ ! -w "$led_path" ]]; then
        echo "error: use doas/sudo or just run as root. smh" >&2
        exit 1
    fi

    printf '1\n' > "$led_path"
    echo "LED set to $led."
}

temp=""
governor=""
freq=""
led=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        -temp)
            [[ $# -ge 2 ]] || {
                echo "Error: -temp requires a value." >&2
                exit 1
            }
            temp="$2"
            shift 2
            ;;

        -governor)
            [[ $# -ge 2 ]] || {
                echo "Error: -governor requires a value." >&2
                exit 1
            }
            governor="$2"
            shift 2
            ;;

        -freq)
            [[ $# -ge 2 ]] || {
                echo "Error: -freq requires a value." >&2
                exit 1
            }
            freq="$2"
            shift 2
            ;;

        -led)
            [[ $# -ge 2 ]] || {
                echo "Error: -led requires a value." >&2
                exit 1
            }
            led="$2"
            shift 2
            ;;

        *)
            echo "Error: unknown option '$1'." >&2
            echo "Usage: sudo $0 [-temp MILLICELSIUS] [-governor GOVERNOR] [-freq FREQUENCY] [-led LED]" >&2
            exit 1
            ;;
    esac
done

if [[ -n "$temp" ]]; then
    set_temp_threshold "$temp"
fi

if [[ -n "$governor" || -n "$freq" ]]; then
    if [[ -z "$governor" || -z "$freq" ]]; then
        echo "Error: -governor and -freq must be used together." >&2
        exit 1
    fi

    set_cpu_settings "$governor" "$freq"
fi

if [[ -n "$led" ]]; then
    set_led "$led"
fi
