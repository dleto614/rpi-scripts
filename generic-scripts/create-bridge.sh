#!/usr/bin/env bash

INTERFACES_TO_BRIDGE=()

BRIDGE_INTERFACE=""

usage() {
    echo "Usage: $0 [ -i LIST OF INTERFACES TO ENSLAVE TO THE BRIDGE (e.g. usb0,eth0 ) ]
                    [ -b BRIDGE TO CREATE ( e.g. br0 )]
                    [ -h HELP ]" 1>&2
}

exit_error() { # Function: Exit with error
  usage
  echo "-------------"
  echo "Exiting!"
  exit 1
}

while getopts "i:b:h" opt
do
    case ${opt} in
        i)
            IFS=',' read -r -a INTERFACES_TO_BRIDGE <<< "$OPTARG" 
            ;;
        b)
            BRIDGE_INTERFACE="${OPTARG}"
            ;;
        h)
            exit_error
            ;;
    esac
done

# Create the bridge.
echo "[*] Create bridge on interface: $BRIDGE_INTERFACE"
    
# Command to create bridge:  ip link add br0 type bridge
sudo ip link add "$BRIDGE_INTERFACE" type bridge

# Loop through the list of interfaces and enslave to the bridge we created above.
for interface in "${INTERFACES_TO_BRIDGE[@]}"
do
    echo "[*] Bridging $interface to the bridge: $BRIDGE_INTERFACE"
    
    # Command: sudo ip link set eth0 master br0
    sudo ip link set "$interface" master "$BRIDGE_INTERFACE"
    sudo ip link set "$interface" up

done

# Bring up the bridge.
sudo ip link set "$BRIDGE_INTERFACE" up

echo "[*] Done setting up the bridge. To check run 'brctl show'"