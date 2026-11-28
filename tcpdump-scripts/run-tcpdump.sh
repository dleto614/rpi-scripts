#!/usr/bin/env bash

# Shell script for tcpdump with cli arguments for network tap like stuff...
# Command: sudo tcpdump -i br0 -nn -e -w output.pcap

INTERFACE=""

OUTPUT_FILE="/var/log/tcpdump/tap-$(date +%Y-%m-%d-%H%M%S).pcap"

usage() { # Print the usage
    echo "Usage: $0 [ -i INTERFACE TO SNIFF ON ]
                    [ -h HELP ]" 1>&2
}

exit_error() { # Function: Exit with error
  usage
  echo "-------------"
  echo "Exiting!"
  exit 1
}

while getopts "i:h" opt
do
    case ${opt} in
        i)
            INTERFACE="${OPTARG}"
            ;;
        h)
            exit_error
            ;;
    esac
done

# Check if tcpdump exists:
if ! command -v tcpdump &>/dev/null # Kind of ugly.
then
    echo "[!] tcpdump not installed. Install tcpdump and run again."
    exit 1
fi

# Check if an interface was inputted.
if [[ -z "$INTERFACE" ]]
then
    echo "[!] An interface must be inputted"
    echo ""
    echo "---------------"
    exit_error
    exit 1
fi

echo "[*] Creating new directory to store the pcap files (this is done on every run with mkdir -p)"
sudo mkdir -p /var/log/tcpdump

# Run tcpdump command:
sudo tcpdump -i "$INTERFACE" -nn -e -w "$OUTPUT_FILE" &>/dev/null &

# Wait till the output file is created before throwing an error.
# I have no idea if this works correctly...
until [[ -e "$OUTPUT_FILE" ]]
do
    # We use kill -0 PID which  checks for the 
    # existence of the process identified by the PID. 
    # It does not send any signals to the process.
    # ---------------------------------------------------
    # This is a new concept for me and one of the ways to check if tcpdump actually started.
    kill -0 $! 2>/dev/null || { 
        echo "[!] tcpdump failed to start" >&2
        exit 1
    }

    sleep 0.1
done

echo "[+] Capturing on $INTERFACE (PID $!) -> $OUTPUT_FILE"