# Finfrag

A fast first-person arena shooter with fish, made in Godot. Eight kinds of fish, eight weapons, six arenas and four
modes, against bots or with friends over a network, Hamachi or the internet.

## Play it

1. Download this repository (Code > Download ZIP, or clone it).
2. Open Godot 4.8, choose Import and pick `project.godot`. F5 plays the game.

To make a Windows program with all sounds and music inside it, use Project > Export > Windows. The program is not
signed, so Windows warns the first time: choose More info, then Run anyway.

## Controls

| Key | What it does |
| --- | --- |
| W A S D | Swim |
| Mouse | Aim. Left button fires, right button zooms |
| Space | Jump. Hold it to keep hopping |
| E or Shift | Your fish's ability |
| 1 to 8, wheel, Q | Pick a weapon. Q goes back to the last one |
| Tab | Scores |
| Esc | Pause |
| F11 | Full screen on and off |

## Playing together

Everyone needs this version. It cannot play with the browser version of Finfrag.

- **Network and Hamachi:** the host clicks "Host on this network" and tells the others the address it shows.
- **Online:** the host needs a free room service at Cloudflare, once (menu: Online room service). Then "Host online"
  gives a code and an invite.

## Where things are

| File | What is in it |
| --- | --- |
| `scripts/match.gd` | The rules, abilities, pickups, krills and votes |
| `scripts/weapons.gd` | Damage, speed and ammo of the eight weapons, one row each |
| `scripts/bots.gd` | How the bots think |
| `scripts/view.gd` | Drawing, lights, bubbles and the creatures of The Bottom |
| `scripts/hud.gd` | Score display, crosshairs and the vote |
| `scripts/menu.gd` | Main menu and pause menu |
| `scripts/audio.gd` | Sound names, loudness and music |
| `scripts/net_play.gd` | Playing together |
| `scripts/links.gd` | Network, Hamachi and online connections |
| `content/` | The fish, weapons and arenas |
| `tests/` | Test scenes for the rules, the network, the drawing and the sound mix |

## Your own sounds

Put a file named after the sound into `sounds`, for example `bubbler.wav`, `torpedo-tube.ogg` or `kill.mp3`. It
replaces `bubbler-1.wav`, `bubbler-2.wav` and so on. Cut the silence off the start first.
