extends Node2D

const FLOOR_Y := 590.0
const PLATFORMS := [
	Rect2(270.0, 338.0, 740.0, 14.0),
	Rect2(316.0, 166.0, 112.0, 12.0),
	Rect2(964.0, 166.0, 112.0, 12.0),
	Rect2(316.0, 488.0, 112.0, 12.0),
	Rect2(964.0, 488.0, 112.0, 12.0)
]
const GRAVITY := 1900.0
const MOVE_SPEED := 430.0
const JUMP_SPEED := -790.0
const FIGHTERS := [
	{"name":"RED","file":"1206582.webp","color":"#f14b4b"},
	{"name":"YELLOW","file":"1206577.webp","color":"#f3d64e"},
	{"name":"GREEN","file":"1206578.webp","color":"#65d85c"},
	{"name":"BLUE","file":"1206579.webp","color":"#39bfff"},
	{"name":"PURPLE","file":"1206580.webp","color":"#b45de0"},
	{"name":"EMBER","file":"1206581.webp","color":"#ff8a3d"},
	{"name":"CRIMSON","file":"1206575.webp","color":"#ef4545"},
	{"name":"OUTLINE","file":"1206583.webp","color":"#d4d8df"},
	{"name":"KING","file":"1206584.webp","color":"#e59b36"},
	{"name":"MAGENTA","file":"1206585.webp","color":"#e84abf"},
	{"name":"WHITE","file":"1206586.webp","color":"#ddd8c8"}
]
var textures: Array[Texture2D] = []
var fighters: Array[Dictionary] = []
var selected_one := 0
var selected_two := 2
var selecting_player := 1
var mode := "cpu"
var game_state := "menu"
var elapsed := 0.0
var particles: Array[Dictionary] = []
var menu_layer: Control
var fight_layer: Control
var hud_layer: Control
var pause_overlay: Label
var back_button: Button
var pause_button: Button
var roster_grid: GridContainer
var health_one: ProgressBar
var health_two: ProgressBar
var timer_label: Label
var status_label: Label
var pick_one_label: Label
var pick_two_label: Label
var touch_left := false
var touch_right := false
var touch_jump := false
var touch_attack := false

