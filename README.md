# UI Sounds (free) - Godot 4

![The 13 sounds of the pack](media/sounds.png)

Interface sounds on every button of a Godot 4 game, with no code per button: 13 sounds in a
soft wood style (like a small marimba), a ready Theme for Godot 4.8 and newer, and an
autoload script for Godot 4.3 and newer.
Made by Dimension Almios. The script is under the MIT licence.

- **No code per button**: every Button, CheckBox, CheckButton, OptionButton and other
  BaseButton plays a hover sound and a press sound as soon as it enters the tree. Buttons
  added later are picked up too, and so are the OK and Cancel buttons of a dialog.
- **Mouse, keyboard and gamepad**: the hover sound also plays when the focus moves with a
  key or a pad.
- **Toggles and sliders**: CheckBox, CheckButton and any button in toggle mode play
  `toggle_on` and `toggle_off`; sliders tick as they move.
- **Quiet when your code sets a value**: an options menu that loads its saved settings
  makes no sound, and neither does `grab_focus()`, except right after a key or pad press.
- **Works while the game is paused**, so a pause menu sounds like the others.

## Godot 4.8 and newer: a Theme, no script
Since Godot 4.8 a Theme can hold sounds, and the controls play them by themselves. Copy the
`addons/almios_ui_sounds` folder into your project, then choose
`addons/almios_ui_sounds/themes_godot_4_8/soft.tres` in Project Settings, GUI, Theme, Custom.
That is all: no autoload (with both, every button sounds twice).

Buttons, check boxes, menus, tabs, lists, trees, sliders, text fields and foldable containers
have their sound, for the mouse, the keyboard and the gamepad. A button that means something
else takes one of these names in the Inspector (Theme, Type Variation): `ConfirmButton`,
`CancelButton`, `BackButton`, `CloseButton`, `PurchaseButton`, `NotifyButton`, or
`SilentButton` for no sound.

```gdscript
$BuyButton.theme_type_variation = "PurchaseButton"
```

A Theme has no volume: name an audio bus in Project Settings, Audio, Buses, Gui Theme Bus,
and set the level of that bus. If your project already has a custom theme, add the sounds to
it when the game starts:

```gdscript
ThemeDB.get_project_theme().merge_with(load("res://addons/almios_ui_sounds/themes_godot_4_8/soft.tres"))
```

The autoload below still does three things a Theme cannot: a different sound for on and off,
ticks while the mouse drags a slider, and a minimum time between two hover sounds.

## Godot 4.3 and newer: the autoload
Copy the `addons/almios_ui_sounds` folder into your project, then add
`res://addons/almios_ui_sounds/ui_sounds.gd` as an autoload named `UISounds`
(Project Settings, Globals). There is no plugin to enable.

To try it first, open this folder as a Godot project and run it: `demo/menu.tscn` is a
small game menu that plays the sounds.

### Use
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
`addons/almios_ui_sounds/sounds/soft/`, 4.6 seconds in all. Levels are balanced by role:
clicks, back and toggles a little softer, hover and slider much quieter.

To use your own sounds, put them in a folder next to `soft/` with the same file names
(`click_1.wav`, `hover_1.wav` and so on) and set `UISounds.family` to the name of that
folder.

## More styles
[UI Sound Effects](https://dimensionalmios.itch.io/almios-ui-sounds) has these 13 sounds in
6 styles (soft wood, retro 8-bit, glass, bubbles, magic, sci-fi), each in 4 variants to
rotate: 312 sounds, in WAV and Ogg, with the same script. Its page has a game menu you can
play in the browser to hear the six styles before you download anything.

## Compatibility
Godot 4.3 and newer for the autoload, Godot 4.8 and newer for the theme (older versions
ignore it). No dependencies.

## Licence
The script and the demo are under the MIT licence (`LICENSE.txt`). The sound files are free
to use in your own projects, personal and commercial, but not to resell or redistribute as
an asset pack: see `addons/almios_ui_sounds/sounds/LICENSE.txt`.
