extends Node2D

const TILE := 36
const COLS := 23
const ROWS := 11
const ORIGIN := Vector2(66, 72)
const FLOOR := 0
const WALL := 1
const CRATE := 2
const BOMB_FUSE := 1.65
const BLAST_TIME := 0.34
const MAX_TEAM := 10
const MAX_COLLECTION := 100
const STORAGE_PAGE_SIZE := 4
const BASE_STAMINA := 1.0
const ACTIVE_STAMINA_DRAIN := BASE_STAMINA / 60.0
const REST_STAMINA_RECOVERY := BASE_STAMINA / 120.0
const MAX_PIERCE := 99
const MIN_FUSE := 0.4
const RESUME_STAMINA := BASE_STAMINA
const STARTER_BOMBER := 10
const REST_SWAP_THRESHOLD := 0.0
const RESERVE_ENTRY_MIN := BASE_STAMINA
const PACK_1_PRICE := 50
const PACK_5_PRICE := 200
const PACK_10_PRICE := 360
const BASE_CRATE_HP := 6

const RARITIES := ["Comum", "Incomum", "Raro", "Épico", "Lendário", "Mítico", "Divino"]
const RARITY_COLORS := ["#9099a8", "#54c978", "#4d9cff", "#b77aff", "#f0c24d", "#ef5961", "#45e0d4"]
const ODDS := [65.0, 24.0, 8.0, 2.5, 0.45, 0.045, 0.005]
const RARITY_DAMAGE := [1, 2, 3, 4, 6, 8, 10]
const SKILLS := [
	{"name": "Botas Turbo", "description": "Velocidade +2", "effect": "speed", "amount": 2},
	{"name": "Multibomba", "description": "Pode manter +1 bomba ativa", "effect": "bombs", "amount": 1},
	{"name": "Arsenal", "description": "Pode manter +2 bombas ativas", "effect": "bombs", "amount": 2},
	{"name": "Chama Longa", "description": "Alcance da explosão +2", "effect": "range", "amount": 2},
	{"name": "Carga Pesada", "description": "Dano por explosão +1", "effect": "damage", "amount": 1},
	{"name": "Bomba Perfurante", "description": "Atravessa +1 caixa", "effect": "pierce", "amount": 1},
	{"name": "Reação em Cadeia", "description": "Detona bombas próximas", "effect": "chain", "amount": 1},
	{"name": "Pavio Relâmpago", "description": "Pavio 35% mais curto", "effect": "fuse", "amount": 1},
	{"name": "Bolso Fundo", "description": "Ganha moedas extras por caixa", "effect": "coins", "amount": 1}
]
const BOMBERS := [
	{"name": "Capitão Bomba", "sprite": "pirate", "rarity": 0, "skill": "Botas de corsário: deslocamento mais rápido.", "color": "#e85a48", "speed": 0.19, "bombs": 1, "range": 2, "pierce": 0, "chain": false, "fuse": 1.0, "coins": 1},
	{"name": "Byte", "sprite": "robot", "rarity": 4, "skill": "Plasma: chamas atravessam todas as caixas.", "color": "#45d8d1", "speed": 0.24, "bombs": 1, "range": 4, "pierce": 99, "chain": false, "fuse": 1.0, "coins": 1},
	{"name": "Rei Pixel", "sprite": "royal", "rarity": 4, "skill": "Bomba real: alcance maior e duas bombas.", "color": "#eac454", "speed": 0.23, "bombs": 2, "range": 3, "pierce": 0, "chain": false, "fuse": 1.0, "coins": 1},
	{"name": "Osso", "sprite": "skeleton", "rarity": 2, "skill": "Bomba espectral: atravessa uma caixa.", "color": "#ded6bd", "speed": 0.24, "bombs": 1, "range": 2, "pierce": 1, "chain": false, "fuse": 1.0, "coins": 1},
	{"name": "Viking", "sprite": "viking", "rarity": 2, "skill": "Bomba de impacto: detona bombas próximas.", "color": "#c88a48", "speed": 0.25, "bombs": 2, "range": 2, "pierce": 0, "chain": true, "fuse": 1.0, "coins": 1},
	{"name": "Explorador", "sprite": "explorer", "rarity": 0, "skill": "Olho de explorador: ganha moedas extras.", "color": "#bc874b", "speed": 0.25, "bombs": 1, "range": 2, "pierce": 0, "chain": false, "fuse": 1.0, "coins": 2},
	{"name": "Chef", "sprite": "chef", "rarity": 1, "skill": "Bomba pimenta: pavio 30% mais curto.", "color": "#f4f1e8", "speed": 0.24, "bombs": 1, "range": 2, "pierce": 0, "chain": false, "fuse": 0.7, "coins": 1},
	{"name": "Glacial", "sprite": "ice", "rarity": 3, "skill": "Estouro congelante: alcance maior e reação em cadeia.", "color": "#8fdcf4", "speed": 0.24, "bombs": 1, "range": 3, "pierce": 0, "chain": true, "fuse": 1.0, "coins": 1},
	{"name": "Inferno", "sprite": "fire", "rarity": 4, "skill": "Bomba incendiária: atravessa duas caixas.", "color": "#ff713a", "speed": 0.23, "bombs": 1, "range": 3, "pierce": 2, "chain": false, "fuse": 1.0, "coins": 1},
	{"name": "Órbita", "sprite": "astronaut", "rarity": 6, "skill": "Núcleo estelar: alcance máximo, perfuração e reação.", "color": "#e9e2bf", "speed": 0.21, "bombs": 2, "range": 5, "pierce": 99, "chain": true, "fuse": 1.0, "coins": 1},
	{"name": "Bombinho", "sprite": "classic", "rarity": 0, "skill": "Bomba de ouro: recebe moedas extras por caixa.", "color": "#f7f3e4", "speed": 0.25, "bombs": 1, "range": 2, "pierce": 0, "chain": false, "fuse": 1.0, "coins": 2},
	{"name": "Sombra", "sprite": "ninja", "rarity": 3, "skill": "Passos ninja: move rápido e cruza uma caixa.", "color": "#414c77", "speed": 0.17, "bombs": 1, "range": 2, "pierce": 1, "chain": false, "fuse": 1.0, "coins": 1},
	{"name": "Cavaleiro Rubi", "sprite": "red_knight", "rarity": 2, "skill": "Dupla carga: pode manter duas bombas.", "color": "#e24745", "speed": 0.24, "bombs": 2, "range": 2, "pierce": 0, "chain": false, "fuse": 1.0, "coins": 1},
	{"name": "Azul", "sprite": "blue", "rarity": 1, "skill": "Turbo azul: anda mais rápido.", "color": "#3989e8", "speed": 0.20, "bombs": 1, "range": 2, "pierce": 0, "chain": false, "fuse": 1.0, "coins": 1},
	{"name": "Verde", "sprite": "green", "rarity": 1, "skill": "Sorte verde: ganha moedas extras.", "color": "#5dbc58", "speed": 0.24, "bombs": 1, "range": 2, "pierce": 0, "chain": false, "fuse": 1.0, "coins": 2},
	{"name": "Amarelo", "sprite": "yellow", "rarity": 1, "skill": "Linha de bombas: até três bombas ativas.", "color": "#efb83c", "speed": 0.24, "bombs": 3, "range": 2, "pierce": 0, "chain": false, "fuse": 1.0, "coins": 1},
	{"name": "Coração", "sprite": "pink_cat", "rarity": 1, "skill": "Chama carinhosa: alcance +1.", "color": "#ef82ad", "speed": 0.23, "bombs": 1, "range": 3, "pierce": 0, "chain": false, "fuse": 1.0, "coins": 1},
	{"name": "Pistoleiro", "sprite": "cowboy", "rarity": 2, "skill": "Saque rápido: pavio 25% mais curto.", "color": "#c38a55", "speed": 0.22, "bombs": 1, "range": 2, "pierce": 0, "chain": false, "fuse": 0.75, "coins": 1},
	{"name": "Ninja Violeta", "sprite": "purple_ninja", "rarity": 5, "skill": "Bomba fantasma: grande alcance e perfuração total.", "color": "#9974d6", "speed": 0.16, "bombs": 1, "range": 4, "pierce": 99, "chain": false, "fuse": 1.0, "coins": 1},
	{"name": "Laranja", "sprite": "orange_robot", "rarity": 5, "skill": "Robô de assalto: três bombas e alcance ampliado.", "color": "#ed8b39", "speed": 0.22, "bombs": 3, "range": 4, "pierce": 1, "chain": true, "fuse": 1.0, "coins": 1}
]

var board: Array[Array] = []
var crate_hp: Array[Array] = []
var crate_max_hp: Array[Array] = []
var bombs: Array[Dictionary] = []
var blasts: Array[Dictionary] = []
var team: Array[int] = []
var reserve_team: Array[int] = []
var cards: Array[Dictionary] = []
var units: Array[Dictionary] = []
var sprite_frames: Array[Array] = []
var run_time := 0.0
var crates_broken := 0
var stages_cleared := 0
var coins := 500
var font: Font
var inventory: Array[int] = []
var status_text := "Bombinho está pronto! Abra a loja para recrutar mais Bombers."
var ui_status: Label
var ui_coins: Label
var ui_collection: Label
var ui_team: Label
var ui_shop_panel: PanelContainer
var ui_shop_shade: ColorRect
var ui_roster_panel: PanelContainer
var ui_roster_grid: GridContainer
var ui_roster_summary: Label
var ui_roster_status: Label
var ui_team_button: Button
var ui_roster_energy: Dictionary = {}
var ui_team_energy: Dictionary = {}
var ui_roster_filters: Array[Button] = []
var ui_roster_page_label: Label
var ui_roster_prev: Button
var ui_roster_next: Button
var ui_card_preview_window: Window
var storage_page := 0
var ui_active_lane: GridContainer
var ui_reserve_lane: GridContainer
var ui_team_view: VBoxContainer
var ui_inventory_view: VBoxContainer
var ui_team_tab_button: Button
var ui_inventory_tab_button: Button
var ui_roster_sort: OptionButton
var ui_roster_search: LineEdit
var roster_tab := 0
var storage_sort := 0
var roster_filter := -1
var current_world := 1


