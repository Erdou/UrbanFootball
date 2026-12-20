#!/bin/bash
# real Always-On run on fr965 with the Save? confirmation shown: usage aodrun.sh <name> <prg-in-container>
A="python3 -I $S/req/pr6j/aod.py $1"
sleep $((RANDOM % 4)); while [ "$(docker ps -q | wc -l)" -ge 4 ]; do sleep 7; done
$A start; $A load fr965 $2
$A key fr965 enter 1; $A key fr965 enter 1; $A key fr965 enter 1; $A key fr965 enter 1; $A key fr965 enter 1
$A key fr965 enter 0.3; sleep 4
$A key fr965 up 0.5; sleep 4
$A key fr965 enter 2; $A key fr965 down 1; $A key fr965 enter 1.5
$A shot 01-save-high
$A click 73 12; $A move 112 959; $A move 200 959; $A click 370 984 1.5
$A click 19 12; $A click 104 237 2
id=$($A xdo "search --name Burn-In" | head -1); $A xdo "windowmove $id 690 150"; sleep 2
$A shot 02-save-aod
sleep 62
$A shot 03-save-aod-next-minute
$A key fr965 esc 2
$A shot 04-menu-aod
$A stop; echo "aod $1 done"
