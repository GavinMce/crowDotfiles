#!/bin/bash
pamixer -i 5
qs ipc call osd handle "volume:$(pamixer --get-volume)"