func _ready() -> void:
	for data in FIGHTERS:
		textures.append(load("res://assets/characters/" + data.file))
	_build_ui()
	_show_menu()

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)
	var hud := HBoxContainer.new()
	hud_layer = hud
	hud.anchor_left = 0.02
	hud.anchor_right = 0.98
	hud.anchor_top = 0.02
	hud.anchor_bottom = 0.12
	root.add_child(hud)
	health_one = _make_health_bar()
	hud.add_child(health_one)
	timer_label = Label.new()
	timer_label.text = "ROUND 01   00:00"
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_label.custom_minimum_size.x = 220
	timer_label.add_theme_font_size_override("font_size", 22)
	hud.add_child(timer_label)
	health_two = _make_health_bar()
	hud.add_child(health_two)
	fight_layer = Control.new()
	fight_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(fight_layer)
	pause_overlay = Label.new()
	pause_overlay.text = "PAUSED"
	pause_overlay.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_overlay.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	pause_overlay.position = Vector2(-180, -44)
	pause_overlay.size = Vector2(360, 88)
	pause_overlay.add_theme_font_size_override("font_size", 52)
	pause_overlay.visible = false
	root.add_child(pause_overlay)
	var touch_row := HBoxContainer.new()
	touch_row.anchor_left = 0.02
	touch_row.anchor_right = 0.98
	touch_row.anchor_top = 0.84
	touch_row.anchor_bottom = 0.98
	touch_row.alignment = BoxContainer.ALIGNMENT_CENTER
	fight_layer.add_child(touch_row)
	for spec in [["◀", "left"], ["▶", "right"], ["JUMP", "jump"], ["ATTACK", "attack"]]:
		var button := Button.new()
		button.text = spec[0]
		button.custom_minimum_size = Vector2(115, 62)
		button.button_down.connect(_touch_press.bind(spec[1]))
		button.button_up.connect(_touch_release.bind(spec[1]))
		touch_row.add_child(button)
	menu_layer = PanelContainer.new()
	menu_layer.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	menu_layer.position = Vector2(-420, -300)
	menu_layer.size = Vector2(840, 600)
	root.add_child(menu_layer)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	menu_layer.add_child(box)
	var title := Label.new()
	title.text = "ANIMATION VERSUS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	box.add_child(title)
	var modes := HBoxContainer.new()
	box.add_child(modes)
	for spec in [["VS CPU", "cpu"], ["2 PLAYER", "local"], ["TRAINING", "training"]]:
		var button := Button.new()
		button.text = spec[0]
		button.pressed.connect(_set_mode.bind(spec[1]))
		modes.add_child(button)
	var selection_row := HBoxContainer.new()
	box.add_child(selection_row)
	var select_p1 := Button.new()
	select_p1.text = "EDIT PLAYER 1"
	select_p1.pressed.connect(_set_selecting_player.bind(1))
	selection_row.add_child(select_p1)
	var select_p2 := Button.new()
	select_p2.text = "EDIT PLAYER 2"
	select_p2.pressed.connect(_set_selecting_player.bind(2))
	selection_row.add_child(select_p2)
	roster_grid = GridContainer.new()
	roster_grid.columns = 6
	box.add_child(roster_grid)
	pick_one_label = Label.new()
	box.add_child(pick_one_label)
	pick_two_label = Label.new()
	box.add_child(pick_two_label)
	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(status_label)
	var start := Button.new()
	start.text = "START BATTLE"
	start.custom_minimum_size.y = 52
	start.pressed.connect(_start_fight)
	box.add_child(start)
	back_button = Button.new()
	back_button.text = "FIGHTER SELECT"
	back_button.anchor_left = 0.02
	back_button.anchor_top = 0.14
	back_button.offset_right = 200
	back_button.offset_bottom = 46
	back_button.pressed.connect(_show_menu)
	root.add_child(back_button)
	var pause := Button.new()
	pause_button = pause
	pause.text = "PAUSE / RESUME"
	pause.anchor_left = 0.82
	pause.anchor_top = 0.14
	pause.offset_right = 230
	pause.offset_bottom = 46
	pause.pressed.connect(_toggle_pause)
	root.add_child(pause)
	_refresh_roster()

func _make_health_bar() -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, 26)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.max_value = 100
	bar.value = 100
	bar.show_percentage = false
	return bar

func _set_mode(value: String) -> void:
	mode = value

func _refresh_roster() -> void:
	for child in roster_grid.get_children():
		child.queue_free()
	for i in FIGHTERS.size():
		var button := Button.new()
		button.custom_minimum_size = Vector2(108, 96)
		button.text = FIGHTERS[i].name
		button.icon = textures[i]
		button.expand_icon = true
		button.pressed.connect(_select_fighter.bind(i))
		roster_grid.add_child(button)
	pick_one_label.text = ("▶ " if selecting_player == 1 else "") + "PLAYER 1: " + FIGHTERS[selected_one].name
	pick_two_label.text = ("▶ " if selecting_player == 2 else "") + "PLAYER 2: " + FIGHTERS[selected_two].name

func _set_selecting_player(player: int) -> void:
	selecting_player = clampi(player, 1, 2)
	_refresh_roster()

func _select_fighter(index: int) -> void:
	if selecting_player == 1:
		selected_one = index
	else:
		selected_two = index
	_refresh_roster()

func _show_menu() -> void:
	game_state = "menu"
	for fighter in fighters:
		if is_instance_valid(fighter.sprite):
			fighter.sprite.queue_free()
	fighters.clear()
	touch_left = false
	touch_right = false
	touch_jump = false
	touch_attack = false
	menu_layer.visible = true
	fight_layer.visible = false
	status_label.text = ""
	hud_layer.visible = false
	back_button.visible = false
	pause_button.visible = false
	pause_overlay.visible = false
	_refresh_roster()

