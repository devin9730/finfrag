# Finfrag

A fast first-person arena shooter with fish, made in Godot. Eight kinds of fish, eight weapons, eleven arenas and four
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
| F | Flashlight, while something hunts in The Mall |
| F11 | Full screen on and off |

## The Mall

After a minute and a half the lights fail for two minutes. Nobody can shoot, everybody gets a flashlight, and something
comes looking for you. Then it is quiet again for a minute and a half. The lights flash during a hunt. How long it lasts
and how fast it is: `scripts/hunter.gd`.

## The Aquarium

A game inside the game, from the button in the main menu. Hatch eggs, feed your fish with a shaker, keep the tank clean
and buy decorations with the doubloons they earn. There are ten species, three of them ultra rare and one mythic, and
ghost, reverse and holographic looks. Fish make friends and enemies, pair up, have children and mourn. Every match you
win earns another egg. Time in the tank goes on while the game is closed. The Guide button in the tank explains it all.

Fish are grown after about an hour. A happy fish earns doubloons every ten minutes, more if it is big or rare, also
while the game is closed.

All odds, prices and times are in `aquarium/aqua_data.gd`.

## The Fish Exchange

The button Stocks in the aquarium opens a stock market for doubloons with eight made-up companies. Prices move every half
minute, also while the game is closed, and headlines push them about. The state of the dice is saved with the prices, so
loading the game again does not bring other luck. Everything is in `aquarium/market.gd`, its screen in `exchange.gd`.

## Hats, glasses and trails

Doubloons also buy ten hats, five pairs of glasses and six trails. Each is bought once and then fits every fish: in the
tank (click a fish, then Dress up) and in the arena (Your fish > Dress up), where each kind of fish has an outfit of its
own. Other players see what you wear. Prices, models and where each fish has its head and eyes: `content/wardrobe.gd`.

## The menu

Every arena can be the background of the menu: Setup > Screen > Menu background. The Fishrooms are the default.

Setup > Outlines puts a coloured line round the other fish, with a colour, opacity and width of your choice. In team
matches the line has the colour of the team.

## Playing together

Everyone needs this version. It cannot play with the browser version of Finfrag.

- **Network and Hamachi:** the host clicks "Host on this network" and sends the others the address it shows (Copy IP).
- **Online:** the host needs a free room service at Cloudflare, once (menu: Multiplayer > Online room service). Then "Host online"
  gives a code and an invite.

## Where things are

| File | What is in it |
| --- | --- |
| `scripts/match.gd` | The rules, abilities, pickups, krills and votes |
| `scripts/weapons.gd` | Damage, speed and ammo of the eight weapons, one row each |
| `scripts/bots.gd` | How the bots think |
| `scripts/view.gd` | Drawing, lights, bubbles and the creatures of The Bottom |
| `scripts/hud.gd` | Score display and crosshairs |
| `scripts/end_screen.gd` | The scores after a match and the vote for the next one |
| `scripts/menu.gd` | Main menu and pause menu |
| `scripts/audio.gd` | Sound names, loudness and music |
| `scripts/net_play.gd` | Playing together |
| `scripts/links.gd` | Network, Hamachi and online connections |
| `content/` | The fish, weapons and arenas |
| `aquarium/` | The Aquarium: its numbers, its simulation, the drawing and the screen |
| `tests/` | Test scenes for the rules, the network, the drawing and the sound mix |

## Your own sounds

Put a file named after the sound into `sounds`, for example `bubbler.wav`, `torpedo-tube.ogg` or `kill.mp3`. It
replaces `bubbler-1.wav`, `bubbler-2.wav` and so on. Cut the silence off the start first.