func _ready() -> void:
	var game_window := get_window()
	game_window.unresizable = false
	game_window.min_size = Vector2i(640, 360)
	game_window.max_size = Vector2i(1920, 1080)
	font = ThemeDB.fallback_font
	randomize()
	inventory.resize(BOMBERS.size())
	inventory.fill(0)
	cards.append(_create_card_instance(STARTER_BOMBER, randi_range(0, SKILLS.size() - 1)))
	team.append(0)
	inventory[STARTER_BOMBER] = 1
	for bomber in BOMBERS:
		var frames: Array[Texture2D] = []
		for frame in range(8):
			frames.append(load("res://sprites/%s_%d.png" % [bomber.sprite, frame]))
		sprite_frames.append(frames)
	new_game()
	_build_shop_ui()


func _create_card_instance(character_id: int, skill_id: int) -> Dictionary:
	var base: Dictionary = BOMBERS[character_id]
	var rarity := int(base.rarity)
	var basic_rarity := rarity <= 1
	var speed_stat := 1 if basic_rarity else clampi(int(round((0.42 - float(base.speed)) / 0.032)), 1, 10)
	var stats := {
		"speed": speed_stat,
		"damage": 1 if basic_rarity else int(RARITY_DAMAGE[rarity]),
		"range": 1 if basic_rarity else clampi(int(base.range), 1, 10),
		"stamina": 1
	}
	var card := {
		"character": character_id,
		"rarity": rarity,
		"skill": skill_id,
		"stats": stats,
		"bombs": 1 if basic_rarity else maxi(1, int(base.bombs)),
		"pierce": 0 if basic_rarity else int(base.pierce),
		"chain": false if basic_rarity else bool(base.chain),
		"fuse": 1.0 if basic_rarity else float(base.fuse),
		"coins": 1 if basic_rarity else int(base.coins),
		"stamina": BASE_STAMINA,
		"stamina_max": BASE_STAMINA,
		"resting": false
	}
	var skill: Dictionary = SKILLS[skill_id]
	var amount := int(skill.amount)
	match str(skill.effect):
		"speed":
			stats.speed = clampi(int(stats.speed) + amount, 1, 10)
		"bombs":
			card.bombs = int(card.bombs) + amount
		"range":
			stats.range = clampi(int(stats.range) + amount, 1, 10)
		"damage":
			stats.damage = clampi(int(stats.damage) + amount, 1, 10)
		"pierce":
			card.pierce = int(card.pierce) + amount
		"chain":
			card.chain = true
		"fuse":
			card.fuse = float(card.fuse) * 0.65
		"coins":
			card.coins = int(card.coins) + amount
	card.pierce = mini(int(card.pierce), MAX_PIERCE)
	card.fuse = clampf(float(card.fuse), MIN_FUSE, 1.0)
	card.skill_name = str(skill.name)
	card.skill_description = str(skill.description)
	return card


func _speed_delay(speed_stat: int) -> float:
	return 0.42 - float(clampi(speed_stat, 1, 10)) * 0.032


func new_game() -> void:
	board.clear()
	crate_hp.clear()
	crate_max_hp.clear()
	bombs.clear()
	blasts.clear()
	units.clear()
	crates_broken = 0
	for y in range(ROWS):
		var row: Array[int] = []
		var hp_row: Array[int] = []
		var max_hp_row: Array[int] = []
		for x in range(COLS):
			var value := FLOOR
			if x == 0 or y == 0 or x == COLS - 1 or y == ROWS - 1:
				value = WALL
			elif x % 2 == 0 and y % 2 == 0:
				value = WALL
			elif not _near_spawn(Vector2i(x, y)) and ((x * 17 + y * 31) % 5 < 2):
				value = CRATE
			row.append(value)
			var box_hp := BASE_CRATE_HP + floori(stages_cleared / 2.0)
			hp_row.append(box_hp if value == CRATE else 0)
			max_hp_row.append(box_hp if value == CRATE else 0)
		board.append(row)
		crate_hp.append(hp_row)
		crate_max_hp.append(max_hp_row)
	for i in range(team.size()):
		_add_unit_state(team[i], i)
	queue_redraw()


func _near_spawn(cell: Vector2i) -> bool:
	for spawn in _spawn_points():
		if absi(cell.x - spawn.x) <= 1 and absi(cell.y - spawn.y) <= 1:
			return true
	return false


func _spawn_points() -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for row in [1, 3, 5, 7, 9]:
		result.append(Vector2i(1, row))
	for row in [1, 3, 5, 7, 9]:
		result.append(Vector2i(COLS - 2, row))
	return result


func _add_unit_state(card_index: int, slot: int) -> void:
	var points := _spawn_points()
	var cell: Vector2i = points[slot % points.size()]
	for offset in range(points.size()):
		var candidate: Vector2i = points[(slot + offset) % points.size()]
		if board[candidate.y][candidate.x] == FLOOR and not _unit_at(candidate) and not _bomb_at(candidate):
			cell = candidate
			break
	units.append({"card": card_index, "cell": cell, "move_clock": 0.15, "bomb_clock": 0.4, "facing": Vector2i.DOWN})


func _process(delta: float) -> void:
	run_time += delta
	_update_stamina(delta)
	for i in range(units.size()):
		if _is_resting(units[i].card):
			continue
		units[i].move_clock -= delta
		units[i].bomb_clock -= delta
		if units[i].move_clock <= 0.0:
			_auto_step_unit(i)
			var card: Dictionary = cards[units[i].card]
			units[i].move_clock = _speed_delay(int(card.stats.speed))
	_update_bombs(delta)
	_update_blasts(delta)
	if _crate_count() == 0 and bombs.is_empty():
		_advance_stage()
	_update_ui()
	queue_redraw()


func _is_resting(card_index: int) -> bool:
	return bool(cards[card_index].get("resting", false))


func _update_stamina(delta: float) -> void:
	for card_index in team:
		var card: Dictionary = cards[card_index]
		var energy := float(card.stamina)
		var stamina_stat := clampi(int(card.stats.get("stamina", 1)), 1, 10)
		var active_drain := ACTIVE_STAMINA_DRAIN / float(stamina_stat)
		if _is_resting(card_index):
			energy = minf(float(card.stamina_max), energy + delta * REST_STAMINA_RECOVERY)
			if energy >= RESUME_STAMINA:
				card.resting = false
		else:
			energy = maxf(0.0, energy - delta * active_drain)
			if energy <= 0.0:
				card.resting = true
		card.stamina = energy
	for card_index in reserve_team:
		var reserve_card: Dictionary = cards[card_index]
		reserve_card.stamina = minf(float(reserve_card.stamina_max), float(reserve_card.stamina) + delta * REST_STAMINA_RECOVERY)
		reserve_card.resting = false
	for i in range(units.size()):
		if _is_resting(units[i].card) and not reserve_team.is_empty():
			_swap_tired_bomber(i)


func _swap_tired_bomber(unit_index: int) -> void:
	var replacement_position := -1
	var highest_stamina := REST_SWAP_THRESHOLD
	for i in range(reserve_team.size()):
		var energy := float(cards[reserve_team[i]].stamina)
		if energy >= RESERVE_ENTRY_MIN and energy > highest_stamina:
			highest_stamina = energy
			replacement_position = i
	if replacement_position < 0:
		return
	var tired_card: int = team[unit_index]
	var replacement: int = reserve_team[replacement_position]
	cards[tired_card].resting = false
	reserve_team.remove_at(replacement_position)
	reserve_team.append(tired_card)
	team[unit_index] = replacement
	units[unit_index].card = replacement
	units[unit_index].move_clock = 0.1
	units[unit_index].bomb_clock = 0.5
	status_text = "%s descansou; %s entrou como titular." % [BOMBERS[cards[tired_card].character].name, BOMBERS[cards[replacement].character].name]


func _auto_step_unit(unit_index: int) -> void:
	var unit: Dictionary = units[unit_index]
	var current: Vector2i = unit.cell
	if _in_blast_zone(current):
		_evade_blast(unit_index)
		return
	var card: Dictionary = cards[unit.card]
	if unit.bomb_clock <= 0.0 and _unit_bomb_count(unit_index) < int(card.bombs) and _bomb_can_hit_crate(current, card):
		var plant_chance := 0.48 if _adjacent_crate(current) else 0.14
		if randf() < plant_chance:
			_place_auto_bomb(unit_index)
			return
	var candidates: Array[Vector2i] = []
	for direction in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
		var next: Vector2i = current + direction
		if _walkable(next, unit_index):
			candidates.append(next)
	if candidates.is_empty():
		return
	if candidates.size() > 1 and randf() < 0.75:
		var forward: Array[Vector2i] = []
		for candidate in candidates:
			if candidate - current != -unit.facing:
				forward.append(candidate)
		if not forward.is_empty():
			candidates = forward
	var destination: Vector2i = candidates.pick_random()
	unit.facing = destination - current
	unit.cell = destination


func _bomb_can_hit_crate(origin: Vector2i, card: Dictionary) -> bool:
	for direction in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
		for distance in range(1, int(card.stats.range) + 1):
			var cell: Vector2i = origin + direction * distance
			if board[cell.y][cell.x] == WALL:
				break
			if board[cell.y][cell.x] == CRATE:
				return true
	return _adjacent_crate(origin)


func _walkable(cell: Vector2i, unit_index: int, avoid_blast: bool = true) -> bool:
	if cell.x <= 0 or cell.x >= COLS - 1 or cell.y <= 0 or cell.y >= ROWS - 1:
		return false
	if board[cell.y][cell.x] != FLOOR or _bomb_at(cell) or _unit_at(cell, unit_index):
		return false
	return not avoid_blast or not _in_blast_zone(cell)


func _unit_at(cell: Vector2i, ignore_index: int = -1) -> bool:
	for i in range(units.size()):
		if i != ignore_index and units[i].cell == cell:
			return true
	return false


func _adjacent_crate(cell: Vector2i) -> bool:
	for direction in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
		if board[cell.y + direction.y][cell.x + direction.x] == CRATE:
			return true
	return false


