#!/bin/bash

cd /home/pi/Desktop

RANDOM=$$

# Path to the file
FILE="/home/pi/Desktop/nvalues.txt"

# Default values
DEFAULT_T1=140
DEFAULT_T2=65

# Check if file exists and load values, otherwise use defaults
if [[ -f "$FILE" ]]; then
    # Read first two values from the file
    read T1 T2 < "$FILE"
else
    T1=$DEFAULT_T1
    T2=$DEFAULT_T2
fi

T3=$((T1))
T4=$((T2))

# Path to the file
FILE="/home/pi/Desktop/power.txt"

if [[ -f "$FILE" ]]; then
    # Read the value from the file into C
    C=$(<"$FILE")
else
    # Default to 2 if file not found
    C=2
fi

echo "C is " $C

# Function to start/reset all modules (NORMAL MODE)
start_modules() {
    echo ">>> [$(date)] Starting / Resetting all modules (NORMAL MODE)..."
    sudo pkill -f "adf4351[0-9]*"

    /tmp/ramdisk/adf4351 1000 25000000 $C $T1 $T2&
    /tmp/ramdisk/adf43512 1000 25000000 $C $T1 $T2&
    /tmp/ramdisk/adf43513 1000 25000000 $C $T3 $T4&
    /tmp/ramdisk/adf43514 1000 25000000 $C $T1 $T2&
    /tmp/ramdisk/adf43515 1000 25000000 $C $T1 $T2&
    /tmp/ramdisk/adf43516 1000 25000000 $C $T1 $T2&
    /tmp/ramdisk/adf43517 1000 25000000 $C $T1 $T2&
    /tmp/ramdisk/adf43518 1000 25000000 $C $T1 $T2&
    /tmp/ramdisk/adf43519 1000 25000000 $C $T1 $T2&
}

# Initial start of modules
start_modules

# Initialize loop counter
ITER=0
ITER2=0

echo "......................NORMAL MODE......................$D"
echo "......................NORMAL MODE......................$D"
echo "......................NORMAL MODE......................$D"
echo "......................NORMAL MODE......................$D"
echo "......................NORMAL MODE......................$D"
echo "......................NORMAL MODE......................$D"
echo "......................NORMAL MODE......................$D"
echo "......................NORMAL MODE......................$D"
echo "......................NORMAL MODE......................$D"
echo "......................NORMAL MODE......................$D"
echo "......................NORMAL MODE......................$D"

FILE="/tmp/ramdisk/SG3.TXT"

SG1=$(grep -oE '[0-9]+([.][0-9]+)?' "$FILE" | head -n 1)
SG2=$(grep -oE '[0-9]+([.][0-9]+)?' "$FILE" | tail -n 1)

echo "SG1=$SG1"
echo "SG2=$SG2"

# Timer configuration for 10-minute reset (600 seconds)
RESET_INTERVAL=120
LAST_RESET=$SECONDS

while :
do
    # Check if 10 minutes (600 seconds) have elapsed
    if (( SECONDS - LAST_RESET >= RESET_INTERVAL )); then
        echo ">>> [10-Minute Timer Reached] Resetting all modules..."
        start_modules
        LAST_RESET=$SECONDS
    fi

    ITER=$((ITER + 1))
    ITER2=$((ITER + 1))
    sleep 1

    # Every 8 iterations, trigger loadrd
    if (( ITER % 8 == 0 )); then

        SG_COUNT=$((SG2 - SG1 + 1))

        # Do not trigger loadrd if range contains fewer than 10 values
        if (( SG_COUNT >= 10 )); then

            if (( SG_COUNT < 400 )); then
                # Small ranges: minimum 30%, maximum 50%
                MIN_PARAM=1
                MAX_PARAM=6
            else
                # Larger ranges: minimum 25%, maximum 50
                MIN_PARAM=2
                MAX_PARAM=50
            fi
            # Ensure valid random range
            (( MIN_PARAM < 1 )) && MIN_PARAM=1

            RAND_PARAM=$(( (RANDOM % (MAX_PARAM - MIN_PARAM + 1)) + MIN_PARAM ))

            echo ">>> [ITERATION $ITER] Triggering loadrd: SG1=$SG1 SG2=$SG2 RAND_PARAM=$RAND_PARAM"

            sudo /home/pi/Desktop/loadrd "$SG1" "$SG2" "$RAND_PARAM" &
        else
            echo ">>> [ITERATION $ITER] Skipping loadrd: SG range count ($SG_COUNT) is below 10"
        fi
    fi

    if (( ITER2 % 2 == 0 )); then
        echo "......................NORMAL MODE......................$D"
        echo "......................NORMAL MODE......................$D"
        echo "......................NORMAL MODE......................$D"
        echo "......................NORMAL MODE......................$D"
        echo "......................NORMAL MODE......................$D"
        echo "......................NORMAL MODE......................$D"
        echo "......................NORMAL MODE......................$D"
        echo "......................NORMAL MODE......................$D"
        echo "......................NORMAL MODE......................$D"
        echo "......................NORMAL MODE......................$D"
        echo "......................NORMAL MODE......................$D"
    fi

done
