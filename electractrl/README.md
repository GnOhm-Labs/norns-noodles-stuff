# electractrl: an Electra One mk2 for norns

| On the Electra | |
|---|---|
| **GRID** | a 16 x 8 grid |
| **ARC** | a four ring arc |
| **CC** | 16 knobs on any parameter of the script |
| **XY** | an X/Y pad over up to six parameters |
| **SEQ** | an 8 step sequencer |
| **NOODLES** | E1-E3, K1-K3, volume, mute |

Works on a norns by itself, and with [Noodles](https://github.com/GnOhm-Labs/noodles) (norns on
Windows). Tested on a mk2 only.

**The download holds two things for your norns: a mod and a script.**

| Folder | What it is | How you use it |
|---|---|---|
| `electractrl` | the **mod**, which does the work | switch it on once under SYSTEM > MODS |
| `electratest` | a **script**, to check that everything gets through | load it under SELECT, when you want to test |

## Putting them on a norns
1. Download `electractrl-1.1.zip` and unzip it.
2. Turn the norns on and join it to the same Wi-Fi as your computer.
3. Open its files:
   - **Windows:** type `\\norns.local\dust\code` in the address bar of File Explorer
   - **Mac:** in Finder, Go > Connect to Server, `smb://norns.local`, then open `dust/code`

   The login is the norns' own (name `we`, password `sleep` unless you have changed it).
4. Drag the folders `electractrl` (the mod) and `electratest` from the zip into `code`. The mod
   must end up as `dust/code/electractrl/lib/mod.lua`.
5. On the norns: **SYSTEM > MODS**, turn **E2** to `electractrl`, turn **E3** to the right to
   switch it on, then **SYSTEM > RESTART**.

A mod goes in the same place as your scripts, `dust/code`, each in its own folder:

```
dust/code/
  awake/              a script
  electratest/        the test script
  electractrl/        the mod
    lib/
      mod.lua
      seq.lua
```

A mod does not show up under SELECT: you switch it on once under SYSTEM > MODS, restart, and it
stays active behind every script.

## Setting up the Electra
1. In the Electra One app, **Import project** and pick `noodles.epr` from the zip. In its **Lua**
   tab, replace what is there with the contents of `noodles.lua`, save, and send it to the Electra.
2. Plug the Electra into the norns with USB. Or use 5-pin MIDI, **both ways** (in and out), and
   then pick the port: SYSTEM > MODS, select `electractrl`, press **K3**, and on the top line,
   "Electra on", turn **E3**. On a norns shield the DIN sockets show as **DIN (virtual)**.
   5-pin MIDI is much slower than USB, so busy grid and arc lights may lag.

**5-pin MIDI: knobs work but the Electra stays dark?** Nothing is getting back to it. Check that
the norns' MIDI out goes into the Electra's MIDI in, and that any minijack (TRS) MIDI setting or
adapter is the right type, **A or B**. Some norns shields have a switch or setting for it.

**Updating from 1.0:** replace the `electractrl` folder, restart the norns, and import the new
`noodles.epr` and `noodles.lua`. The knobs and X/Y slots you picked are kept.

## Check it
Load **electratest** and touch everything on the Electra: each line on the screen turns to OK
when it arrives. It picks its own knobs and X/Y slots. For the sequencer, open **SEQ**, press **RUN** with "to"
on **Script**, listen, and press **RUN** again to stop it.

## Using it
SYSTEM > MODS > electractrl gives the 16 knobs and the X/Y slots their parameters, kept for each
script: E2 picks a knob or slot, E3 the parameter, K2 goes back. On a norns by itself the row of
buttons at the top of the NOODLES page does nothing.

## The sequencer

The **SEQ** page has eight steps. The eight sliders are the pitches, in semitones, kept to the
scale you pick; the button under each switches the step on or off. The strip along the bottom
holds the number of steps, the range (1 to 3 octaves), the direction (forward, backward, ping
pong, random), the step length, root, scale, where the notes go, **RUN** and **RESET**. It
follows the norns' clock, and MIDI or Link start and stop. The pattern is kept over restarts.

Where the notes go:

- **Script**: the loaded script gets them as if they came from a keyboard on MIDI port 1, so it
  has to be one that plays MIDI notes.
- **MIDI 1-4**: the norns' MIDI ports, as listed under SYSTEM > DEVICES > MIDI, on channel 1.

With Noodles, the mod comes with the installer (from the version after 0.1.5), and the knobs are
picked in Noodles.

Tested on a norns shield over 5-pin MIDI, and with Noodles over USB. USB straight into a norns is
not tested yet.

GPL-3.0. Made by GnOhm-Labs together with Claude Code.