func _place_auto_bomb(unit_index: int) -> void:
	var card: Dictionary = cards[units[unit_index].card]
	bombs.append({"cell": units[unit_index].cell, "fuse": BOMB_FUSE * float(card.fuse), "owner": units[unit_index].card, "card": units[unit_index].card, "range": int(card.stats.range), "damage": int(card.stats.damage), "pierce": int(card.pierce), "chain": bool(card.chain), "coins": int(card.coins)})
	units[unit_index].bomb_clock = 0.85


func _unit_bomb_count(unit_index: int) -> int:
	var count := 0
	for bomb in bombs:
		if bomb.owner == units[unit_index].card:
			count += 1
	return count


func _bomb_at(cell: Vector2i) -> bool:
	for bomb in bombs:
		if bomb.cell == cell:
			return true
	return false


func _evade_blast(unit_index: int) -> void:
	var start: Vector2i = units[unit_index].cell
	var queue: Array[Vector2i] = [start]
	var first_step: Dictionary = {start: start}
	var index := 0
	while index < queue.size():
		var cell := queue[index]
		index += 1
		if cell != start and not _in_blast_zone(cell):
			var next: Vector2i = first_step[cell]
			units[unit_index].facing = next - start
			units[unit_index].cell = next
			return
		for direction in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
			var neighbor: Vector2i = cell + direction
			if _walkable(neighbor, unit_index, false) and not first_step.has(neighbor):
				first_step[neighbor] = neighbor if cell == start else first_step[cell]
				queue.append(neighbor)


func _in_blast_zone(cell: Vector2i) -> bool:
	for blast in blasts:
		if blast.cells.has(cell):
			return true
	for bomb in bombs:
		if cell == bomb.cell:
			return true
		for direction in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
			var pierced := 0
			for distance in range(1, int(bomb.range) + 1):
				var affected: Vector2i = bomb.cell + direction * distance
				if board[affected.y][affected.x] == WALL:
					break
				if affected == cell:
					return true
				if board[affected.y][affected.x] == CRATE:
					pierced += 1
					if pierced > int(bomb.pierce):
						break
	return false


func _update_bombs(delta: float) -> void:
	for i in range(bombs.size() - 1, -1, -1):
		bombs[i].fuse -= delta
		if bombs[i].fuse <= 0.0:
			var bomb: Dictionary = bombs[i]
			bombs.remove_at(i)
			_explode(bomb)


func _explode(bomb: Dictionary) -> void:
	var center: Vector2i = bomb.cell
	var cells: Array[Vector2i] = [center]
	for direction in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
		var pierced := 0
		for distance in range(1, int(bomb.range) + 1):
			var cell: Vector2i = center + direction * distance
			if board[cell.y][cell.x] == WALL:
				break
			cells.append(cell)
			if board[cell.y][cell.x] == CRATE:
				crate_hp[cell.y][cell.x] -= int(bomb.damage)
				if crate_hp[cell.y][cell.x] <= 0:
					board[cell.y][cell.x] = FLOOR
					coins += 25 * int(bomb.coins)
					crates_broken += 1
				pierced += 1
				if pierced > int(bomb.pierce):
					break
			if bool(bomb.chain):
				for j in range(bombs.size() - 1, -1, -1):
					if bombs[j].cell == cell:
						bombs[j].fuse = 0.0
	blasts.append({"cells": cells, "time": BLAST_TIME})


func _update_blasts(delta: float) -> void:
	for i in range(blasts.size() - 1, -1, -1):
		blasts[i].time -= delta
		if blasts[i].time <= 0.0:
			blasts.remove_at(i)


func _advance_stage() -> void:
	stages_cleared += 1
	coins += 100
	status_text = "Arena limpa! +100 moedas. Fase %d começando." % (stages_cleared + 1)
	new_game()


func _crate_count() -> int:
	var count := 0
	for row in board:
		for tile in row:
			if tile == CRATE:
				count += 1
	return count


func _build_shop_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	ui_shop_shade = ColorRect.new()
	ui_shop_shade.color = Color(0.02, 0.04, 0.08, 0.76)
	ui_shop_shade.size = Vector2(960, 540)
	ui_shop_shade.visible = false
	layer.add_child(ui_shop_shade)
	var shop_button := Button.new()
	shop_button.text = "LOJA"
	shop_button.position = Vector2(856, 8)
	shop_button.size = Vector2(92, 44)
	shop_button.icon = _make_shop_icon()
	shop_button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	shop_button.expand_icon = false
	shop_button.add_theme_font_size_override("font_size", 16)
	shop_button.add_theme_color_override("font_color", Color("#17202a"))
	shop_button.add_theme_stylebox_override("normal", _cyber_button_style(Color("#49371c"), Color("#ffc955")))
	shop_button.add_theme_stylebox_override("hover", _cyber_button_style(Color("#695024"), Color("#ffe28b")))
	shop_button.pressed.connect(func() -> void:
		ui_shop_shade.visible = not ui_shop_shade.visible
		ui_shop_panel.visible = ui_shop_shade.visible
	)
	layer.add_child(shop_button)
	var world_button := Button.new()
	world_button.text = "MUNDO 01"
	world_button.position = Vector2(505, 8)
	world_button.size = Vector2(112, 44)
	world_button.add_theme_color_override("font_color", Color("#c5d9ff"))
	world_button.add_theme_stylebox_override("normal", _cyber_button_style(Color("#13243b"), Color("#9b70e8")))
	world_button.add_theme_stylebox_override("hover", _cyber_button_style(Color("#282a50"), Color("#c08dff")))
	world_button.pressed.connect(func() -> void:
		status_text = "Seletor de mundos: os mundos serão adicionados depois."
		_update_ui()
	)
	layer.add_child(world_button)
	ui_team_button = Button.new()
	ui_team_button.text = "BOMBERS  ≡\nABRIR PAINEL [%d/10]" % team.size()
	ui_team_button.position = Vector2(618, 3)
	ui_team_button.size = Vector2(170, 48)
	ui_team_button.tooltip_text = "Gerenciar titulares, reservas e coleção"
	ui_team_button.add_theme_font_size_override("font_size", 10)
	ui_team_button.add_theme_color_override("font_color", Color("#dffcff"))
	ui_team_button.icon = _make_bomber_icon()
	ui_team_button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	ui_team_button.expand_icon = false
	ui_team_button.add_theme_stylebox_override("normal", _cyber_button_style(Color("#102239"), Color("#58e9f3")))
	ui_team_button.add_theme_stylebox_override("hover", _cyber_button_style(Color("#193954"), Color("#a0fbff")))
	ui_team_button.pressed.connect(_toggle_roster_panel)
	layer.add_child(ui_team_button)
	ui_shop_panel = PanelContainer.new()
	ui_shop_panel.position = Vector2(70, 16)
	ui_shop_panel.size = Vector2(820, 508)
	ui_shop_panel.visible = false
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#0b192b")
	panel_style.border_color = Color("#ffc955")
	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(10)
	ui_shop_panel.add_theme_stylebox_override("panel", panel_style)
	layer.add_child(ui_shop_panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 7)
	ui_shop_panel.add_child(layout)
	var title_row := HBoxContainer.new()
	layout.add_child(title_row)
	var title := Label.new()
	title.text = "LOJA DE BOMBER CARDS"
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", Color("#fff0b0"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(title)
	var close_button := Button.new()
	close_button.text = "FECHAR"
	close_button.pressed.connect(func() -> void:
		ui_shop_shade.visible = false
		ui_shop_panel.visible = false
	)
	title_row.add_child(close_button)
	ui_coins = Label.new()
	ui_coins.add_theme_color_override("font_color", Color("#f6cc54"))
	layout.add_child(ui_coins)
	ui_collection = Label.new()
	ui_collection.add_theme_color_override("font_color", Color("#d7e4e8"))
	layout.add_child(ui_collection)
	var odds := Label.new()
	odds.text = "CHANCE POR CARTA  ·  COMUM 65%  ·  INCOMUM 24%  ·  RARO 8%  ·  ÉPICO 2,5%  ·  LENDÁRIO 0,45%  ·  MÍTICO 0,045%  ·  DIVINO 0,005%"
	odds.add_theme_color_override("font_color", Color("#e6bc81"))
	odds.add_theme_font_size_override("font_size", 9)
	odds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(odds)
	var skill_pool := Label.new()
	skill_pool.text = "HABILIDADES SORTEADAS: Botas Turbo · Multibomba · Arsenal · Chama Longa · Carga Pesada · Bomba Perfurante · Reação em Cadeia · Pavio Relâmpago · Bolso Fundo"
	skill_pool.add_theme_color_override("font_color", Color("#b8c8d5"))
	skill_pool.add_theme_font_size_override("font_size", 9)
	skill_pool.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(skill_pool)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	layout.add_child(buttons)
	_add_pack_product(buttons, "PACOTE UNITÁRIO", "1 CARTA", PACK_1_PRICE, 1, Color("#4ce7f2"), 10)
	_add_pack_product(buttons, "PACOTE DE RECRUTA", "5 CARTAS", PACK_5_PRICE, 5, Color("#ae75ff"), 0)
	_add_pack_product(buttons, "PACOTE DE ELITE", "10 CARTAS", PACK_10_PRICE, 10, Color("#ffc955"), 1)
	ui_status = Label.new()
	ui_status.add_theme_color_override("font_color", Color("#c2d7df"))
	ui_status.add_theme_font_size_override("font_size", 12)
	ui_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(ui_status)
	_update_ui()
	_build_roster_ui()


