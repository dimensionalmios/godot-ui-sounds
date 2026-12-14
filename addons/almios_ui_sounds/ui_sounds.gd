extends Node
## UISounds: plays interface sounds on every button of the game, with no code per button.
## Add this script as an autoload named UISounds. Every BaseButton that enters the tree gets
## a hover sound (the mouse, or the focus moved by a key or a gamepad) and a press sound;
## toggle buttons (CheckBox, CheckButton) play toggle_on / toggle_off, and sliders tick as
## they move. Toggles and sliders sound for what the player does, not for a value set by
## code (an options menu that loads its saved settings stays quiet). Set a family once
## (UISounds.family = "glass") or one sound per button with metadata:
## button.set_meta("ui_sound", "confirm"), or "none" to stay silent.
## Godot 4.3 and newer.

## Folder that holds one sub folder per family, each with click_1.wav, hover_1.wav ...
@export_dir var sounds_dir := "res://addons/almios_ui_sounds/sounds":
	set(v):
		sounds_dir = v
		_cache.clear()
## The family used by every button: soft, retro, glass, bubble, magic or scifi (the name of
## a folder of sounds_dir).
@export var family := "soft":
	set(v):
		family = v
		_cache.clear()
## Which of the variants (1 to 4) each sound uses.
@export var variant := 1:
	set(v):
		variant = clampi(v, 1, 4)
		_cache.clear()
## Volume of every interface sound, in dB.
@export var volume_db := -6.0
## Audio bus the sounds play on (it must exist, else Master). May be set at any time.
@export var bus := &"Master":
	set(v):
		bus = v
		for p in _players:
			p.bus = _bus_or_master()
## Hover sounds closer than this, in seconds, are skipped (a mouse sweeping a menu).
@export var hover_gap := 0.05
## Every press or toggle varies its pitch by up to this ratio, so repeats do not sound robotic.
@export var pitch_spread := 0.03
## Turns every interface sound off.
@export var enabled := true
## Slider ticks closer than this, in seconds, are skipped (a fast drag).
@export var tick_gap := 0.045

const VOICES := 6
# a toggle or a slider sounds when the player pressed something this many frames ago at most
const INPUT_FRAMES := 2
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _cache := {}
var _last_hover := -1.0
var _last_tick := -1.0
var _input_frame := -100    # the last frame with a press (key, button, pad, touch, drag)
var _key_frame := -100      # the last frame with a key or a gamepad press


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS     # menus work while the game is paused
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		p.bus = _bus_or_master()
		add_child(p)
		_players.append(p)
	get_tree().node_added.connect(_on_node_added)
	_hook_tree(get_tree().root)


func _bus_or_master() -> StringName:
	return bus if AudioServer.get_bus_index(bus) >= 0 else &"Master"


# When did the player last press something? Read in two ways: the events of the main window
# (a mouse wheel notch is pressed and released within one frame), and the state of the keys
# and buttons each frame (a press inside a dialog window does not come through _input here).
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask == 0:
		return
	_input_frame = Engine.get_process_frames()
	if event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion:
		_key_frame = _input_frame


func _process(_delta: float) -> void:
	if Input.is_anything_pressed():
		_input_frame = Engine.get_process_frames()
		if Input.get_mouse_button_mask() == 0:
			_key_frame = _input_frame


# true when `c` just changed because the player acted on it: something was pressed in the
# last frames and the control has the focus or the pointer over it. A value set by code
# (settings loaded into a menu, a slider moved by a Tween, the other buttons of a
# ButtonGroup turning off) is not the player's doing and stays silent.
func _by_player(c: Control) -> bool:
	if Engine.get_process_frames() - _input_frame > INPUT_FRAMES:
		return false
	return c.has_focus() or Rect2(Vector2.ZERO, c.size).has_point(c.get_local_mouse_position())


