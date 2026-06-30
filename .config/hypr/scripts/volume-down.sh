#!/bin/bash
pamixer -d 5
qs ipc call osd handle "volume:$(pamixer --get-volume)"