func _start_fight() -> void:
	for f in fighters:
		f.sprite.queue_free()
	fighters.clear()
	fighters.append(_create_fighter(selected_one, 360.0, 1, 1))
	fighters.append(_create_fighter(selected_two, 920.0, -1, 2))
	elapsed = 0.0
	particles.clear()
	game_state = "fight"
	menu_layer.visible = false
	fight_layer.visible = true
	hud_layer.visible = true
	back_button.visible = true
	pause_button.visible = true
	pause_overlay.visible = false
	status_label.text = ""

func _create_fighter(index: int, x: float, facing: int, player: int) -> Dictionary:
	var sprite := Sprite2D.new()
	sprite.texture = textures[index]
	var tex_size := textures[index].get_size()
	var factor := minf(112.0 / maxf(tex_size.y, 1.0), 92.0 / maxf(tex_size.x, 1.0))
	sprite.scale = Vector2.ONE * factor
	add_child(sprite)
	return {"index":index,"sprite":sprite,"x":x,"y":FLOOR_Y,"vx":0.0,"vy":0.0,
		"facing":facing,"hp":100.0,"player":player,"grounded":true,
		"attack":0.0,"cooldown":0.0,"stun":0.0,"hit_flash":0.0,"walk":0.0,"base_scale":factor}

func _physics_process(delta: float) -> void:
	if game_state != "fight":
		return
	elapsed += delta
	_update_fighter(fighters[0], delta)
	if mode == "local":
		_update_fighter(fighters[1], delta)
	else:
		_update_cpu(fighters[1], delta)
	_resolve_hit(fighters[0], fighters[1])
	_resolve_hit(fighters[1], fighters[0])
	_update_particles(delta)
	health_one.value = fighters[0].hp
	health_two.value = fighters[1].hp
	timer_label.text = "ROUND 01   %02d:%02d" % [int(elapsed) / 60, int(elapsed) % 60]
	if fighters[0].hp <= 0.0 or fighters[1].hp <= 0.0:
		game_state = "result"
		status_label.text = (FIGHTERS[fighters[0].index].name if fighters[1].hp <= 0.0 else FIGHTERS[fighters[1].index].name) + " WINS — PRESS START TO REMATCH"
		menu_layer.visible = true
		fight_layer.visible = false
		hud_layer.visible = false
		back_button.visible = false
		pause_button.visible = false
		pause_overlay.visible = false
	queue_redraw()

func _update_fighter(f: Dictionary, delta: float) -> void:
	var p1: bool = f.player == 1
	var left := KEY_A if p1 else KEY_LEFT
	var right := KEY_D if p1 else KEY_RIGHT
	var jump := KEY_W if p1 else KEY_UP
	var attack := KEY_F if p1 else KEY_ENTER
	var direction := 0.0
	var is_cpu: bool = f.player == 2 and mode != "local"
	if f.stun > 0.0:
		f.stun -= delta
		f.vx = move_toward(f.vx, 0.0, 900.0 * delta)
	elif not is_cpu:
		if Input.is_key_pressed(left) or (p1 and touch_left):
			direction -= 1.0
		if Input.is_key_pressed(right) or (p1 and touch_right):
			direction += 1.0
		f.vx = direction * MOVE_SPEED
		if direction != 0.0:
			f.facing = int(signf(direction))
		if (Input.is_key_pressed(jump) or (p1 and touch_jump)) and f.grounded:
			f.vy = JUMP_SPEED
			f.grounded = false
		if Input.is_key_pressed(attack) or (p1 and touch_attack):
			_try_attack(f)
	var previous_y: float = f.y
	f.x += f.vx * delta
	f.y += f.vy * delta
	f.vy += GRAVITY * delta
	f.grounded = false
	# One-way platform collision: fighters can jump up through a platform,
	# then land on its top while descending, matching the multi-level arena.
	if f.vy >= 0.0:
		for platform in PLATFORMS:
			var overlaps_x: bool = f.x + 26.0 >= platform.position.x and f.x - 26.0 <= platform.end.x
			if overlaps_x and previous_y <= platform.position.y and f.y >= platform.position.y:
				f.y = platform.position.y
				f.vy = 0.0
				f.grounded = true
				break
	if f.y >= FLOOR_Y:
		f.y = FLOOR_Y
		f.vy = 0.0
		f.grounded = true
	f.x = clampf(f.x, 75.0, 1205.0)
	f.cooldown = maxf(0.0, f.cooldown - delta)
	f.attack = maxf(0.0, f.attack - delta)
	f.hit_flash = maxf(0.0, f.hit_flash - delta)
	f.walk += absf(f.vx) * delta * 0.02
	var viewport_size := get_viewport_rect().size
	var fit_scale := minf(viewport_size.x / 1280.0, viewport_size.y / 720.0)
	var offset := (viewport_size - Vector2(1280.0, 720.0) * fit_scale) * 0.5
	var world_position := Vector2(f.x, f.y - 56.0 + (sin(f.walk) * 1.5 if f.grounded else 0.0))
	f.sprite.position = offset + world_position * fit_scale
	f.sprite.scale = Vector2.ONE * f.base_scale * fit_scale
	f.sprite.flip_h = f.facing < 0
	f.sprite.modulate = Color(1, 0.55, 0.55) if f.hit_flash > 0.0 else Color.WHITE

