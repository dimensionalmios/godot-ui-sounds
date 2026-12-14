# UI Sounds (free) - Godot 4

![The 13 sounds of the pack](media/sounds.png)

Interface sounds on every button of a Godot 4 game, with no code per button: one autoload
script and 13 sounds in a soft wood style (like a small marimba).
Made by Dimension Almios. The script is under the MIT licence.

- **No code per button**: every Button, CheckBox, CheckButton, OptionButton and other
  BaseButton plays a hover sound and a press sound as soon as it enters the tree. Buttons
  added later are picked up too, and so are the OK and Cancel buttons of a dialog.
- **Mouse, keyboard and gamepad**: the hover sound also plays when the focus moves with a
  key or a pad.
- **Toggles and sliders**: CheckBox, CheckButton and any button in toggle mode play
  `toggle_on` and `toggle_off`; sliders tick as they move.
- **Quiet when your code sets a value**: an options menu that loads its saved settings
  makes no sound, and neither does `grab_focus()` when a menu opens.
- **Works while the game is paused**, so a pause menu sounds like the others.

## Install
Copy the `addons/almios_ui_sounds` folder into your project, then add
`res://addons/almios_ui_sounds/ui_sounds.gd` as an autoload named `UISounds`
(Project Settings, Globals). There is no plugin to enable.

To try it first, open this folder as a Godot project and run it: `demo/menu.tscn` is a
small game menu that plays the sounds.

## Use
Nothing to call for the buttons. For the rest:
```gdscript
$BuyButton.set_meta("ui_sound", "purchase")   # this button plays another sound
$QuietButton.set_meta("ui_sound", "none")     # this one stays silent
UISounds.play("notify")                       # any sound, from your own code
UISounds.volume_db = -10.0                    # volume of every interface sound
UISounds.bus = &"UI"                          # your own audio bus (Master if it does not exist)
UISounds.enabled = false                      # everything off
```

## The sounds
`click`, `hover`, `confirm`, `cancel`, `error`, `notify`, `open`, `close`, `back`,
`purchase`, `toggle_on`, `toggle_off`, `slider`: 13 WAV files (44.1 kHz, 16 bit, mono) in
`addons/almios_ui_sounds/sounds/soft/`, 4.6 seconds in all. Every file is set to the same
loudness, measured on its loudest 50 ms; hover and slider are quieter than the others on
purpose.

To use your own sounds, put them in a folder next to `soft/` with the same file names
(`click_1.wav`, `hover_1.wav` and so on) and set `UISounds.family` to the name of that
folder.

## More styles
[UI Sound Effects](https://dimensionalmios.itch.io/almios-ui-sounds) has these 13 sounds in
6 styles (soft wood, retro 8-bit, glass, bubbles, magic, sci-fi), each in 4 variants to
rotate: 312 sounds, in WAV and Ogg, with the same script. Its page has a game menu you can
play in the browser to hear the six styles before you download anything.

## Compatibility
Godot 4.3 and newer. No dependencies.

## Licence
The script and the demo are under the MIT licence (`LICENSE.txt`). The sound files are free
to use in your own projects, personal and commercial, but not to resell or redistribute as
an asset pack: see `addons/almios_ui_sounds/sounds/LICENSE.txt`.
