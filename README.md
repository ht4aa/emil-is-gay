# Drifting System (Roblox / A-Chassis 6)

Arcade-style drift scoring for Roblox racing games using A-Chassis 6 vehicles. No per-car edits required: the client auto-detects A-Chassis cars when a player sits in them.

## Features

- Live drift detection via slip angle and speed
- Combo multiplier that builds while you keep drifting and chains short transitions
- Banks score on clean drift exit, discards on crash
- Tire smoke particles on rear wheels, scaled with drift intensity
- HUD with live pending score, multiplier, and `DRIFT!` callout
- Authoritative server score with sanity caps to deter exploits

## Install

1. Install [Rojo](https://rojo.space/).
2. From the repo root, run `rojo serve`.
3. In Roblox Studio, install the Rojo plugin and connect.
4. Place an A-Chassis 6 car in `Workspace`. That's it — sit in it and drive.

## Tuning

All knobs live in `src/ReplicatedStorage/DriftSystem/DriftConfig.luau`. Adjust angles, speeds, multiplier behavior, and smoke rate without touching any other file.

## Layout

```
src/ReplicatedStorage/DriftSystem/   shared modules + tuning
src/ServerScriptService/             authoritative score handler
src/StarterPlayer/StarterPlayerScripts/DriftClient/   per-player loop, FX, HUD
```
