extends Node2D

# Animation VERSUS 2025 reconstruction foundation.
# Character art is kept separate from procedural combat logic. Do not label
# procedural poses or generated stages as original extracted assets.

const WORLD := Vector2(1280.0, 720.0)
const FLOOR_Y := 560.0
const GRAVITY := 1850.0
const WALK_SPEED := 390.0
const JUMP_SPEED := -760.0
const DASH_SPEED := 850.0
const ROUND_SECONDS := 99.0
const FIGHTERS := [
	{"name":"RED","file":"1206582.webp","color":Color("#f14b4b"),"style":"CLOSE-RANGE RUSH","weapon":"impact"},
	{"name":"ORANGE","file":"1206581.webp","color":Color("#ff8a3d"),"style":"ALL-ROUNDER","weapon":"pencil"},
	{"name":"YELLOW","file":"1206577.webp","color":Color("#f3d64e"),"style":"LONG-RANGE ZONER","weapon":"laptop"},
	{"name":"GREEN","file":"1206578.webp","color":Color("#65d85c"),"style":"MID-RANGE CONTROL","weapon":"fishing"},
	{"name":"BLUE","file":"1206579.webp","color":Color("#39bfff"),"style":"PORTAL TRICKSTER","weapon":"potion"},
	{"name":"PURPLE","file":"1206580.webp","color":Color("#b45de0"),"style":"AERIAL SPECIALIST","weapon":"aerial"}
]
const STAGES := [
	{"name":"RIVER / FOREST","tag":"FILE 4","kind":"forest"},
	{"name":"NIGHT CITY","tag":"FILE 2","kind":"city"},
	{"name":"WINDOW ARENA","tag":"FILE 1","kind":"digital"}
]
const NORMAL_NAMES := ["JAB","CROSS","RISING","SWEEP","AIR STRIKE","HEAVY","PUSH","LAUNCH","CHAIN","FINISHER"]
const SPECIAL_NAMES := ["SIGNATURE","POWER SHOT","BURST","NODE BREAK","OVERDRIVE"]

var textures: Array[Texture2D] = []
var fighters: Array[Dictionary] = []
var particles: Array[Dictionary] = []
var projectiles: Array[Dictionary] = []
var game_state := "menu"
var mode := "cpu"
var stage_index := 0
var selected_one := 1
var selected_two := 3
var selecting_player := 1
var elapsed := 0.0
var round_time := ROUND_SECONDS
var round_number := 1
var score_one := 0
var score_two := 0
var transition_timer := 0.0
var transition_text := ""
var match_winner := -1
var settings_open := false
var shake := 0.0
var show_controls := true
var sound_enabled := true
var menu_layer: Control
var fight_layer: Control
var settings_panel: PanelContainer
var hud_layer: Control
var pause_overlay: ColorRect
var roster_grid: GridContainer
var health_one: ProgressBar
var health_two: ProgressBar
var meter_one: ProgressBar
var meter_two: ProgressBar
var timer_label: Label
var status_label: Label
var pick_one_label: Label
var pick_two_label: Label
var stage_label: Label
var score_label: Label
var p1_name_label: Label
var p2_name_label: Label
var p1_guard_label: Label
var p2_guard_label: Label
var touch_flags := {"left":false,"right":false,"jump":false,"attack":false,"special":false,"guard":false,"dash":false}
var key_timers := {"p1_left":0.0,"p1_right":0.0,"p2_left":0.0,"p2_right":0.0}

func _ready() -> void:
	for data in FIGHTERS:
		var texture := load("res://assets/characters/" + data.file) as Texture2D
		textures.append(texture)
	_build_ui()
	_show_menu()

func _process(delta: float) -> void:
	shake = maxf(0.0, shake - delta * 24.0)
	if game_state == "transition":
		transition_timer -= delta
		if transition_timer <= 0.0:
			_finish_transition()
	if game_state == "fight":
		round_time = maxf(0.0, round_time - delta)
		timer_label.text = "%02d" % int(ceil(round_time))
		if round_time <= 0.0:
			_end_round(0 if fighters[0].hp >= fighters[1].hp else 1)
	_update_particles(delta)
	queue_redraw()

func _physics_process(delta: float) -> void:
	if game_state != "fight" or fighters.size() != 2:
		return
	elapsed += delta
	key_timers["p1_left"] = maxf(0.0, float(key_timers.p1_left) - delta)
	key_timers["p1_right"] = maxf(0.0, float(key_timers.p1_right) - delta)
	key_timers["p2_left"] = maxf(0.0, float(key_timers.p2_left) - delta)
	key_timers["p2_right"] = maxf(0.0, float(key_timers.p2_right) - delta)
	_update_fighter(fighters[0], delta)
	if mode == "local":
		_update_fighter(fighters[1], delta)
	else:
		_update_cpu(fighters[1], delta)
	_update_projectiles(delta)
	_resolve_melee(fighters[0], fighters[1])
	_resolve_melee(fighters[1], fighters[0])
	_update_fighter_visuals()
	_update_hud()
	if fighters[0].hp <= 0.0:
		_end_round(1)
	elif fighters[1].hp <= 0.0:
		_end_round(0)

