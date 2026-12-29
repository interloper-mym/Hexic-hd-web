# Hexic HD Web

The Xbox 360 puzzle game Hexic HD, playable in your browser. Port by mym (Phaaze Games).

**[Play it here](https://interloper-mym.github.io/Hexic-hd-web/)**
or download the index.html for a singlefile!

Rotate groups of three hexagons to line up matching colours. Surround a piece with six of one colour to make a starflower, and defuse the bombs before they count down to zero.

## Features

- **Three modes:** Marathon, Timed and Survival
- **Online leaderboards** on the game's original leaderboard screen, with your rank and stats
- **Keyboard, mouse and gamepad** support, with every action remappable on keyboard and gamepad
- **Prompts that match your controller:** Xbox, PlayStation, Switch or keyboard
- **Custom piece artwork:** use your own picture for any of the seven colours, and the bombs match
- **Achievements, a music menu and screen colour options**
- **Works offline:** the whole game is one HTML file. Scores you choose to post are sent the next time you play online

## Controls

| Action | Keyboard | Mouse | Gamepad (Xbox layout) |
|---|---|---|---|
| Move | Arrow keys | Point | D-pad or left stick |
| Rotate clockwise | Space or E | Left click | A, RT or RB |
| Rotate counterclockwise | Q or X | Right click | X, LT or LB |
| Select | Enter or Space | Left click | A |
| Pause or go back | Esc | | Start or B |

To spin a starflower with the mouse, point at its middle and click. Change the keyboard and gamepad controls under **Extras > Button mapping**.

## Running it yourself

Download the HTML file and open it in an up-to-date browser. There is nothing to install.

To host it, name the file `index.html` and put it on any website, such as GitHub Pages. Replace the file at the same address when you update, so players keep their saves.

### Using your own leaderboard

1. Create a project at [Supabase](https://supabase.com).
2. Run `supabase_setup.sql` in its SQL Editor.
3. In the HTML file, change `SB` to your project's address and `SBKEY` to its **publishable** key. Never use a secret key here.

## Saves

Scores, settings and unfinished games are stored in your browser. To move them to another browser or computer, use **Extras > Save to file**. Don't share that file, because it includes your leaderboard identity.

## Credits

- Hexic HD by Carbonated Games and Microsoft Game Studios
- Web port by mym, Phaaze Games
- Runs on [Ruffle](https://ruffle.rs), the open source Flash Player emulator (MIT license)
- Built with help from Claude
