#!/bin/bash
brightnessctl s +5%
qs ipc call osd handle "brightness:$(brightnessctl g)"