func _build_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(root)

	hud_layer = Control.new()
	hud_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(hud_layer)
	var top := HBoxContainer.new()
	top.anchor_left = 0.04
	top.anchor_right = 0.96
	top.anchor_top = 0.025
	top.anchor_bottom = 0.12
	top.add_theme_constant_override("separation", 18)
	hud_layer.add_child(top)
	var left_column := VBoxContainer.new()
	left_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(left_column)
	p1_name_label = _label("PLAYER 1", 20, HORIZONTAL_ALIGNMENT_LEFT)
	left_column.add_child(p1_name_label)
	health_one = _make_bar(Color("#f0443e"))
	left_column.add_child(health_one)
	meter_one = _make_bar(Color("#55d7ff"))
	left_column.add_child(meter_one)
	var center := VBoxContainer.new()
	center.custom_minimum_size.x = 180
	top.add_child(center)
	timer_label = _label("99", 34, HORIZONTAL_ALIGNMENT_CENTER)
	center.add_child(timer_label)
	score_label = _label("0  —  0", 18, HORIZONTAL_ALIGNMENT_CENTER)
	center.add_child(score_label)
	var right_column := VBoxContainer.new()
	right_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(right_column)
	p2_name_label = _label("PLAYER 2", 20, HORIZONTAL_ALIGNMENT_RIGHT)
	right_column.add_child(p2_name_label)
	health_two = _make_bar(Color("#d64ad7"))
	right_column.add_child(health_two)
	meter_two = _make_bar(Color("#55d7ff"))
	right_column.add_child(meter_two)
	p1_guard_label = _label("", 12, HORIZONTAL_ALIGNMENT_LEFT)
	p2_guard_label = _label("", 12, HORIZONTAL_ALIGNMENT_RIGHT)
	hud_layer.add_child(p1_guard_label)
	hud_layer.add_child(p2_guard_label)
	p1_guard_label.anchor_left = 0.04
	p1_guard_label.anchor_top = 0.13
	p2_guard_label.anchor_right = 0.96
	p2_guard_label.anchor_top = 0.13
	var controls_hint := _label("P1: A/D MOVE • W JUMP • F ATTACK • G SPECIAL • S GUARD • E DASH     |     P2: ARROWS • ENTER ATTACK • SHIFT SPECIAL • DOWN GUARD • CTRL DASH", 12, HORIZONTAL_ALIGNMENT_CENTER)
	controls_hint.anchor_left = 0.04
	controls_hint.anchor_right = 0.96
	controls_hint.anchor_top = 0.91
	controls_hint.anchor_bottom = 0.98
	hud_layer.add_child(controls_hint)

	fight_layer = Control.new()
	fight_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(fight_layer)
	var touch_row := HBoxContainer.new()
	touch_row.anchor_left = 0.02
	touch_row.anchor_right = 0.98
	touch_row.anchor_top = 0.78
	touch_row.anchor_bottom = 0.98
	touch_row.alignment = BoxContainer.ALIGNMENT_CENTER
	touch_row.add_theme_constant_override("separation", 7)
	fight_layer.add_child(touch_row)
	for spec in [["◀","left"],["▶","right"],["JUMP","jump"],["HIT","attack"],["SPECIAL","special"],["GUARD","guard"],["DASH","dash"]]:
		var button := Button.new()
		button.text = spec[0]
		button.custom_minimum_size = Vector2(86, 58)
		button.button_down.connect(_touch_press.bind(spec[1]))
		button.button_up.connect(_touch_release.bind(spec[1]))
		touch_row.add_child(button)
	var back := Button.new()
	back.text = "MENU"
	back.position = Vector2(16, 92)
	back.pressed.connect(_show_menu)
	fight_layer.add_child(back)
	var pause := Button.new()
	pause.text = "Ⅱ"
	pause.position = Vector2(1210, 92)
	pause.custom_minimum_size = Vector2(48, 44)
	pause.pressed.connect(_toggle_pause)
	fight_layer.add_child(pause)

	pause_overlay = ColorRect.new()
	pause_overlay.color = Color(0.015,0.025,0.05,0.88)
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(pause_overlay)
	var pause_box := VBoxContainer.new()
	pause_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	pause_box.position = Vector2(-170,-95)
	pause_box.size = Vector2(340,190)
	pause_overlay.add_child(pause_box)
	var paused := _label("PAUSED", 42, HORIZONTAL_ALIGNMENT_CENTER)
	pause_box.add_child(paused)
	var resume := Button.new()
	resume.text = "RESUME"
	resume.pressed.connect(_toggle_pause)
	pause_box.add_child(resume)
	var quit := Button.new()
	quit.text = "RETURN TO MENU"
	quit.pressed.connect(_show_menu)
	pause_box.add_child(quit)
	pause_overlay.visible = false

	menu_layer = PanelContainer.new()
	menu_layer.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	menu_layer.position = Vector2(-520,-330)
	menu_layer.size = Vector2(1040,660)
	root.add_child(menu_layer)
	var menu := VBoxContainer.new()
	menu.add_theme_constant_override("separation", 9)
	menu_layer.add_child(menu)
	var title := _label("ANIMATION VERSUS", 48, HORIZONTAL_ALIGNMENT_CENTER)
	menu.add_child(title)
	var subtitle := _label("2025 DEMO RECONSTRUCTION • LOCAL / CPU ARENA FIGHTER", 13, HORIZONTAL_ALIGNMENT_CENTER)
	menu.add_child(subtitle)
	var mode_row := HBoxContainer.new()
	menu.add_child(mode_row)
	for spec in [["VS CPU","cpu"],["2 PLAYER","local"],["TRAINING","training"]]:
		var button := Button.new()
		button.text = spec[0]
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_set_mode.bind(spec[1]))
		mode_row.add_child(button)
	var player_row := HBoxContainer.new()
	menu.add_child(player_row)
	var p1_select := Button.new()
	p1_select.text = "EDIT PLAYER 1"
	p1_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p1_select.pressed.connect(_set_selecting_player.bind(1))
	player_row.add_child(p1_select)
	var p2_select := Button.new()
	p2_select.text = "EDIT PLAYER 2"
	p2_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p2_select.pressed.connect(_set_selecting_player.bind(2))
	player_row.add_child(p2_select)
	roster_grid = GridContainer.new()
	roster_grid.columns = 6
	menu.add_child(roster_grid)
	pick_one_label = _label("", 14, HORIZONTAL_ALIGNMENT_CENTER)
	menu.add_child(pick_one_label)
	pick_two_label = _label("", 14, HORIZONTAL_ALIGNMENT_CENTER)
	menu.add_child(pick_two_label)
	var stage_row := HBoxContainer.new()
	menu.add_child(stage_row)
	stage_label = _label("STAGE: RIVER / FOREST", 16, HORIZONTAL_ALIGNMENT_CENTER)
	stage_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_row.add_child(stage_label)
	var previous := Button.new()
	previous.text = "◀"
	previous.pressed.connect(_cycle_stage.bind(-1))
	stage_row.add_child(previous)
	var next := Button.new()
	next.text = "▶"
	next.pressed.connect(_cycle_stage.bind(1))
	stage_row.add_child(next)
	var footer := HBoxContainer.new()
	menu.add_child(footer)
	var settings := Button.new()
	settings.text = "SETTINGS"
	settings.pressed.connect(_toggle_settings)
	footer.add_child(settings)
	var start := Button.new()
	start.text = "START FIGHT"
	start.custom_minimum_size = Vector2(0,52)
	start.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start.pressed.connect(_start_fight)
	footer.add_child(start)
	status_label = _label("Select fighters and stage.", 14, HORIZONTAL_ALIGNMENT_CENTER)
	menu.add_child(status_label)
	settings_panel = PanelContainer.new()
	settings_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	settings_panel.position = Vector2(-190,-150)
	settings_panel.size = Vector2(380,300)
	root.add_child(settings_panel)
	var settings_box := VBoxContainer.new()
	settings_panel.add_child(settings_box)
	settings_box.add_child(_label("SETTINGS",28,HORIZONTAL_ALIGNMENT_CENTER))
	var controls_toggle := CheckButton.new()
	controls_toggle.text = "Show control hints"
	controls_toggle.button_pressed = show_controls
	controls_toggle.toggled.connect(_set_show_controls)
	settings_box.add_child(controls_toggle)
	var sound_toggle := CheckButton.new()
	sound_toggle.text = "Sound effects enabled"
	sound_toggle.button_pressed = sound_enabled
	sound_toggle.toggled.connect(_set_sound_enabled)
	settings_box.add_child(sound_toggle)
	settings_box.add_child(_label("Original 2025 soundtrack is not yet available in the supplied project files.",12,HORIZONTAL_ALIGNMENT_CENTER))
	var close_settings := Button.new()
	close_settings.text = "CLOSE"
	close_settings.pressed.connect(_toggle_settings)
	settings_box.add_child(close_settings)
	settings_panel.visible = false
	_refresh_roster()
	_update_controls_hint()