func _build_roster_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.03, 0.07, 0.88)
	shade.size = Vector2(960, 540)
	shade.visible = false
	layer.add_child(shade)
	ui_roster_panel = PanelContainer.new()
	ui_roster_panel.position = Vector2(12, 12)
	ui_roster_panel.size = Vector2(936, 516)
	ui_roster_panel.visible = false
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#091426")
	panel_style.border_color = Color("#48e8f5")
	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(8)
	panel_style.shadow_color = Color(0.1, 0.8, 1.0, 0.22)
	panel_style.shadow_size = 8
	ui_roster_panel.add_theme_stylebox_override("panel", panel_style)
	layer.add_child(ui_roster_panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 5)
	ui_roster_panel.add_child(layout)
	var header := HBoxContainer.new()
	layout.add_child(header)
	var title := Label.new()
	title.text = "BOMBERS  /  CENTRAL DE EQUIPE"
	title.add_theme_font_size_override("font_size", 19)
	title.add_theme_color_override("font_color", Color("#79f3f5"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close_button := Button.new()
	close_button.text = "FECHAR  X"
	close_button.add_theme_stylebox_override("normal", _cyber_button_style(Color("#382438"), Color("#ff6482")))
	close_button.add_theme_stylebox_override("hover", _cyber_button_style(Color("#603044"), Color("#ff829a")))
	close_button.pressed.connect(func() -> void: _toggle_roster_panel())
	header.add_child(close_button)
	ui_roster_summary = Label.new()
	ui_roster_summary.add_theme_font_size_override("font_size", 11)
	ui_roster_summary.add_theme_color_override("font_color", Color("#70e8ff"))
	layout.add_child(ui_roster_summary)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	layout.add_child(tabs)
	ui_team_tab_button = _make_roster_tab_button("EQUIPE  /  BATALHANDO + RESERVAS", true)
	ui_team_tab_button.pressed.connect(func() -> void: _set_roster_tab(0))
	tabs.add_child(ui_team_tab_button)
	ui_inventory_tab_button = _make_roster_tab_button("INVENTÁRIO  /  CARTAS GUARDADAS", false)
	ui_inventory_tab_button.pressed.connect(func() -> void: _set_roster_tab(1))
	tabs.add_child(ui_inventory_tab_button)
	ui_team_view = VBoxContainer.new()
	ui_team_view.add_theme_constant_override("separation", 7)
	ui_team_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(ui_team_view)
	var stamina_row := HBoxContainer.new()
	stamina_row.add_theme_constant_override("separation", 8)
	ui_team_view.add_child(stamina_row)
	var stamina_hint := Label.new()
	stamina_hint.text = "CICLO DE TESTE  ·  1 ponto de stamina = 1 min batalhando  ·  1 ponto recupera em 2 min na reserva"
	stamina_hint.add_theme_font_size_override("font_size", 9)
	stamina_hint.add_theme_color_override("font_color", Color("#9cc4d8"))
	stamina_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stamina_hint.clip_text = true
	stamina_row.add_child(stamina_hint)
	var team_back_button := Button.new()
	team_back_button.text = "VOLTAR À ARENA"
	team_back_button.custom_minimum_size = Vector2(138, 28)
	team_back_button.add_theme_font_size_override("font_size", 9)
	team_back_button.add_theme_color_override("font_color", Color("#eafaff"))
	team_back_button.add_theme_stylebox_override("normal", _cyber_button_style(Color("#103441"), Color("#51e9f4")))
	team_back_button.add_theme_stylebox_override("hover", _cyber_button_style(Color("#1b5062"), Color("#a0fbff")))
	team_back_button.pressed.connect(_toggle_roster_panel)
	stamina_row.add_child(team_back_button)
	_build_team_lane(ui_team_view, "BATALHANDO", true)
	_build_team_lane(ui_team_view, "RESERVAS", false)
	ui_inventory_view = VBoxContainer.new()
	ui_inventory_view.add_theme_constant_override("separation", 5)
	ui_inventory_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ui_inventory_view.visible = false
	layout.add_child(ui_inventory_view)
	var inventory_header := HBoxContainer.new()
	ui_inventory_view.add_child(inventory_header)
	var storage_title := Label.new()
	storage_title.text = "ARMAZENADOS  /  BOMBERS FORA DA EQUIPE"
	storage_title.add_theme_font_size_override("font_size", 12)
	storage_title.add_theme_color_override("font_color", Color("#bacbe0"))
	storage_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inventory_header.add_child(storage_title)
	var back_button := Button.new()
	back_button.text = "VOLTAR À ARENA"
	back_button.tooltip_text = "Fechar a bolsa e voltar ao jogo"
	back_button.custom_minimum_size = Vector2(138, 30)
	back_button.add_theme_font_size_override("font_size", 9)
	back_button.add_theme_color_override("font_color", Color("#eafaff"))
	back_button.add_theme_stylebox_override("normal", _cyber_button_style(Color("#103441"), Color("#51e9f4")))
	back_button.add_theme_stylebox_override("hover", _cyber_button_style(Color("#1b5062"), Color("#a0fbff")))
	back_button.pressed.connect(_toggle_roster_panel)
	inventory_header.add_child(back_button)
	var page_controls := HBoxContainer.new()
	page_controls.add_theme_constant_override("separation", 5)
	inventory_header.add_child(page_controls)
	ui_roster_prev = Button.new()
	ui_roster_prev.text = "◀"
	ui_roster_prev.add_theme_stylebox_override("normal", _cyber_button_style(Color("#101b2b"), Color("#4ce7f2")))
	ui_roster_prev.pressed.connect(func() -> void: _change_storage_page(-1))
	page_controls.add_child(ui_roster_prev)
	ui_roster_page_label = Label.new()
	ui_roster_page_label.add_theme_font_size_override("font_size", 10)
	ui_roster_page_label.add_theme_color_override("font_color", Color("#91b2d1"))
	page_controls.add_child(ui_roster_page_label)
	ui_roster_next = Button.new()
	ui_roster_next.text = "▶"
	ui_roster_next.add_theme_stylebox_override("normal", _cyber_button_style(Color("#101b2b"), Color("#4ce7f2")))
	ui_roster_next.pressed.connect(func() -> void: _change_storage_page(1))
	page_controls.add_child(ui_roster_next)
	var filters := HBoxContainer.new()
	filters.add_theme_constant_override("separation", 4)
	ui_inventory_view.add_child(filters)
	ui_roster_filters.clear()
	var all_button := _make_filter_button("TODOS", -1, Color("#4ce7f2"))
	filters.add_child(all_button)
	ui_roster_filters.append(all_button)
	for rarity in range(RARITIES.size()):
		var rarity_color := Color(RARITY_COLORS[rarity])
		var filter_button := _make_filter_button(RARITIES[rarity].to_upper(), rarity, rarity_color)
		filters.add_child(filter_button)
		ui_roster_filters.append(filter_button)
	var sort_row := HBoxContainer.new()
	sort_row.add_theme_constant_override("separation", 8)
	ui_inventory_view.add_child(sort_row)
	var sort_label := Label.new()
	sort_label.text = "ORDENAR CARTAS"
	sort_label.add_theme_font_size_override("font_size", 10)
	sort_label.add_theme_color_override("font_color", Color("#a9bdd1"))
	sort_row.add_child(sort_label)
	ui_roster_sort = OptionButton.new()
	ui_roster_sort.add_item("RARIDADE  /  MAIOR PRIMEIRO", 0)
	ui_roster_sort.add_item("NOME  /  A–Z", 1)
	ui_roster_sort.add_item("ENERGIA  /  MAIOR PRIMEIRO", 2)
	ui_roster_sort.add_item("RECÉM-OBTIDOS  /  NOVOS PRIMEIRO", 3)
	ui_roster_sort.select(storage_sort)
	ui_roster_sort.custom_minimum_size = Vector2(260, 28)
	ui_roster_sort.add_theme_stylebox_override("normal", _cyber_button_style(Color("#10243a"), Color("#4ce7f2")))
	ui_roster_sort.item_selected.connect(_set_storage_sort)
	sort_row.add_child(ui_roster_sort)
	ui_roster_search = LineEdit.new()
	ui_roster_search.placeholder_text = "BUSCAR BOMBER..."
	ui_roster_search.custom_minimum_size = Vector2(190, 28)
	ui_roster_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ui_roster_search.add_theme_font_size_override("font_size", 10)
	ui_roster_search.add_theme_stylebox_override("normal", _cyber_button_style(Color("#101b2b"), Color("#526c89")))
	ui_roster_search.text_changed.connect(func(_text: String) -> void:
		storage_page = 0
		_build_roster_grid()
	)
	sort_row.add_child(ui_roster_search)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 330)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ui_inventory_view.add_child(scroll)
	ui_roster_grid = GridContainer.new()
	ui_roster_grid.columns = 4
	ui_roster_grid.add_theme_constant_override("h_separation", 8)
	ui_roster_grid.add_theme_constant_override("v_separation", 8)
	ui_roster_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(ui_roster_grid)
	ui_roster_status = Label.new()
	ui_roster_status.add_theme_color_override("font_color", Color("#f1ce74"))
	ui_roster_status.add_theme_font_size_override("font_size", 10)
	layout.add_child(ui_roster_status)
	_build_roster_grid()
	_set_roster_filter(-1)
	_set_roster_tab(0)


func _change_storage_page(amount: int) -> void:
	storage_page = maxi(0, storage_page + amount)
	_build_roster_grid()


func _make_roster_tab_button(label_text: String, selected: bool) -> Button:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size.y = 30
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 10)
	button.add_theme_color_override("font_color", Color("#eafaff"))
	button.add_theme_stylebox_override("normal", _cyber_button_style(Color("#16374b") if selected else Color("#101b2b"), Color("#55e8f2") if selected else Color("#475b76")))
	button.add_theme_stylebox_override("hover", _cyber_button_style(Color("#1b4057"), Color("#8af5ff")))
	return button


func _set_roster_tab(tab_index: int) -> void:
	roster_tab = tab_index
	ui_team_view.visible = tab_index == 0
	ui_inventory_view.visible = tab_index == 1
	ui_team_tab_button.add_theme_stylebox_override("normal", _cyber_button_style(Color("#16374b") if tab_index == 0 else Color("#101b2b"), Color("#55e8f2") if tab_index == 0 else Color("#475b76")))
	ui_inventory_tab_button.add_theme_stylebox_override("normal", _cyber_button_style(Color("#16374b") if tab_index == 1 else Color("#101b2b"), Color("#55e8f2") if tab_index == 1 else Color("#475b76")))
	if tab_index == 1:
		_build_roster_grid()


func _set_storage_sort(sort_index: int) -> void:
	storage_sort = sort_index
	storage_page = 0
	_build_roster_grid()


