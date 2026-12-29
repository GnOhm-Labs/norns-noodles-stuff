# electractrl: an Electra One mk2 for norns

| On the Electra | |
|---|---|
| **GRID** | a 16 x 8 grid |
| **ARC** | a four ring arc |
| **CC** | 16 knobs on any parameter of the script |
| **XY** | an X/Y pad over up to six parameters |
| **NOODLES** | E1-E3, K1-K3, volume, mute |

Works on a norns by itself, and with [Noodles](https://github.com/GnOhm-Labs/noodles) (norns on
Windows). Tested on a mk2 only.

## On a norns
1. In the Electra One app, **Import project** and pick `noodles.epr`. In its **Lua** tab, replace
   what is there with the contents of `noodles.lua`, save, and send it to the Electra.
2. Copy the folders `electractrl` and `electratest` to `dust/code` on the norns.
3. SYSTEM > MODS, turn on `electractrl`, and restart.
4. Plug the Electra into the norns with USB. Or use 5-pin MIDI, **both ways** (in and out), and
   then pick the port under SYSTEM > MODS > electractrl, "Electra on". On a norns shield the DIN
   sockets show as **DIN (virtual)**. 5-pin MIDI is much slower
   than USB, so busy grid and arc lights may lag.

**5-pin MIDI: knobs work but the Electra stays dark?** Nothing is getting back to it. Check that
the norns' MIDI out goes into the Electra's MIDI in, and that any minijack (TRS) MIDI setting or
adapter is the right type, **A or B**. Some norns shields have a switch or setting for it.

## Check it
Load **electratest** and touch everything on the Electra: each line on the screen turns to OK
when it arrives. It picks its own knobs and X/Y slots.

## Using it
SYSTEM > MODS > electractrl gives the 16 knobs and the X/Y slots their parameters, kept for each
script: E2 picks a knob or slot, E3 the parameter, K2 goes back. On a norns by itself the row of
buttons at the top of the NOODLES page does nothing.

With Noodles, the mod comes with the installer (from the version after 0.1.5), and the knobs are
picked in Noodles.

Tested on a norns shield over 5-pin MIDI, and with Noodles over USB. USB straight into a norns is
not tested yet.

GPL-3.0. Made by GnOhm-Labs together with Claude Code.