func _label(value: String, size: int, align: HorizontalAlignment) -> Label:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = align
	label.add_theme_font_size_override("font_size", size)
	return label

func _make_bar(tint: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(0,20)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.max_value = 100.0
	bar.value = 100.0
	bar.show_percentage = false
	bar.add_theme_stylebox_override("fill", _flat_style(tint))
	bar.add_theme_stylebox_override("background", _flat_style(Color("#171b27")))
	return bar

func _flat_style(tint: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = tint
	style.corner_radius_top_left = 3
	style.corner_radius_top_right = 3
	style.corner_radius_bottom_left = 3
	style.corner_radius_bottom_right = 3
	return style

func _refresh_roster() -> void:
	for child in roster_grid.get_children():
		child.queue_free()
	for i in FIGHTERS.size():
		var card := Button.new()
		card.custom_minimum_size = Vector2(145,104)
		card.text = FIGHTERS[i].name + "\n" + FIGHTERS[i].style
		card.icon = textures[i]
		card.expand_icon = true
		card.pressed.connect(_select_fighter.bind(i))
		roster_grid.add_child(card)
	pick_one_label.text = ("▶ " if selecting_player == 1 else "") + "P1  " + FIGHTERS[selected_one].name
	pick_two_label.text = ("▶ " if selecting_player == 2 else "") + "P2  " + FIGHTERS[selected_two].name
	stage_label.text = "STAGE: " + STAGES[stage_index].name

func _set_mode(value: String) -> void:
	mode = value
	status_label.text = "MODE: " + value.to_upper()

func _set_selecting_player(value: int) -> void:
	selecting_player = clampi(value,1,2)
	_refresh_roster()

func _select_fighter(index: int) -> void:
	if selecting_player == 1:
		selected_one = index
	else:
		selected_two = index
	_refresh_roster()

func _cycle_stage(direction: int) -> void:
	stage_index = wrapi(stage_index + direction,0,STAGES.size())
	_refresh_roster()

func _set_show_controls(value: bool) -> void:
	show_controls = value
	_update_controls_hint()

func _set_sound_enabled(value: bool) -> void:
	sound_enabled = value

func _toggle_settings() -> void:
	settings_open = not settings_open
	settings_panel.visible = settings_open
	menu_layer.visible = not settings_open

func _update_controls_hint() -> void:
	for child in fight_layer.get_children():
		if child is Label and child.text.begins_with("P1:"):
			child.visible = show_controls

func _show_menu() -> void:
	game_state = "menu"
	settings_open = false
	settings_panel.visible = false
	menu_layer.visible = true
	fight_layer.visible = false
	hud_layer.visible = false
	pause_overlay.visible = false
	for f in fighters:
		if is_instance_valid(f.sprite):
			f.sprite.queue_free()
	fighters.clear()
	projectiles.clear()
	particles.clear()
	status_label.text = "Choose a fighter, mode and stage."
	_refresh_roster()

func _start_fight() -> void:
	for f in fighters:
		if is_instance_valid(f.sprite):
			f.sprite.queue_free()
	fighters.clear()
	projectiles.clear()
	particles.clear()
	round_time = ROUND_SECONDS
	elapsed = 0.0
	round_number = 1
	fighters.append(_create_fighter(selected_one,350.0,1,1))
	fighters.append(_create_fighter(selected_two,930.0,-1,2))
	game_state = "transition"
	transition_timer = 1.4
	transition_text = STAGES[stage_index].tag + "   /   FIGHT"
	menu_layer.visible = false
	fight_layer.visible = true
	hud_layer.visible = true
	pause_overlay.visible = false
	_update_hud()

func _create_fighter(index: int, x: float, facing: int, player: int) -> Dictionary:
	var sprite := Sprite2D.new()
	sprite.texture = textures[index]
	sprite.centered = true
	var size := textures[index].get_size()
	var base := minf(128.0/maxf(size.y,1.0),104.0/maxf(size.x,1.0))
	sprite.scale = Vector2.ONE * base
	add_child(sprite)
	return {
		"index":index,"sprite":sprite,"x":x,"y":FLOOR_Y,"vx":0.0,"vy":0.0,
		"facing":facing,"hp":100.0,"meter":0.0,"player":player,"grounded":true,
		"air_jumps":1 if index == 5 else 0,"dash_left":0.0,"dash_cooldown":0.0,
		"attack_left":0.0,"attack_cooldown":0.0,"attack_id":0,"attack_special":false,"combo":0,
		"combo_timer":0.0,"stun":0.0,"flash":0.0,"guard":false,"guard_break":0.0,
		"walk_phase":0.0,"anim":"idle","anim_time":0.0,"base_scale":base,
		"last_move":0,"signature_cooldown":0.0,"node_guard":false,"air_dash_used":false
	}

func _finish_transition() -> void:
	if game_state != "transition":
		return
	transition_text = ""
	if match_winner >= 0:
		game_state = "result"
		menu_layer.visible = true
		fight_layer.visible = false
		hud_layer.visible = false
		status_label.text = FIGHTERS[fighters[match_winner].index].name + " WINS  •  SCORE " + str(score_one) + " — " + str(score_two) + "  •  PRESS START TO REMATCH"
	else:
		game_state = "fight"

func _update_fighter(f: Dictionary, delta: float) -> void:
	var p1: bool = f.player == 1
	var is_cpu: bool = f.player == 2 and mode != "local"
	var left := Input.is_key_pressed(KEY_A) if p1 else Input.is_key_pressed(KEY_LEFT)
	var right := Input.is_key_pressed(KEY_D) if p1 else Input.is_key_pressed(KEY_RIGHT)
	var jump := Input.is_key_pressed(KEY_W) if p1 else Input.is_key_pressed(KEY_UP)
	var attack := Input.is_key_pressed(KEY_F) if p1 else Input.is_key_pressed(KEY_ENTER)
	var special := Input.is_key_pressed(KEY_G) if p1 else Input.is_key_pressed(KEY_SHIFT)
	var guard := Input.is_key_pressed(KEY_S) if p1 else Input.is_key_pressed(KEY_DOWN)
	var dash := Input.is_key_pressed(KEY_E) if p1 else Input.is_key_pressed(KEY_CTRL)
	if p1:
		left = left or touch_flags.left
		right = right or touch_flags.right
		jump = jump or touch_flags.jump
		attack = attack or touch_flags.attack
		special = special or touch_flags.special
		guard = guard or touch_flags.guard
		dash = dash or touch_flags.dash
	var direction := float(int(right)-int(left))
	f.anim_time += delta
	f.attack_cooldown = maxf(0.0,float(f.attack_cooldown)-delta)
	f.signature_cooldown = maxf(0.0,float(f.signature_cooldown)-delta)
	f.dash_cooldown = maxf(0.0,float(f.dash_cooldown)-delta)
	f.dash_left = maxf(0.0,float(f.dash_left)-delta)
	f.attack_left = maxf(0.0,float(f.attack_left)-delta)
	f.stun = maxf(0.0,float(f.stun)-delta)
	f.flash = maxf(0.0,float(f.flash)-delta)
	f.guard_break = maxf(0.0,float(f.guard_break)-delta)
	f.combo_timer = maxf(0.0,float(f.combo_timer)-delta)
	if f.combo_timer <= 0.0:
		f.combo = 0
	f.guard = guard and f.stun <= 0.0 and f.guard_break <= 0.0
	f.node_guard = f.guard and f.meter >= 18.0
	if f.stun > 0.0:
		f.vx = move_toward(f.vx,0.0,1200.0*delta)
	elif f.dash_left > 0.0:
		f.vx = f.facing * DASH_SPEED
	elif is_cpu:
		pass
	else:
		f.vx = direction * WALK_SPEED * (0.48 if f.guard else 1.0)
		if direction != 0.0 and not f.guard:
			f.facing = int(signf(direction))
	if jump and f.stun <= 0.0 and not f.guard:
		if f.grounded:
			f.vy = JUMP_SPEED
			f.grounded = false
			f.anim = "jump"
		elif f.air_jumps > 0:
			f.air_jumps -= 1
			f.vy = JUMP_SPEED * 0.82
			f.anim = "jump"
	if dash and f.dash_cooldown <= 0.0 and f.stun <= 0.0 and not f.guard:
		f.dash_left = 0.16
		f.dash_cooldown = 0.72
		f.vx = f.facing * DASH_SPEED
		f.anim = "dash"
		f.air_dash_used = not f.grounded
	if attack and f.attack_cooldown <= 0.0 and f.stun <= 0.0 and not f.guard:
		_start_attack(f,false)
	if special and f.attack_cooldown <= 0.0 and f.stun <= 0.0 and not f.guard:
		_start_attack(f,true)
	var old_y: float = f.y
	f.x += f.vx * delta
	f.y += f.vy * delta
	f.vy += GRAVITY * delta
	f.grounded = false
	for platform in _platforms():
		if f.vy >= 0.0 and old_y <= platform.position.y and f.y >= platform.position.y and f.x > platform.position.x-24.0 and f.x < platform.end.x+24.0:
			f.y = platform.position.y
			f.vy = 0.0
			f.grounded = true
			f.air_jumps = 1 if f.index == 5 else 0
			f.air_dash_used = false
			break
	if f.y >= FLOOR_Y:
		f.y = FLOOR_Y
		f.vy = 0.0
		f.grounded = true
		f.air_jumps = 1 if f.index == 5 else 0
		f.air_dash_used = false
	f.x = clampf(f.x,70.0,1210.0)
	if absf(f.vx)>20.0 and f.grounded:
		f.walk_phase += delta * 12.0
		f.anim = "run"
	elif f.grounded and f.attack_left <= 0.0 and f.dash_left <= 0.0:
		f.anim = "guard" if f.guard else "idle"
	if f.attack_left > 0.0:
		f.anim = "attack"
	if f.stun > 0.0:
		f.anim = "hurt"

func _update_cpu(cpu: Dictionary, delta: float) -> void:
	var target: Dictionary = fighters[0]
	var distance: float = target.x - cpu.x
	cpu.facing = 1 if distance > 0.0 else -1
	if cpu.stun <= 0.0:
		if absf(distance)>170.0:
			cpu.vx = cpu.facing * WALK_SPEED * 0.78
		else:
			cpu.vx = 0.0
			if cpu.attack_cooldown<=0.0:
				_start_attack(cpu,randf()<0.16 and cpu.meter>=24.0)
		if target.y < cpu.y-80.0 and cpu.grounded:
			cpu.vy = JUMP_SPEED
			cpu.grounded = false
		if absf(distance)>250.0 and cpu.dash_cooldown<=0.0 and randf()<0.02:
			cpu.dash_left=0.16
			cpu.dash_cooldown=0.9
	_update_fighter(cpu,delta)

func _start_attack(f: Dictionary, is_special: bool) -> void:
	if is_special and f.meter < 24.0:
		return
	var index: int = int(f.index)
	f.attack_id = (int(f.attack_id)+1)%10
	f.attack_left = 0.24 if not is_special else 0.42
	f.attack_special = is_special
	f.attack_cooldown = 0.34 if not is_special else 0.82
	f.last_move = f.attack_id
	f.anim = "special" if is_special else "attack"
	if is_special:
		f.meter = maxf(0.0,float(f.meter)-24.0)
		f.signature_cooldown = 1.0
		_spawn_signature(f)
	else:
		f.combo = int(f.combo)+1
		f.combo_timer = 1.05
		_spawn_burst(Vector2(f.x+f.facing*55.0,f.y-110.0),FIGHTERS[index].color,5)
	if index == 2 and (is_special or f.attack_id%3==2):
		_spawn_projectile(f, "laptop", is_special)
	elif index == 4 and is_special:
		_spawn_projectile(f,"portal",true)
	elif index == 3 and is_special:
		_spawn_projectile(f,"fishing",true)

func _spawn_signature(f: Dictionary) -> void:
	var index: int = int(f.index)
	var tint: Color = FIGHTERS[index].color
	match index:
		0:
			f.vx = f.facing * 720.0
			_spawn_burst(Vector2(f.x+f.facing*75.0,f.y-115.0),tint,24)
		1:
			_spawn_burst(Vector2(f.x+f.facing*95.0,f.y-135.0),Color("#ffd36a"),30)
			_spawn_projectile(f,"pencil",true)
		2:
			_spawn_projectile(f,"laptop",true)
		3:
			_spawn_projectile(f,"fishing",true)
		4:
			_spawn_projectile(f,"portal",true)
			f.x = clampf(f.x+f.facing*110.0,80.0,1200.0)
			_spawn_burst(Vector2(f.x,f.y-100.0),tint,18)
		5:
			f.vy = minf(f.vy,-620.0)
			f.air_jumps = 1
			_spawn_burst(Vector2(f.x,f.y-120.0),tint,22)

func _spawn_projectile(f: Dictionary, kind: String, empowered: bool) -> void:
	projectiles.append({
		"x":f.x+f.facing*52.0,"y":f.y-118.0,"vx":f.facing*(590.0 if empowered else 440.0),
		"life":1.45,"owner":f.player,"kind":kind,"damage":17.0 if empowered else 8.0,
		"color":FIGHTERS[f.index].color,"radius":17.0 if empowered else 11.0
	})

func _resolve_melee(attacker: Dictionary, defender: Dictionary) -> void:
	if attacker.attack_left<=0.0:
		return
	if absf(attacker.x-defender.x)>142.0 or absf(attacker.y-defender.y)>142.0:
		return
	if defender.flash>0.0:
		return
	var is_special: bool = attacker.attack_special
	var damage := 8.0 + float(attacker.combo%3)*1.5
	if is_special:
		damage = 13.0
	_apply_hit(attacker,defender,damage,attacker.facing*(450.0 if is_special else 300.0),-360.0)

func _apply_hit(attacker: Dictionary, defender: Dictionary, damage: float, knockback: float, lift: float) -> void:
	var blocked: bool = defender.guard and signf(attacker.x-defender.x)==float(defender.facing)
	var actual := damage
	if blocked:
		actual = damage*0.22
		defender.meter = minf(100.0,float(defender.meter)+damage*0.7)
		if defender.node_guard:
			actual = 0.0
			defender.meter = maxf(0.0,float(defender.meter)-8.0)
			defender.stun = 0.0
			_spawn_burst(Vector2(defender.x,defender.y-110.0),Color("#7beaff"),14)
		else:
			defender.guard_break = maxf(float(defender.guard_break),0.08)
	else:
		defender.stun = 0.30
		defender.vy = lift
		defender.vx = knockback
		defender.meter = minf(100.0,float(defender.meter)+damage*0.55)
		attacker.meter = minf(100.0,float(attacker.meter)+damage*0.8)
		attacker.combo_timer = 1.0
		attacker.combo = int(attacker.combo)+1
	if mode != "training":
		defender.hp = maxf(0.0,float(defender.hp)-actual)
	defender.flash = 0.22
	shake = 5.0 if actual>0.0 else 1.5
	_spawn_burst(Vector2(defender.x,defender.y-120.0),Color.WHITE if not blocked else Color("#8cecff"),12 if actual>0.0 else 5)

func _update_projectiles(delta: float) -> void:
	for projectile in projectiles:
		projectile.life -= delta
		projectile.x += projectile.vx*delta
		var target: Dictionary = fighters[1] if projectile.owner==1 else fighters[0]
		if absf(projectile.x-target.x)<34.0 and absf(projectile.y-(target.y-118.0))<58.0 and target.flash<=0.0:
			var owner: Dictionary = fighters[0] if projectile.owner==1 else fighters[1]
			_apply_hit(owner,target,projectile.damage,signf(projectile.vx)*360.0,-260.0)
			projectile.life = 0.0
		if projectile.x<35.0 or projectile.x>1245.0:
			projectile.life = 0.0
	projectiles = projectiles.filter(func(p): return p.life>0.0)

func _platforms() -> Array[Rect2]:
	if stage_index==2:
		return [Rect2(270,340,740,14),Rect2(320,190,140,12),Rect2(820,190,140,12),Rect2(320,480,140,12),Rect2(820,480,140,12)]
	return [Rect2(270,380,740,14),Rect2(315,210,150,12),Rect2(815,210,150,12)]

func _end_round(winner: int) -> void:
	if game_state!="fight":
		return
	match_winner = winner
	if winner==0:
		score_one += 1
	else:
		score_two += 1
	game_state = "transition"
	transition_timer = 2.0
	transition_text = "THAT'S A KNOCKOUT!!"
	status_label.text = FIGHTERS[fighters[winner].index].name + " WINS"
	menu_layer.visible = true
	fight_layer.visible = false
	hud_layer.visible = false
	pause_overlay.visible = false

func _update_hud() -> void:
	if fighters.size()!=2:
		return
	health_one.value = fighters[0].hp
	health_two.value = fighters[1].hp
	meter_one.value = fighters[0].meter
	meter_two.value = fighters[1].meter
	p1_name_label.text = "P1  " + FIGHTERS[fighters[0].index].name
	p2_name_label.text = "P2  " + FIGHTERS[fighters[1].index].name
	score_label.text = str(score_one)+"  —  "+str(score_two)
	p1_guard_label.text = "NODE GUARD" if fighters[0].node_guard else ("GUARD" if fighters[0].guard else "")
	p2_guard_label.text = "NODE GUARD" if fighters[1].node_guard else ("GUARD" if fighters[1].guard else "")

func _update_fighter_visuals() -> void:
	for f in fighters:
		var sprite: Sprite2D = f.sprite
		var bob := sin(float(f.walk_phase))*2.2 if f.grounded and f.anim=="run" else 0.0
		var squash := Vector2(1.0,1.0)
		if f.anim=="attack":
			squash = Vector2(1.16,0.88)
		elif f.anim=="hurt":
			squash = Vector2(0.88,1.12)
		elif f.anim=="dash":
			squash = Vector2(1.25,0.78)
		sprite.position = Vector2(f.x,f.y-68.0+bob)
		sprite.scale = Vector2(float(f.base_scale)*squash.x*float(f.facing),float(f.base_scale)*squash.y)
		sprite.modulate = Color(1.0,0.55,0.55) if f.flash>0.0 else Color.WHITE
		sprite.rotation = -0.12*float(f.facing) if f.anim=="attack" else 0.0

func _spawn_burst(origin: Vector2, tint: Color, count: int) -> void:
	if not sound_enabled and count<=0:
		return
	for i in count:
		var angle := randf()*TAU
		var speed := randf_range(90.0,430.0)
		particles.append({"position":origin,"velocity":Vector2.RIGHT.rotated(angle)*speed,"life":randf_range(0.12,0.42),"color":tint,"size":randf_range(2.0,7.0)})

func _update_particles(delta: float) -> void:
	for p in particles:
		p.life -= delta
		p.position += p.velocity*delta
		p.velocity.y += 440.0*delta
	particles = particles.filter(func(p): return p.life>0.0)

func _touch_press(control: String) -> void:
	touch_flags[control] = true

func _touch_release(control: String) -> void:
	touch_flags[control] = false

func _toggle_pause() -> void:
	if game_state=="fight":
		game_state = "paused"
		pause_overlay.visible = true
	elif game_state=="paused":
		game_state = "fight"
		pause_overlay.visible = false

func _draw() -> void:
	var viewport := get_viewport_rect().size
	var scale_factor := minf(viewport.x/WORLD.x,viewport.y/WORLD.y)
	var offset := (viewport-WORLD*scale_factor)*0.5
	draw_set_transform(offset+Vector2(randf_range(-shake,shake),randf_range(-shake,shake)),0.0,Vector2.ONE*scale_factor)
	_draw_stage()
	for projectile in projectiles:
		var point := Vector2(projectile.x,projectile.y)
		draw_circle(point,float(projectile.radius)+8.0,Color(projectile.color,0.22))
		draw_circle(point,float(projectile.radius),projectile.color)
		if projectile.kind=="portal":
			draw_arc(point,26.0,0.0,TAU,24,Color("#a9f7ff"),4.0)
	for p in particles:
		draw_circle(p.position,float(p.size),p.color)
	if game_state=="transition":
		draw_rect(Rect2(0,0,1280,720),Color(0.02,0.015,0.06,0.72))
		draw_string(ThemeDB.fallback_font,Vector2(0,370),transition_text,HORIZONTAL_ALIGNMENT_CENTER,1280,54,Color.WHITE)
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)

func _draw_stage() -> void:
	var kind: String = STAGES[stage_index].kind
	if kind=="forest":
		draw_rect(Rect2(0,0,1280,720),Color("#102e48"))
		draw_rect(Rect2(0,0,1280,380),Color("#1e5570"))
		draw_circle(Vector2(1040,105),58,Color("#d6e8c0"))
		for i in 18:
			var x := float(i)*78.0-20.0
			draw_rect(Rect2(x,260,38,300),Color("#183b32"))
			draw_colored_polygon(PackedVector2Array([Vector2(x-68,340),Vector2(x+18,115),Vector2(x+98,340)]),Color("#245b42"))
			draw_colored_polygon(PackedVector2Array([Vector2(x-60,410),Vector2(x+18,220),Vector2(x+95,410)]),Color("#32734d"))
		draw_rect(Rect2(0,490,1280,230),Color("#174c63"))
		for i in 16:
			draw_line(Vector2(i*90,530+sin(float(i))*18),Vector2(i*90+120,535+sin(float(i))*18),Color("#4f9fb0"),3.0)
	elif kind=="city":
		draw_rect(Rect2(0,0,1280,720),Color("#10152e"))
		draw_circle(Vector2(1030,100),46,Color("#e6d8b2"))
		for i in 12:
			var x := float(i)*112.0
			var h := 180.0+float((i*37)%170)
			draw_rect(Rect2(x,440.0-h,92.0,h),Color("#252d4b"))
			for row in int(h/32.0):
				for col in 3:
					draw_rect(Rect2(x+12+col*24,455.0-h+row*32,10,13),Color("#f1cb72") if (i+row+col)%3==0 else Color("#53617d"))
		draw_rect(Rect2(0,535,1280,185),Color("#171923"))
		draw_line(Vector2(0,625),Vector2(1280,625),Color("#f0c95a"),4.0)
		for i in 18:
			draw_rect(Rect2(i*82.0,660,40,5),Color("#c6a85c"))
	else:
		draw_rect(Rect2(0,0,1280,720),Color("#07518c"))
		for i in 18:
			var x := -360.0+float(i)*112.0
			draw_colored_polygon(PackedVector2Array([Vector2(x,0),Vector2(x+42,0),Vector2(x+570,720),Vector2(x+490,720)]),Color(0.10,0.55,0.91,0.18 if i%2==0 else 0.09))
		draw_rect(Rect2(248,104,784,482),Color("#101923"))
		draw_rect(Rect2(258,114,764,462),Color("#555a61"))
		draw_rect(Rect2(270,126,740,438),Color("#777b80"))
		for platform in _platforms():
			draw_rect(platform,Color("#d8dadd"))
	draw_rect(Rect2(0,FLOOR_Y+8,1280,160),Color("#090d16"))
	draw_rect(Rect2(0,FLOOR_Y,1280,10),Color("#e4e5e7"))
	for platform in _platforms():
		draw_rect(platform,Color("#c4c6ca"))
		draw_line(platform.position,Vector2(platform.end.x,platform.position.y),Color("#f0f1f2"),2.0)