func _build_team_lane(parent: VBoxContainer, section_name: String, active: bool) -> void:
	var title := Label.new()
	title.text = section_name + "  /  MÁXIMO 10"
	title.add_theme_font_size_override("font_size", 12)
	title.add_theme_color_override("font_color", Color("#7de9f3") if active else Color("#ffc66e"))
	parent.add_child(title)
	var row := GridContainer.new()
	row.columns = 5
	row.add_theme_constant_override("h_separation", 5)
	row.add_theme_constant_override("v_separation", 6)
	parent.add_child(row)
	if active:
		ui_active_lane = row
	else:
		ui_reserve_lane = row


func _make_filter_button(label_text: String, rarity: int, accent: Color) -> Button:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(0, 26)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 9)
	button.add_theme_color_override("font_color", Color("#eafaff"))
	button.add_theme_stylebox_override("normal", _cyber_button_style(Color("#12243a"), accent.darkened(0.35)))
	button.add_theme_stylebox_override("hover", _cyber_button_style(Color("#1c3a55"), accent))
	button.pressed.connect(_set_roster_filter.bind(rarity))
	return button


func _toggle_roster_panel() -> void:
	if ui_roster_panel == null:
		return
	ui_roster_panel.visible = not ui_roster_panel.visible
	var roster_layer: CanvasLayer = ui_roster_panel.get_parent() as CanvasLayer
	if roster_layer != null and roster_layer.get_child_count() > 0:
		roster_layer.get_child(0).visible = ui_roster_panel.visible
	if ui_roster_panel.visible:
		_build_roster_grid()
	_update_roster_summary()


func _open_inventory_panel() -> void:
	if ui_roster_panel == null:
		return
	ui_roster_panel.visible = true
	var roster_layer := ui_roster_panel.get_parent() as CanvasLayer
	if roster_layer != null and roster_layer.get_child_count() > 0:
		roster_layer.get_child(0).visible = true
	_set_roster_tab(1)
	_build_roster_grid()


func _set_roster_filter(rarity: int) -> void:
	roster_filter = rarity
	storage_page = 0
	for i in range(ui_roster_filters.size()):
		var color := Color("#4ce7f2") if i == 0 else Color(RARITY_COLORS[i - 1])
		var selected := rarity == -1 if i == 0 else rarity == i - 1
		ui_roster_filters[i].add_theme_stylebox_override("normal", _cyber_button_style(Color("#183b51") if selected else Color("#101b2b"), color if selected else color.darkened(0.4)))
	_build_roster_grid()


func _build_roster_grid() -> void:
	if ui_roster_grid == null:
		return
	for child in ui_roster_grid.get_children():
		ui_roster_grid.remove_child(child)
		child.queue_free()
	ui_roster_energy.clear()
	var stored_cards: Array[int] = []
	var search_text := ""
	if ui_roster_search != null:
		search_text = ui_roster_search.text.strip_edges().to_lower()
	for card_index in range(cards.size()):
		var card: Dictionary = cards[card_index]
		if team.has(card_index) or reserve_team.has(card_index):
			continue
		if roster_filter >= 0 and int(card.rarity) != roster_filter:
			continue
		if not search_text.is_empty() and not str(BOMBERS[card.character].name).to_lower().contains(search_text):
			continue
		stored_cards.append(card_index)
	stored_cards.sort_custom(func(a: int, b: int) -> bool:
		var card_a: Dictionary = cards[a]
		var card_b: Dictionary = cards[b]
		if storage_sort == 1:
			return str(BOMBERS[card_a.character].name).nocasecmp_to(str(BOMBERS[card_b.character].name)) < 0
		if storage_sort == 2:
			if not is_equal_approx(float(card_a.stamina), float(card_b.stamina)):
				return float(card_a.stamina) > float(card_b.stamina)
		if storage_sort == 3:
			return a > b
		return int(card_a.rarity) > int(card_b.rarity)
	)
	var page_count := maxi(1, ceili(float(stored_cards.size()) / float(STORAGE_PAGE_SIZE)))
	storage_page = clampi(storage_page, 0, page_count - 1)
	if ui_roster_page_label != null:
		ui_roster_page_label.text = "%d / %d  ·  %d cartas" % [storage_page + 1, page_count, stored_cards.size()]
		ui_roster_prev.disabled = storage_page <= 0
		ui_roster_next.disabled = storage_page >= page_count - 1
	var first_index := storage_page * STORAGE_PAGE_SIZE
	var last_index := mini(first_index + STORAGE_PAGE_SIZE, stored_cards.size())
	for visible_index in range(first_index, last_index):
		ui_roster_grid.add_child(_make_roster_card(stored_cards[visible_index]))
	_build_team_rows()
	_update_roster_summary()
	if ui_roster_grid.get_child_count() == 0:
		var empty := Label.new()
		empty.text = "Nenhum Bomber armazenado com este filtro."
		empty.add_theme_color_override("font_color", Color("#95a9bf"))
		ui_roster_grid.add_child(empty)


func _build_team_rows() -> void:
	if ui_active_lane == null or ui_reserve_lane == null:
		return
	ui_team_energy.clear()
	for row in [ui_active_lane, ui_reserve_lane]:
		for child in row.get_children():
			row.remove_child(child)
			child.queue_free()
	for slot in range(MAX_TEAM):
		ui_active_lane.add_child(_make_team_slot(team[slot] if slot < team.size() else -1, true))
		ui_reserve_lane.add_child(_make_team_slot(reserve_team[slot] if slot < reserve_team.size() else -1, false))


func _make_team_slot(card_index: int, active: bool) -> Control:
	var slot := PanelContainer.new()
	slot.custom_minimum_size = Vector2(168, 64)
	var accent := Color("#49dce9") if active else Color("#ffc66e")
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#102236") if card_index >= 0 else Color("#0b1726")
	style.border_color = accent.darkened(0.18) if card_index >= 0 else Color("#34445b")
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	slot.add_theme_stylebox_override("panel", style)
	var content := HBoxContainer.new()
	content.add_theme_constant_override("separation", 3)
	slot.add_child(content)
	var portrait := TextureRect.new()
	portrait.custom_minimum_size = Vector2(27, 44)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	content.add_child(portrait)
	var identity := VBoxContainer.new()
	identity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(identity)
	var name_label := Label.new()
	name_label.add_theme_font_size_override("font_size", 10)
	name_label.clip_text = true
	var detail := Label.new()
	detail.add_theme_font_size_override("font_size", 8)
	if card_index >= 0:
		slot.set_meta("card_index", card_index)
		var card: Dictionary = cards[card_index]
		portrait.texture = sprite_frames[card.character][0]
		var short_name := str(BOMBERS[card.character].name)
		if short_name.length() > 10:
			short_name = short_name.substr(0, 9) + "…"
		name_label.text = short_name
		name_label.add_theme_color_override("font_color", Color("#ffffff"))
		detail.text = "%s · %.1f/1" % [RARITIES[card.rarity].to_upper(), float(card.stamina)]
		detail.add_theme_color_override("font_color", Color(RARITY_COLORS[card.rarity]))
		detail.clip_text = true
	else:
		portrait.visible = false
		name_label.text = "SLOT VAZIO"
		detail.text = "DISPONÍVEL"
		detail.add_theme_color_override("font_color", Color("#60758b"))
	identity.add_child(name_label)
	identity.add_child(detail)
	if card_index >= 0:
		var energy_bar := ProgressBar.new()
		energy_bar.min_value = 0
		energy_bar.max_value = BASE_STAMINA
		energy_bar.value = float(cards[card_index].stamina)
		energy_bar.show_percentage = false
		energy_bar.custom_minimum_size.y = 7
		identity.add_child(energy_bar)
		ui_team_energy[card_index] = {"bar": energy_bar, "detail": detail}
	if card_index >= 0:
		var action := Button.new()
		action.text = "RESERVA" if active else "BATALHAR"
		action.tooltip_text = "Mover para reserva" if active else "Promover para batalhar"
		action.custom_minimum_size = Vector2(49, 34)
		action.add_theme_font_size_override("font_size", 7)
		action.add_theme_color_override("font_color", accent)
		action.add_theme_stylebox_override("normal", _cyber_button_style(Color("#182236"), accent))
		action.pressed.connect(_assign_card.bind(card_index, false if active else true))
		content.add_child(action)
	return slot


