extends Control
# A small game menu that plays the pack: every button and slider gets its sound from the
# UISounds autoload, nothing is wired by hand except a few buttons that ask for a sound of
# their own (confirm, purchase, error, open, close). The family and variant can be changed live.

const FAMILIES := ["soft"]
const NAMES := ["Soft wood"]
var _main: VBoxContainer
var _options: PanelContainer
var _shop: PanelContainer
var _toast: Label

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = _make_theme()
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.08, 0.12)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var title := Label.new()
	title.text = "ALMIOS"
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color(0.95, 0.7, 0.2))
	title.position = Vector2(120, 70)
	add_child(title)
	_main = _column(Vector2(120, 190))
	_button(_main, "New game", "confirm", func(): _say("A new adventure in Almios"))
	_button(_main, "Continue", "", func(): _say("Loading your save"))
	_button(_main, "Options", "open", func(): _show(_options))
	_button(_main, "Shop", "open", func(): _show(_shop))
	_button(_main, "Quit", "error", func(): _say("Quit does nothing in this demo"))
	_options = _panel(Vector2(470, 190), "Options")
	var ov: VBoxContainer = _options.get_child(0)
	var c := CheckBox.new()
	c.text = "Fullscreen"
	ov.add_child(c)
	var c2 := CheckButton.new()
	c2.text = "Subtitles"
	ov.add_child(c2)
	var row := HBoxContainer.new()
	var vl := Label.new()
	vl.text = "Music volume"
	row.add_child(vl)
	var sl := HSlider.new()
	sl.custom_minimum_size = Vector2(200, 0)
	sl.value = 60
	row.add_child(sl)
	ov.add_child(row)
	_button(ov, "Back", "back", func(): _options.hide())
	_shop = _panel(Vector2(470, 190), "Shop")
	var sv: VBoxContainer = _shop.get_child(0)
	_button(sv, "Buy a potion (50 gold)", "purchase", func(): _say("Bought a potion"))
	_button(sv, "Buy the dragon sword (9999 gold)", "error", func(): _say("Not enough gold"))
	_button(sv, "Close", "close", func(): _shop.hide())
	# the pack itself: pick a family and a variant
	var pick := _column(Vector2(860, 190))
	var fl := Label.new()
	fl.text = "Sound family"
	pick.add_child(fl)
	var fam := OptionButton.new()
	for n in NAMES:
		fam.add_item(n)
	fam.item_selected.connect(func(i: int):
		UISounds.family = FAMILIES[i]
		UISounds.play("notify")
		_say("Family: %s" % NAMES[i]))
	pick.add_child(fam)
	var vl2 := Label.new()
	vl2.text = "Variant"
	pick.add_child(vl2)
	# one button per variant, in one group: the one that is down is the variant in use
	var var_row := HBoxContainer.new()
	var var_group := ButtonGroup.new()
	for v in range(1, 2):
		var b := Button.new()
		b.text = str(v)
		b.custom_minimum_size = Vector2(44, 40)
		b.toggle_mode = true
		b.button_group = var_group
		b.set_pressed_no_signal(v == UISounds.variant)
		# (the variant changes before the autoload plays this button's toggle sound)
		b.toggled.connect(func(on: bool):
			if on:
				UISounds.variant = v
				_say("Variant %d" % v))
		var_row.add_child(b)
	pick.add_child(var_row)
	_toast = Label.new()
	_toast.position = Vector2(120, 620)
	_toast.add_theme_font_size_override("font_size", 22)
	_toast.add_theme_color_override("font_color", Color(0.85, 0.9, 1.0))
	add_child(_toast)
	var help := Label.new()
	help.text = "Hover, click, tick, slide: every sound comes from one autoload. The full pack: 6 families x 4 variants."
	help.position = Vector2(120, 670)
	help.add_theme_color_override("font_color", Color(0.55, 0.6, 0.72))
	add_child(help)

# Buttons with a frame, in the colours of the title; the button that is down (the variant
# in use) is filled, so its state reads at a glance.
func _make_theme() -> Theme:
	var t := Theme.new()
	var gold := Color(0.95, 0.7, 0.2)
	var looks := {
		"normal": [Color(0.13, 0.15, 0.22), Color(gold, 0.35)],
		"hover": [Color(0.2, 0.22, 0.32), Color(gold, 0.9)],
		"pressed": [gold, Color(1.0, 0.86, 0.5)],
		"hover_pressed": [Color(1.0, 0.78, 0.3), Color(1.0, 0.9, 0.6)],
		"disabled": [Color(0.1, 0.11, 0.15), Color(gold, 0.12)],
		"focus": [Color(0, 0, 0, 0), Color(1.0, 0.92, 0.7)],
	}
	for state: String in looks:
		var box := StyleBoxFlat.new()
		box.bg_color = looks[state][0]
		box.border_color = looks[state][1]
		box.set_border_width_all(2)
		box.set_corner_radius_all(8)
		box.set_content_margin_all(8)
		box.draw_center = state != "focus"
		for type: String in ["Button", "OptionButton"]:
			t.set_stylebox(state, type, box)
	for type: String in ["Button", "OptionButton"]:
		t.set_color("font_pressed_color", type, Color(0.1, 0.1, 0.14))
		t.set_color("font_hover_pressed_color", type, Color(0.1, 0.1, 0.14))
		t.set_color("font_hover_color", type, Color(1.0, 0.95, 0.85))
	t.set_constant("arrow_margin", "OptionButton", 12)     # the arrow clear of the frame
	return t


func _column(at: Vector2) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.position = at
	v.add_theme_constant_override("separation", 12)
	add_child(v)
	return v

func _panel(at: Vector2, title: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.position = at
	p.custom_minimum_size = Vector2(340, 0)
	# a panel with some air around its content and a thin border
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.11, 0.12, 0.18)
	box.border_color = Color(0.95, 0.7, 0.2, 0.5)
	box.set_border_width_all(1)
	box.set_corner_radius_all(8)
	box.set_content_margin_all(18)
	p.add_theme_stylebox_override("panel", box)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	p.add_child(v)
	var t := Label.new()
	t.text = title
	t.add_theme_font_size_override("font_size", 26)
	v.add_child(t)
	p.hide()
	add_child(p)
	return p

func _button(parent: Node, text: String, sound: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(260, 44)
	if sound != "":
		b.set_meta("ui_sound", sound)
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func _show(p: PanelContainer) -> void:
	_options.hide()
	_shop.hide()
	p.show()

func _say(t: String) -> void:
	_toast.text = t
