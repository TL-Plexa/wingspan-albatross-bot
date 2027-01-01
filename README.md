# Wingspan Albatross Bot

Play 2-player Wingspan against a trained neural network, in your browser, on your own computer.

This repository has three parts:

- **A game engine** with the rules and bird powers of the base game and the European, Oceania and Asia expansions.
- **A trained network.** It reads each card, bonus card and goal as a separate item and learns how they work together (a card-attention transformer). It picks its move directly, without looking ahead.
- **A browser page** to play against it, review your games and set up positions.

## Tier list

**[See the tier list](https://tl-plexa.github.io/wingspan-albatross-bot/)**: how far ahead the bot finishes when it plays each bird in round 1, 2, 3 or 4, and overall. It comes from 112,000 games of the network included here (`attn_crB_r7`).

## Play a game

You need a computer with [Julia](https://julialang.org/downloads/) 1.12. A graphics card is not required: an NVIDIA card is used if you have one, otherwise the network runs on the processor.

1. Install Julia.
2. On this page, click the green **Code** button, then **Download ZIP**, and unpack it.
3. On Windows, double-click `play.bat`. The first start downloads packages and compiles code, so give it several minutes.
4. When the window shows `READY http://localhost:9390`, open that address in your browser.
5. Keep the window open while you play. Close it to stop.

<details>
<summary>Mac and Linux</summary>

`play.bat` is for Windows. The network was trained with a set of rule options switched on, so set those first. In a terminal, in the unpacked folder:

```
export WZ_PB_FOOD_CHOICE=1 WZ_PB_ON_TOP=1 WZ_EXTRA_CARD_CHOICE=1 WZ_RESET_FOOD_CHOICE=1 WZ_RESET_CHOICE=1 WZ_GALAH_CHOICE=1
export WZ_OPTIONAL_GAINS=1 WZ_TEMP_CARDS=1 WZ_OPTIONAL_START=1 WZ_OPTIONAL_OTHER=1 WZ_SPLIT_KEYS=1 WZ_RAVEN_R1=1
julia --project=web/cpu -e "using Pkg; Pkg.instantiate()"
julia --project=web/cpu web/cpu/web_play_cpu.jl
```

This has only been run on Windows so far.

</details>

## On the page

- **New game:** choose who goes first. Enter a seed to replay the same deal.
- **Same deal, other seat:** play the same cards from the other side.
- **Hint:** see how the network scores your options.
- **Go back:** undo your last choice, as long as no hidden information (a card draw, a dice roll) has come out since.
- **Card details:** point at a card or bonus card to see it in full.
- **Review:** go through your saved games.
- **House rule:** nobody may play a Common Raven or Chihuahuan Raven in round 1, as in tournament play. The network was trained with this rule.
- **Load a position:** set up a board by hand and continue from there.

Games are saved on your computer in the `play_games` folder. The server runs one game at a time.

## Where development is going

1. **Now: finding the network's blind spots.** These are the cards and situations it misjudges.
2. **Next: the fan packs.** The engine already has code for their birds, but the network included here was trained on the standard cards only.

Found a blind spot, or a rule that works wrongly? Please open an issue with the birds involved, what the bot did and what you expected. The seed of the game helps too.

## Known issue

In the position editor, a position with only your own side filled in is sometimes refused with a "deck count" message, although it is valid. Filling in both sides avoids it. Normal games are not affected. The self-test reports this as one failed check (`web_position.jl`).

## For developers

| Folder | Contents |
|---|---|
| `src` | The engine (`state.jl`, `rules.jl`, `powers*.jl`) and the network (`attn_*.jl` and its input files) |
| `net` | The trained weights (`attn_crB_r7`) and the settings of a simple fallback policy, used for the few decisions the network cannot take as input |
| `web` | The game server and its pages. `web/cpu` runs it without an NVIDIA card |
| `data` | Card, bonus card and goal tables |

The training code is not included.

To check that the engine works, this plays games with random moves and tests the rules, records and undo:

```
julia --project=web/cpu web/cpu/web_play_cpu.jl --selftest 2 --net none
```

## Credits

The card data comes from [Wingsearch](https://github.com/navarog/wingsearch) by navarog (GPL-3.0), which credits the [bird card spreadsheet](https://boardgamegeek.com/filepage/193164/wingspan-bird-card-spreadsheet) by TawnyFrogmouth. It was changed for this project: only the fields the bot needs are kept.

## License

[GPL-3.0](LICENSE). You may use, change and share this. If you distribute your own version, share its source under the same license.

## Disclaimer

An unofficial fan project, not affiliated with or endorsed by Stonemaier Games. Wingspan, its artwork and its card texts belong to their owners.