func _make_roster_card(card_index: int) -> Control:
	var card: Dictionary = cards[card_index]
	var bomber: Dictionary = BOMBERS[card.character]
	var rarity_color := Color(RARITY_COLORS[card.rarity])
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(212, 340)
	panel.clip_contents = true
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color("#091522").lerp(rarity_color, 0.14)
	card_style.border_color = rarity_color
	card_style.set_border_width_all(2)
	card_style.set_corner_radius_all(7)
	card_style.shadow_color = Color(rarity_color.r, rarity_color.g, rarity_color.b, 0.2)
	card_style.shadow_size = 3
	panel.add_theme_stylebox_override("panel", card_style)
	var card_surface := Control.new()
	panel.add_child(card_surface)
	var card_click := Button.new()
	card_click.flat = true
	card_click.focus_mode = Control.FOCUS_NONE
	card_click.tooltip_text = "Clique na carta para ampliar"
	card_click.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card_click.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	card_click.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	card_click.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	card_click.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	card_click.pressed.connect(_show_card_details.bind(card_index))
	card_surface.add_child(card_click)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 21)
	card_surface.add_child(margin)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 2)
	margin.add_child(layout)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 3)
	layout.add_child(top)
	var id_label := Label.new()
	id_label.text = "BOMB PIXEL  ·  #%03d" % (card_index + 1)
	id_label.add_theme_font_size_override("font_size", 8)
	id_label.add_theme_color_override("font_color", Color("#c2d2e0"))
	id_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(id_label)
	var rarity_label := Label.new()
	rarity_label.text = str(RARITIES[card.rarity]).to_upper()
	rarity_label.add_theme_font_size_override("font_size", 8)
	rarity_label.add_theme_color_override("font_color", rarity_color)
	top.add_child(rarity_label)
	var inspect_button := Button.new()
	inspect_button.text = "ⓘ"
	inspect_button.tooltip_text = "Ver detalhes completos desta carta"
	inspect_button.custom_minimum_size = Vector2(20, 18)
	inspect_button.add_theme_font_size_override("font_size", 10)
	inspect_button.add_theme_stylebox_override("normal", _cyber_button_style(Color("#101b2b"), rarity_color))
	inspect_button.pressed.connect(_show_card_details.bind(card_index))
	top.add_child(inspect_button)
	var status_label := Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 8)
	if team.has(card_index):
		status_label.text = "● BATALHANDO"
		status_label.add_theme_color_override("font_color", Color("#57e6ef"))
	elif reserve_team.has(card_index):
		status_label.text = "◌ RESERVA"
		status_label.add_theme_color_override("font_color", Color("#ffc66e"))
	else:
		status_label.text = "◆ COLEÇÃO  ·  CLIQUE P/ VER"
		status_label.add_theme_color_override("font_color", Color("#9cb1c8"))
	layout.add_child(status_label)
	var art_frame := PanelContainer.new()
	art_frame.custom_minimum_size = Vector2(0, 91)
	art_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var art_style := StyleBoxFlat.new()
	art_style.bg_color = Color("#07101c").lerp(rarity_color, 0.25)
	art_style.border_color = rarity_color.darkened(0.2)
	art_style.set_border_width_all(1)
	art_style.set_corner_radius_all(3)
	art_frame.add_theme_stylebox_override("panel", art_style)
	layout.add_child(art_frame)
	var art_center := CenterContainer.new()
	art_frame.add_child(art_center)
	var portrait := TextureRect.new()
	portrait.texture = sprite_frames[card.character][0]
	portrait.custom_minimum_size = Vector2(66, 82)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art_center.add_child(portrait)
	var name_label := Label.new()
	name_label.text = str(bomber.name).to_upper()
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.clip_text = true
	name_label.add_theme_font_size_override("font_size", 10)
	name_label.add_theme_color_override("font_color", Color("#ffffff"))
	layout.add_child(name_label)
	var star_label := Label.new()
	star_label.text = _rarity_stars(int(card.rarity))
	star_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	star_label.add_theme_font_size_override("font_size", 10)
	star_label.add_theme_color_override("font_color", rarity_color)
	layout.add_child(star_label)
	var skill_box := PanelContainer.new()
	var skill_style := StyleBoxFlat.new()
	skill_style.bg_color = Color("#0b1522").lerp(rarity_color, 0.14)
	skill_style.border_color = rarity_color.darkened(0.25)
	skill_style.set_border_width_all(1)
	skill_style.set_corner_radius_all(3)
	skill_box.add_theme_stylebox_override("panel", skill_style)
	layout.add_child(skill_box)
	var skill_layout := VBoxContainer.new()
	skill_layout.add_theme_constant_override("separation", 0)
	skill_box.add_child(skill_layout)
	var skill_title := Label.new()
	skill_title.text = "✦ %s" % str(card.skill_name).to_upper()
	skill_title.clip_text = true
	skill_title.add_theme_font_size_override("font_size", 8)
	skill_title.add_theme_color_override("font_color", rarity_color)
	skill_layout.add_child(skill_title)
	var skill_description := Label.new()
	skill_description.text = str(card.skill_description)
	skill_description.add_theme_font_size_override("font_size", 7)
	skill_description.add_theme_color_override("font_color", Color("#d8e8f2"))
	skill_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	skill_description.max_lines_visible = 2
	skill_layout.add_child(skill_description)
	_add_card_stat(layout, "VEL", float(card.stats.speed), 10.0, "%.0f/10" % card.stats.speed, rarity_color)
	_add_card_stat(layout, "DANO", float(card.stats.damage), 10.0, "%.0f/10" % card.stats.damage, rarity_color)
	_add_card_stat(layout, "ALCANCE", float(card.stats.range), 10.0, "%.0f/10" % card.stats.range, rarity_color)
	_add_card_stat(layout, "BOMBAS", float(card.bombs), 3.0, "%d/3" % int(card.bombs), rarity_color)
	_add_card_stat(layout, "STAMINA", float(card.stats.stamina), 10.0, "%d/10" % int(card.stats.stamina), Color("#68eab1"))
	var stamina_row := _add_card_stat(layout, "ENERGIA", float(card.stamina), BASE_STAMINA, "%.2f/1" % float(card.stamina), Color("#68eab1"))
	ui_roster_energy[card_index] = {"bar": stamina_row}
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 3)
	layout.add_child(actions)
	var active_button := Button.new()
	active_button.text = "BATALHAR"
	active_button.custom_minimum_size.y = 22
	active_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	active_button.add_theme_font_size_override("font_size", 8)
	active_button.add_theme_stylebox_override("normal", _cyber_button_style(Color("#103441"), Color("#51e9f4")))
	active_button.pressed.connect(_assign_card.bind(card_index, true))
	actions.add_child(active_button)
	var reserve_button := Button.new()
	reserve_button.text = "RESERVA"
	reserve_button.custom_minimum_size.y = 22
	reserve_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reserve_button.add_theme_font_size_override("font_size", 8)
	reserve_button.add_theme_stylebox_override("normal", _cyber_button_style(Color("#362b1b"), Color("#ffc66e")))
	reserve_button.pressed.connect(_assign_card.bind(card_index, false))
	actions.add_child(reserve_button)
	_set_card_content_click_through(margin)
	return panel


func _set_card_content_click_through(control: Control) -> void:
	if control is Button:
		return
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in control.get_children():
		if child is Control:
			_set_card_content_click_through(child)


func _show_card_details(card_index: int) -> void:
	if card_index < 0 or card_index >= cards.size():
		return
	var card: Dictionary = cards[card_index]
	var bomber: Dictionary = BOMBERS[card.character]
	var placement := "BATALHANDO" if team.has(card_index) else ("RESERVA" if reserve_team.has(card_index) else "COLEÇÃO")
	if ui_card_preview_window != null and is_instance_valid(ui_card_preview_window):
		ui_card_preview_window.queue_free()
	var preview_window := Window.new()
	ui_card_preview_window = preview_window
	preview_window.title = "%s  ·  %s" % [str(bomber.name).to_upper(), RARITIES[card.rarity].to_upper()]
	preview_window.size = Vector2i(400, 560)
	preview_window.min_size = Vector2i(400, 560)
	preview_window.unresizable = true
	add_child(preview_window)
	preview_window.close_requested.connect(func() -> void: preview_window.queue_free())
	var preview := PanelContainer.new()
	preview.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var preview_style := StyleBoxFlat.new()
	preview_style.bg_color = Color("#091522").lerp(Color(RARITY_COLORS[card.rarity]), 0.18)
	preview_style.border_color = Color(RARITY_COLORS[card.rarity])
	preview_style.set_border_width_all(3)
	preview_style.set_corner_radius_all(10)
	preview_style.shadow_color = Color(Color(RARITY_COLORS[card.rarity]).r, Color(RARITY_COLORS[card.rarity]).g, Color(RARITY_COLORS[card.rarity]).b, 0.3)
	preview_style.shadow_size = 7
	preview.add_theme_stylebox_override("panel", preview_style)
	preview_window.add_child(preview)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	preview.add_child(margin)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 5)
	margin.add_child(layout)
	var status := Label.new()
	status.text = "%s  ·  CARTA #%03d" % [placement, card_index + 1]
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_color_override("font_color", Color("#a9c3d8"))
	status.add_theme_font_size_override("font_size", 10)
	layout.add_child(status)
	var art := PanelContainer.new()
	art.custom_minimum_size = Vector2(0, 175)
	var art_style := StyleBoxFlat.new()
	art_style.bg_color = Color("#07101c").lerp(Color(RARITY_COLORS[card.rarity]), 0.28)
	art_style.border_color = Color(RARITY_COLORS[card.rarity])
	art_style.set_border_width_all(2)
	art_style.set_corner_radius_all(6)
	art.add_theme_stylebox_override("panel", art_style)
	layout.add_child(art)
	var art_center := CenterContainer.new()
	art.add_child(art_center)
	var portrait := TextureRect.new()
	portrait.texture = sprite_frames[card.character][0]
	portrait.custom_minimum_size = Vector2(135, 160)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art_center.add_child(portrait)
	var name_label := Label.new()
	name_label.text = str(bomber.name).to_upper()
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_color_override("font_color", Color("#ffffff"))
	name_label.add_theme_font_size_override("font_size", 16)
	layout.add_child(name_label)
	var rarity_label := Label.new()
	rarity_label.text = "%s   %s" % [RARITIES[card.rarity].to_upper(), _rarity_stars(int(card.rarity))]
	rarity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rarity_label.add_theme_color_override("font_color", Color(RARITY_COLORS[card.rarity]))
	rarity_label.add_theme_font_size_override("font_size", 12)
	layout.add_child(rarity_label)
	var skill_label := Label.new()
	skill_label.text = "✦ %s\n%s" % [str(card.skill_name).to_upper(), str(card.skill_description)]
	skill_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	skill_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	skill_label.add_theme_color_override("font_color", Color("#d9e8f4"))
	skill_label.add_theme_font_size_override("font_size", 10)
	layout.add_child(skill_label)
	var rarity_color := Color(RARITY_COLORS[card.rarity])
	_add_card_stat(layout, "VELOCIDADE", float(card.stats.speed), 10.0, "%d/10" % int(card.stats.speed), rarity_color)
	_add_card_stat(layout, "DANO", float(card.stats.damage), 10.0, "%d/10" % int(card.stats.damage), rarity_color)
	_add_card_stat(layout, "ALCANCE", float(card.stats.range), 10.0, "%d/10" % int(card.stats.range), rarity_color)
	_add_card_stat(layout, "BOMBAS", float(card.bombs), 3.0, "%d/3" % int(card.bombs), rarity_color)
	_add_card_stat(layout, "STAMINA", float(card.stats.stamina), 10.0, "%d/10" % int(card.stats.stamina), Color("#68eab1"))
	_add_card_stat(layout, "ENERGIA", float(card.stamina), BASE_STAMINA, "%.2f/1" % float(card.stamina), Color("#68eab1"))
	var close_button := Button.new()
	close_button.text = "FECHAR CARTA"
	close_button.custom_minimum_size.y = 30
	close_button.add_theme_stylebox_override("normal", _cyber_button_style(Color("#13243b"), rarity_color))
	close_button.pressed.connect(func() -> void: preview_window.hide())
	layout.add_child(close_button)
	preview_window.popup_centered(Vector2i(400, 560))