## Plays one sound by name: click, hover, confirm, cancel, error, notify, open, purchase,
## back, close, toggle_on, toggle_off, slider.
func play(sound: String, pitch := 1.0) -> void:
	if not enabled or sound == "none":
		return
	var s := _stream(sound)
	if s == null:
		return
	# a voice that is free first, so a long sound (a purchase) is not cut by the next hovers
	var p := _players[_next]
	for i in VOICES:
		var q := _players[(_next + i) % VOICES]
		if not q.playing:
			p = q
			_next = (_next + i) % VOICES
			break
	_next = (_next + 1) % VOICES
	_played(sound, p)
	p.stream = s
	p.volume_db = volume_db
	p.pitch_scale = maxf(pitch, 0.05)
	p.play()


# (a hook for tests and tools: called with the name of each sound that really plays)
func _played(_sound: String, _player: AudioStreamPlayer) -> void:
	pass


func _stream(sound: String) -> AudioStream:
	var key := "%s/%s_%d" % [family, sound, variant]
	if _cache.has(key):
		return _cache[key]
	var path := "%s/%s.wav" % [sounds_dir, key]
	var s: AudioStream = load(path) if ResourceLoader.exists(path) else null
	if s == null:
		push_warning("UISounds: no sound at %s" % path)
	_cache[key] = s
	return s


func _hook_tree(n: Node) -> void:
	_on_node_added(n)
	# internal children too: the OK and Cancel buttons of a dialog are internal
	for c in n.get_children(true):
		_hook_tree(c)


func _on_node_added(n: Node) -> void:
	if not (n is Slider or n is BaseButton):
		return
	# the mark holds the node's own id: duplicate() copies the mark but not the connections,
	# and a copy with the mark of its model would never be connected
	if n.get_meta("_ui_sounds_hooked", 0) == n.get_instance_id():
		return
	n.set_meta("_ui_sounds_hooked", n.get_instance_id())
	if n is Slider:
		(n as Slider).value_changed.connect(_on_slid.bind(n))
		return
	var b := n as BaseButton
	b.mouse_entered.connect(_on_hover.bind(b))
	b.focus_entered.connect(_on_focus.bind(b))
	# both are connected and sorted out when they fire: toggle_mode may change later
	b.pressed.connect(_on_pressed.bind(b))
	b.toggled.connect(_on_toggled.bind(b))


# OptionButton and MenuButton are toggle buttons for the engine (pressed while their list
# is open): for the player they are plain buttons that open a list
func _is_toggle(b: BaseButton) -> bool:
	return b.toggle_mode and not (b is OptionButton or b is MenuButton)


func _on_hover(b: BaseButton) -> void:
	if b.disabled or b.get_meta("ui_sound", "") == "none":
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last_hover < hover_gap:
		return
	_last_hover = now
	play("hover")


# the focus is the hover of a keyboard or gamepad player. A mouse click also gives the
# focus (the click sound follows), and so does grab_focus() when a menu opens: no sound
func _on_focus(b: BaseButton) -> void:
	if Engine.get_process_frames() - _key_frame <= INPUT_FRAMES:
		_on_hover(b)


func _on_pressed(b: BaseButton) -> void:
	if _is_toggle(b):
		return
	play(b.get_meta("ui_sound", "click"), 1.0 + randf_range(-pitch_spread, pitch_spread))


func _on_slid(_v: float, s: Slider) -> void:
	if not s.editable or s.get_meta("ui_sound", "") == "none" or not _by_player(s):
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last_tick < tick_gap:
		return
	_last_tick = now
	play(s.get_meta("ui_sound", "slider"))


func _on_toggled(on: bool, b: BaseButton) -> void:
	if not _is_toggle(b) or not _by_player(b):
		return
	var s: String = b.get_meta("ui_sound", "")
	if s == "":
		s = "toggle_on" if on else "toggle_off"
	play(s, 1.0 + randf_range(-pitch_spread, pitch_spread))