func _update_cpu(cpu: Dictionary, delta: float) -> void:
	var target: Dictionary = fighters[0]
	var distance: float = target.x - cpu.x
	cpu.facing = 1 if distance > 0.0 else -1
	if cpu.stun <= 0.0:
		if absf(distance) > 145.0:
			cpu.vx = cpu.facing * MOVE_SPEED * 0.72
		else:
			cpu.vx = 0.0
			_try_attack(cpu)
		if target.y < cpu.y - 72.0 and cpu.grounded:
			cpu.vy = JUMP_SPEED
			cpu.grounded = false
	_update_fighter(cpu, delta)

func _try_attack(f: Dictionary) -> void:
	if f.cooldown <= 0.0 and f.stun <= 0.0:
		f.attack = 0.24
		f.cooldown = 0.62
		_spawn_burst(Vector2(f.x + f.facing * 65.0, f.y - 135.0), Color(FIGHTERS[f.index].color), 5)

func _resolve_hit(a: Dictionary, b: Dictionary) -> void:
	if a.attack <= 0.0 or a.attack > 0.19 or b.hit_flash > 0.0:
		return
	if absf(a.x - b.x) < 150.0 and absf(a.y - b.y) < 125.0:
		if mode != "training":
			b.hp = maxf(0.0, b.hp - 9.0)
		b.hit_flash = 0.24
		b.stun = 0.20
		b.vx = a.facing * 760.0
		b.vy = -420.0
		_spawn_burst(Vector2((a.x + b.x) * 0.5, (a.y + b.y) * 0.5 - 130.0), Color.WHITE, 16)

func _spawn_burst(origin: Vector2, tint: Color, count: int) -> void:
	for i in count:
		var angle := randf() * TAU
		var speed := randf_range(80.0, 400.0)
		particles.append({"position":origin,"velocity":Vector2.RIGHT.rotated(angle) * speed,
			"life":randf_range(0.15,0.4),"color":tint,"size":randf_range(3.0,8.0)})

func _update_particles(delta: float) -> void:
	for p in particles:
		p.life -= delta
		p.position += p.velocity * delta
		p.velocity.y += 500.0 * delta
	particles = particles.filter(func(p): return p.life > 0.0)

func _touch_press(control: String) -> void:
	match control:
		"left": touch_left = true
		"right": touch_right = true
		"jump": touch_jump = true
		"attack": touch_attack = true

func _touch_release(control: String) -> void:
	match control:
		"left": touch_left = false
		"right": touch_right = false
		"jump": touch_jump = false
		"attack": touch_attack = false

func _toggle_pause() -> void:
	if game_state == "fight":
		game_state = "paused"
		pause_overlay.visible = true
	elif game_state == "paused":
		game_state = "fight"
		pause_overlay.visible = false