func _add_card_stat(parent: VBoxContainer, label_text: String, amount: float, maximum: float, value_text: String, accent: Color) -> ProgressBar:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	parent.add_child(row)
	var title := Label.new()
	title.text = label_text
	title.custom_minimum_size.x = 64
	title.add_theme_font_size_override("font_size", 7)
	title.add_theme_color_override("font_color", Color("#d4e2ed"))
	row.add_child(title)
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = maximum
	bar.value = amount
	bar.show_percentage = false
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.custom_minimum_size.y = 7
	var fill := StyleBoxFlat.new()
	fill.bg_color = accent
	bar.add_theme_stylebox_override("fill", fill)
	var track := StyleBoxFlat.new()
	track.bg_color = Color("#1a2937")
	bar.add_theme_stylebox_override("background", track)
	row.add_child(bar)
	var value := Label.new()
	value.text = value_text
	value.custom_minimum_size.x = 34
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value.add_theme_font_size_override("font_size", 7)
	value.add_theme_color_override("font_color", accent)
	row.add_child(value)
	bar.set_meta("value_label", value)
	return bar


func _assign_card(card_index: int, as_titular: bool) -> void:
	if as_titular:
		if team.has(card_index):
			ui_roster_status.text = "Esse Bomber já está entre os titulares."
			return
		if team.size() >= MAX_TEAM:
			ui_roster_status.text = "Titulares cheios. Mova alguém para a reserva primeiro."
			return
		reserve_team.erase(card_index)
		team.append(card_index)
		_add_unit_state(card_index, team.size() - 1)
		ui_roster_status.text = "%s entrou como titular." % BOMBERS[cards[card_index].character].name
	else:
		if reserve_team.has(card_index):
			ui_roster_status.text = "Esse Bomber já está na reserva."
			return
		if reserve_team.size() >= MAX_TEAM:
			ui_roster_status.text = "Reservas cheias. Libere uma vaga primeiro."
			return
		var active_position := team.find(card_index)
		if active_position >= 0:
			if team.size() <= 1:
				ui_roster_status.text = "Mantenha ao menos um titular na arena."
				return
			team.remove_at(active_position)
			units.remove_at(active_position)
			reserve_team.append(card_index)
			ui_roster_status.text = "%s foi descansar na reserva." % BOMBERS[cards[card_index].character].name
		else:
			reserve_team.append(card_index)
			ui_roster_status.text = "%s entrou na reserva." % BOMBERS[cards[card_index].character].name
	_build_roster_grid()
	_update_ui()
	queue_redraw()


func _update_roster_summary() -> void:
	if ui_roster_summary == null:
		return
	var lanes_mismatch := false
	for lane_data in [[ui_active_lane, team], [ui_reserve_lane, reserve_team]]:
		var lane: GridContainer = lane_data[0]
		var roster: Array = lane_data[1]
		if lane == null or lane.get_child_count() != MAX_TEAM:
			lanes_mismatch = true
			break
		for slot_index in range(MAX_TEAM):
			var slot: Control = lane.get_child(slot_index)
			var expected: int = int(roster[slot_index]) if slot_index < roster.size() else -1
			var actual := int(slot.get_meta("card_index")) if slot.has_meta("card_index") else -1
			if actual != expected:
				lanes_mismatch = true
				break
	if lanes_mismatch:
		_build_team_rows()
	var stored := cards.size() - team.size() - reserve_team.size()
	ui_roster_summary.text = "BATALHANDO  %02d/10     RESERVAS  %02d/10     ARMAZENADOS  %03d/100" % [team.size(), reserve_team.size(), stored]
	for row in [ui_active_lane, ui_reserve_lane]:
		if row == null:
			continue
		for slot in row.get_children():
			if slot.has_meta("card_index"):
				var card_index: int = slot.get_meta("card_index")
				var card: Dictionary = cards[card_index]
				var detail: Label = slot.get_child(0).get_child(1).get_child(1)
				detail.text = "%s · %.1f/1" % [RARITIES[card.rarity].to_upper(), float(card.stamina)]
				var team_energy: Dictionary = ui_team_energy[card_index]
				var meter: ProgressBar = team_energy["bar"]
				meter.value = float(card.stamina)
	for card_index in ui_roster_energy:
		var entry: Dictionary = ui_roster_energy[card_index]
		var stamina := float(cards[card_index].stamina)
		var energy_bar: ProgressBar = entry["bar"]
		energy_bar.value = stamina
		if energy_bar.has_meta("value_label"):
			var stamina_label: Label = energy_bar.get_meta("value_label")
			stamina_label.text = "%.2f/1" % stamina


func _add_pack_button(container: HBoxContainer, label_text: String, price: int, amount: int, color: Color) -> void:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(0, 55)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_stylebox_override("normal", _button_style(color))
	button.add_theme_stylebox_override("hover", _button_style(color.lightened(0.18)))
	button.pressed.connect(func() -> void: _open_pack(amount, price))
	container.add_child(button)


func _add_pack_product(container: HBoxContainer, product_name: String, quantity_text: String, price: int, amount: int, accent: Color, character_id: int) -> void:
	var product := PanelContainer.new()
	product.custom_minimum_size = Vector2(0, 182)
	product.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var product_style := StyleBoxFlat.new()
	product_style.bg_color = Color("#0b1b2c").lerp(accent, 0.10)
	product_style.border_color = accent
	product_style.set_border_width_all(2)
	product_style.set_corner_radius_all(8)
	product_style.shadow_color = Color(accent.r, accent.g, accent.b, 0.25)
	product_style.shadow_size = 5
	product.add_theme_stylebox_override("panel", product_style)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 3)
	product.add_child(layout)
	var title := Label.new()
	title.text = product_name
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 11)
	title.add_theme_color_override("font_color", accent)
	layout.add_child(title)
	var art_frame := PanelContainer.new()
	art_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var art_style := StyleBoxFlat.new()
	art_style.bg_color = Color("#15283a")
	art_style.border_color = accent.darkened(0.25)
	art_style.set_border_width_all(1)
	art_frame.add_theme_stylebox_override("panel", art_style)
	layout.add_child(art_frame)
	var art := TextureRect.new()
	art.texture = sprite_frames[character_id][0]
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art_frame.add_child(art)
	var caption := Label.new()
	caption.text = "%s  ·  CONTEÚDO SURPRESA" % quantity_text
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size", 9)
	caption.add_theme_color_override("font_color", Color("#d7e8f3"))
	layout.add_child(caption)
	var open_button := Button.new()
	open_button.text = "ABRIR  ·  %d MOEDAS" % price
	open_button.custom_minimum_size.y = 30
	open_button.add_theme_font_size_override("font_size", 9)
	open_button.add_theme_color_override("font_color", Color("#f1fbff"))
	open_button.add_theme_stylebox_override("normal", _cyber_button_style(Color("#12243a"), accent))
	open_button.add_theme_stylebox_override("hover", _cyber_button_style(Color("#1c3850"), accent.lightened(0.2)))
	open_button.pressed.connect(func() -> void: _open_pack(amount, price))
	layout.add_child(open_button)
	container.add_child(product)


func _button_style(color: Color) -> StyleBoxFlat:
	var result := StyleBoxFlat.new()
	result.bg_color = color
	result.border_color = Color("#101820")
	result.set_border_width_all(2)
	result.set_corner_radius_all(7)
	result.content_margin_left = 8
	result.content_margin_right = 8
	result.content_margin_top = 5
	result.content_margin_bottom = 5
	return result


func _cyber_button_style(background: Color, accent: Color) -> StyleBoxFlat:
	var result := StyleBoxFlat.new()
	result.bg_color = background
	result.border_color = accent
	result.set_border_width_all(2)
	result.set_corner_radius_all(6)
	result.shadow_color = Color(accent.r, accent.g, accent.b, 0.28)
	result.shadow_size = 4
	result.content_margin_left = 5
	result.content_margin_right = 5
	result.content_margin_top = 3
	result.content_margin_bottom = 3
	return result


func _rarity_stars(rarity: int) -> String:
	var stars := ""
	for _star in range(clampi(rarity + 1, 1, 7)):
		stars += "★"
	return stars


func _make_shop_icon() -> Texture2D:
	var icon := Image.create(24, 24, false, Image.FORMAT_RGBA8)
	icon.fill(Color(0, 0, 0, 0))
	for y in range(8, 22):
		for x in range(4, 21):
			icon.set_pixel(x, y, Color("#e9f2ec"))
	for y in range(4, 9):
		for x in range(3, 22):
			var stripe := Color("#dc5c4b") if int(x / 4) % 2 == 0 else Color("#fff0b0")
			icon.set_pixel(x, y, stripe)
	for y in range(9, 12):
		for x in range(4, 21):
			icon.set_pixel(x, y, Color("#26364a"))
	for y in range(14, 21):
		for x in range(7, 12):
			icon.set_pixel(x, y, Color("#54bfc0"))
	for y in range(14, 22):
		for x in range(15, 19):
			icon.set_pixel(x, y, Color("#28344a"))
	return ImageTexture.create_from_image(icon)


func _make_bomber_icon() -> Texture2D:
	var icon := Image.create(20, 20, false, Image.FORMAT_RGBA8)
	icon.fill(Color(0, 0, 0, 0))
	for y in range(3, 17):
		for x in range(3, 17):
			icon.set_pixel(x, y, Color("#45dce9"))
	for y in range(5, 15):
		for x in range(5, 15):
			icon.set_pixel(x, y, Color("#12273a"))
	for x in [7, 12]:
		for y in range(8, 11):
			icon.set_pixel(x, y, Color("#b8fbff"))
	for x in range(8, 12):
		icon.set_pixel(x, 13, Color("#b8fbff"))
	for x in range(1, 5):
		icon.set_pixel(x, 18, Color("#45dce9"))
		icon.set_pixel(15 + x, 18, Color("#45dce9"))
	return ImageTexture.create_from_image(icon)


func _open_pack(amount: int, price: int) -> void:
	if cards.size() + amount > MAX_COLLECTION:
		status_text = "Coleção cheia (100/100). Libere espaço para comprar mais cartas."
		_update_ui()
		return
	if coins < price:
		status_text = "Moedas insuficientes. Quebre caixas para ganhar moedas!"
		_update_ui()
		return
	coins -= price
	var skill_bag: Array[int] = []
	for skill_index in range(SKILLS.size()):
		skill_bag.append(skill_index)
	skill_bag.shuffle()
	for i in range(amount):
		var character_id := _roll_character()
		if skill_bag.is_empty():
			for skill_index in range(SKILLS.size()):
				skill_bag.append(skill_index)
			skill_bag.shuffle()
		var skill_id: int = skill_bag.pop_back()
		var card := _create_card_instance(character_id, skill_id)
		cards.append(card)
		inventory[character_id] += 1
	status_text = "Pacote aberto! %d %s adicionada%s ao inventário." % [amount, "carta" if amount == 1 else "cartas", "" if amount == 1 else "s"]
	ui_roster_status.text = "%d %s nova%s guardada%s. Escolha BATALHAR ou RESERVA nas cartas." % [amount, "carta" if amount == 1 else "cartas", "" if amount == 1 else "s", "" if amount == 1 else "s"]
	storage_page = 0
	storage_sort = 3
	ui_roster_sort.select(storage_sort)
	if ui_roster_search != null:
		ui_roster_search.clear()
	_set_roster_filter(-1)
	ui_shop_shade.visible = false
	ui_shop_panel.visible = false
	_update_ui()
	queue_redraw()
	_open_inventory_panel()


func _roll_character() -> int:
	var roll := randf() * 100.0
	var accumulated := 0.0
	var rarity := 0
	for i in range(ODDS.size()):
		accumulated += ODDS[i]
		if roll < accumulated:
			rarity = i
			break
	var choices: Array[int] = []
	for i in range(BOMBERS.size()):
		if int(BOMBERS[i].rarity) == rarity:
			choices.append(i)
	return choices[randi_range(0, choices.size() - 1)]


func _update_ui() -> void:
	if ui_coins == null:
		return
	ui_coins.text = "MOEDAS: %d     COLEÇÃO: %d / %d" % [coins, cards.size(), MAX_COLLECTION]
	ui_team_button.text = "BOMBERS  ≡\nABRIR PAINEL [%d/10]" % team.size()
	var unique_count := 0
	var card_count := 0
	for count in inventory:
		card_count += count
		if count > 0:
			unique_count += 1
	ui_collection.text = "Coleção: %d / %d personagens únicos · %d cartas" % [unique_count, BOMBERS.size(), card_count]
	ui_status.text = status_text
	_update_roster_summary()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color("#14172a"))
	draw_rect(Rect2(7, 5, 946, 530), Color("#263957"), false, 2)
	draw_rect(Rect2(12, 10, 936, 520), Color("#44d8e8"), false, 2)
	for corner in [Vector2(20, 18), Vector2(922, 18), Vector2(20, 514), Vector2(922, 514)]:
		draw_rect(Rect2(corner, Vector2(18, 3)), Color("#57f1f1"))
		draw_rect(Rect2(corner, Vector2(3, 18)), Color("#57f1f1"))
	draw_rect(Rect2(44, 62, 872, 416), Color("#1a2b42"))
	draw_rect(Rect2(44, 62, 872, 416), Color("#396583"), false, 2)
	draw_rect(Rect2(ORIGIN - Vector2(4, 4), Vector2(COLS * TILE + 8, ROWS * TILE + 8)), Color("#111623"))
	for y in range(ROWS):
		for x in range(COLS):
			var rect := Rect2(ORIGIN + Vector2(x, y) * TILE, Vector2(TILE, TILE))
			_draw_tile(rect, board[y][x], x, y)
	for bomb in bombs:
		_draw_bomb(bomb.cell)
	for blast in blasts:
		for cell in blast.cells:
			_draw_blast(cell)
	for i in range(units.size()):
		_draw_unit(i)
	_draw_topbar()
	_draw_bottom_bar()


func _draw_topbar() -> void:
	draw_rect(Rect2(0, 0, 960, 58), Color("#101d31"))
	draw_rect(Rect2(0, 55, 960, 3), Color("#4ee5ee"))
	draw_string(font, Vector2(22, 37), "BOMB PIXEL", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("#79f3f5"))
	draw_string(font, Vector2(348, 35), "◷  TEMPO %02d:%02d" % [int(run_time / 60.0), int(run_time) % 60], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#d7ebff"))


func _draw_bottom_bar() -> void:
	draw_rect(Rect2(22, 489, 916, 36), Color("#10223a"))
	draw_rect(Rect2(22, 489, 916, 36), Color("#39c9da"), false, 2)
	draw_string(font, Vector2(37, 513), "◉  MODO AUTOMÁTICO  ·  titulares em campo, reservas recuperando energia", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#70eff2"))
	draw_string(font, Vector2(782, 513), "CAIXAS  %d" % crates_broken, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#f4c773"))


func _draw_tile(rect: Rect2, kind: int, x: int, y: int) -> void:
	var base := Color("#278b2f") if (x + y) % 2 == 0 else Color("#24832d")
	draw_rect(rect, base)
	for grass_index in range(3):
		var gx := posmod(x * 9 + y * 5 + grass_index * 13, 29) + 3
		var gy := posmod(y * 11 + x * 3 + grass_index * 7, 28) + 3
		draw_rect(Rect2(rect.position + Vector2(gx, gy), Vector2(2, 4)), Color("#3ea43a", 0.75))
	if kind == WALL:
		draw_rect(rect.grow(-1), Color("#11151b"))
		draw_rect(Rect2(rect.position + Vector2(3, 3), Vector2(30, 29)), Color("#aeb4b2"))
		draw_rect(Rect2(rect.position + Vector2(5, 5), Vector2(26, 3)), Color("#f0f1eb"))
		draw_rect(Rect2(rect.position + Vector2(5, 17), Vector2(26, 3)), Color("#7c8588"))
		draw_rect(Rect2(rect.position + Vector2(5, 29), Vector2(26, 2)), Color("#666e72"))
	elif kind == CRATE:
		draw_rect(rect.grow(-1), Color("#352017"))
		draw_rect(Rect2(rect.position + Vector2(3, 3), Vector2(30, 29)), Color("#a85832"))
		draw_rect(Rect2(rect.position + Vector2(6, 6), Vector2(24, 4)), Color("#df9555"))
		draw_rect(Rect2(rect.position + Vector2(8, 13), Vector2(20, 4)), Color("#783a28"))
		draw_rect(Rect2(rect.position + Vector2(6, 22), Vector2(24, 4)), Color("#d78347"))
		draw_rect(Rect2(rect.position + Vector2(4, 4), Vector2(3, 24)), Color("#713625"))
		var max_health: float = maxf(1.0, float(crate_max_hp[y][x]))
		var health_ratio := clampf(float(crate_hp[y][x]) / max_health, 0.0, 1.0)
		draw_rect(Rect2(rect.position + Vector2(4, 27), Vector2(28, 7)), Color("#1b2028"))
		draw_rect(Rect2(rect.position + Vector2(5, 28), Vector2(26 * health_ratio, 5)), Color("#d74d45").lerp(Color("#74df75"), health_ratio))


func _draw_unit(unit_index: int) -> void:
	var unit: Dictionary = units[unit_index]
	var card: Dictionary = cards[unit.card]
	var character_id: int = card.character
	var facing: Vector2i = unit.facing
	var frame := 0
	if facing.y < 0:
		frame = 3 + int(run_time * 8.0 + unit_index) % 3
	elif facing.x < 0:
		frame = 6
	elif facing.x > 0:
		frame = 7
	else:
		frame = int(run_time * 8.0 + unit_index) % 3
	var texture: Texture2D = sprite_frames[character_id][frame]
	var center := ORIGIN + Vector2(unit.cell) * TILE + Vector2(TILE / 2.0, TILE / 2.0)
	var dest := Rect2(center + Vector2(-17, -35), Vector2(34, 42))
	draw_texture_rect(texture, dest, false)
	if float(card.stamina) <= REST_SWAP_THRESHOLD:
		var bubble_position := center + Vector2(4, -52)
		var bubble := Rect2(bubble_position, Vector2(27, 16))
		draw_rect(bubble, Color("#e4f8ff"))
		draw_rect(bubble, Color("#274a72"), false, 1.5)
		var tail := PackedVector2Array([bubble_position + Vector2(5, 14), bubble_position + Vector2(8, 19), bubble_position + Vector2(14, 14)])
		draw_colored_polygon(tail, Color("#e4f8ff"))
		draw_line(tail[0], tail[1], Color("#274a72"), 1.0)
		draw_line(tail[1], tail[2], Color("#274a72"), 1.0)
		draw_string(font, bubble_position + Vector2(4, 12), "Zz", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#3373ae"))


func _draw_bomb(cell: Vector2i) -> void:
	var p := ORIGIN + Vector2(cell) * TILE + Vector2(TILE / 2.0, TILE / 2.0)
	draw_circle(p + Vector2(0, 2), 12, Color("#101724"))
	draw_circle(p + Vector2(-2, -1), 8, Color("#424e68"))
	draw_circle(p + Vector2(-5, -5), 3, Color("#c3d8e5"))
	draw_line(p + Vector2(5, -8), p + Vector2(11, -15), Color("#f0bd4a"), 3)
	draw_circle(p + Vector2(12, -16), 3, Color("#ff7c47"))


func _draw_blast(cell: Vector2i) -> void:
	var p := ORIGIN + Vector2(cell) * TILE
	draw_rect(Rect2(p + Vector2(1, 1), Vector2(TILE - 2, TILE - 2)), Color("#e75a2d", 0.9))
	draw_rect(Rect2(p + Vector2(7, 7), Vector2(TILE - 14, TILE - 14)), Color("#ffd56a"))
	draw_rect(Rect2(p + Vector2(13, 13), Vector2(TILE - 26, TILE - 26)), Color("#fff4c5"))