func _draw() -> void:
	var viewport_size := get_viewport_rect().size
	var fit_scale := minf(viewport_size.x / 1280.0, viewport_size.y / 720.0)
	var offset := (viewport_size - Vector2(1280.0, 720.0) * fit_scale) * 0.5
	draw_set_transform(offset, 0.0, Vector2.ONE * fit_scale)

	# Reference-derived blue broadcast backdrop.
	draw_rect(Rect2(0, 0, 1280, 720), Color("#07518c"))
	for i in 18:
		var x := -360.0 + float(i) * 112.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(x, 0), Vector2(x + 42, 0), Vector2(x + 570, 720),
			Vector2(x + 490, 720)
		]), Color(0.10, 0.55, 0.91, 0.18 if i % 2 == 0 else 0.09))
	draw_rect(Rect2(0, 0, 1280, 14), Color("#10253b"))
	draw_rect(Rect2(0, 706, 1280, 14), Color("#10253b"))

	# The source footage shows a framed, multi-level grey arena.
	var arena := Rect2(248, 104, 784, 482)
	draw_rect(arena.grow(9), Color("#101923"))
	draw_rect(arena, Color("#b7b9bd"))
	draw_rect(Rect2(258, 114, 764, 462), Color("#555a61"))
	draw_rect(Rect2(270, 126, 740, 438), Color("#777b80"))
	draw_rect(Rect2(270, 126, 740, 14), Color("#d8dadd"))
	draw_rect(Rect2(270, 548, 740, 16), Color("#d8dadd"))
	draw_rect(Rect2(270, 338, 740, 12), Color("#e0e1e3"))
	# Upper and lower rooms, stair runs, and raised platforms.
	draw_rect(Rect2(292, 154, 184, 164), Color("#898d92"))
	draw_rect(Rect2(804, 154, 184, 164), Color("#898d92"))
	draw_rect(Rect2(292, 366, 184, 164), Color("#898d92"))
	draw_rect(Rect2(804, 366, 184, 164), Color("#898d92"))
	for i in 10:
		var step_x := 500.0 + float(i) * 20.0
		var step_y := 316.0 - float(i) * 16.0
		draw_rect(Rect2(step_x, step_y, 22, 16), Color("#c9cbd0"))
		draw_line(Vector2(step_x, step_y), Vector2(step_x + 22, step_y), Color("#f0f1f2"), 2)
	for i in 10:
		var step_x := 500.0 + float(i) * 20.0
		var step_y := 526.0 - float(i) * 16.0
		draw_rect(Rect2(step_x, step_y, 22, 16), Color("#c9cbd0"))
	for x in [316.0, 964.0]:
		draw_rect(Rect2(x, 166, 112, 12), Color("#c4c6ca"))
		draw_rect(Rect2(x, 488, 112, 12), Color("#c4c6ca"))
	# Dark broadcast footer with red and violet player status strips.
	draw_rect(Rect2(0, 590, 1280, 116), Color("#090d16"))
	draw_rect(Rect2(22, 612, 500, 54), Color("#6d1722"))
	draw_rect(Rect2(758, 612, 500, 54), Color("#56175e"))
	draw_rect(Rect2(22, 612, 500, 8), Color("#f0443e"))
	draw_rect(Rect2(758, 612, 500, 8), Color("#d64ad7"))
	draw_rect(Rect2(30, 628, 480, 22), Color("#a92831"))
	draw_rect(Rect2(770, 628, 480, 22), Color("#8d2995"))
	for i in 9:
		var dot_x := 580.0 + float(i) * 15.0
		draw_circle(Vector2(dot_x, 639), 4.0, Color("#f0d5e8"))
	draw_string(ThemeDB.fallback_font, Vector2(600, 688), "1  -  0", HORIZONTAL_ALIGNMENT_CENTER, 80, 22, Color.WHITE)

	for p in particles:
		draw_circle(Vector2(p.position.x, p.position.y), p.size, p.color)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
