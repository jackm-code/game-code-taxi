extends Node3D
## P1-01: a greybox street built from simple shapes. One main road running
## east to west, crossed by a side road, with pavements, buildings and lamp
## posts. Replaced by the layout-file city builder in P1-09.
##
## North is -Z. The junction is at the origin. Traffic drives on the left.

const Shapes := preload("res://scripts/shapes.gd")

const HALF_ROAD := 7.0      # Kerb to centre line.
const PAVEMENT := 3.0       # Kerb to building fronts.
const KERB_HEIGHT := 0.12
const MAIN_HALF_LENGTH := 120.0
const SIDE_HALF_LENGTH := 80.0
const BUILDING_DEPTH := 12.0
const LAMP_SPACING := 30.0

var _rng := RandomNumberGenerator.new()
var _tarmac := Shapes.material(Color(0.13, 0.13, 0.14))
var _paving := Shapes.material(Color(0.36, 0.36, 0.37))
var _paint := Shapes.material(Color(0.85, 0.85, 0.8))
var _ground := Shapes.material(Color(0.16, 0.19, 0.15))
var _metal := Shapes.material(Color(0.2, 0.2, 0.22), 0.6)
var _lamp := Shapes.material(Color(1.0, 0.62, 0.2), 0.5, 2.0)


func _ready() -> void:
	_rng.seed = 1990
	_build_ground_and_roads()
	_build_markings()
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_build_block(sx, sz)
	_build_lamps()


func _build_ground_and_roads() -> void:
	Shapes.box(self, Vector3(600.0, 0.1, 600.0), Vector3(0.0, -0.15, 0.0), _ground)
	# Main road, then the side road in two pieces so they do not overlap.
	Shapes.box(self, Vector3(MAIN_HALF_LENGTH * 2.0, 0.1, HALF_ROAD * 2.0), Vector3(0.0, -0.05, 0.0), _tarmac)
	var side_len := SIDE_HALF_LENGTH - HALF_ROAD
	for sz: float in [-1.0, 1.0]:
		var z := sz * (HALF_ROAD + side_len * 0.5)
		Shapes.box(self, Vector3(HALF_ROAD * 2.0, 0.1, side_len), Vector3(0.0, -0.05, z), _tarmac)


func _build_markings() -> void:
	var clear := HALF_ROAD + 3.0
	# Dashed centre lines: 3 m of paint, 3 m gap.
	var x := clear
	while x + 3.0 <= MAIN_HALF_LENGTH:
		for s: float in [-1.0, 1.0]:
			Shapes.box(self, Vector3(3.0, 0.02, 0.12), Vector3(s * (x + 1.5), 0.0, 0.0), _paint)
		x += 6.0
	var z := clear
	while z + 3.0 <= SIDE_HALF_LENGTH:
		for s: float in [-1.0, 1.0]:
			Shapes.box(self, Vector3(0.12, 0.02, 3.0), Vector3(0.0, 0.0, s * (z + 1.5)), _paint)
		z += 6.0
	# Stop lines across the left-hand lane of each approach.
	for dir: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD, Vector3.BACK]:
		var left := Vector3.UP.cross(dir)
		var pos := -dir * (HALF_ROAD + 1.5) + left * (HALF_ROAD * 0.5)
		var along_x := absf(dir.x) > 0.5
		var size := Vector3(0.4, 0.02, HALF_ROAD) if along_x else Vector3(HALF_ROAD, 0.02, 0.4)
		Shapes.box(self, size, pos, _paint)


## One of the four blocks around the junction. `sx` and `sz` are -1 or 1.
func _build_block(sx: float, sz: float) -> void:
	var x_len := MAIN_HALF_LENGTH - HALF_ROAD
	var z_len := SIDE_HALF_LENGTH - HALF_ROAD
	# Paved slab covering the whole block.
	Shapes.box(
		self,
		Vector3(x_len, KERB_HEIGHT, z_len),
		Vector3(sx * (HALF_ROAD + x_len * 0.5), KERB_HEIGHT * 0.5, sz * (HALF_ROAD + z_len * 0.5)),
		_paving
	)
	var front := HALF_ROAD + PAVEMENT
	# A row of buildings facing the main road.
	var along := front
	while along < MAIN_HALF_LENGTH - 6.0:
		var width := minf(_rng.randf_range(8.0, 16.0), MAIN_HALF_LENGTH - along)
		var height := _rng.randf_range(7.0, 16.0)
		_building(
			Vector3(width, height, BUILDING_DEPTH),
			Vector3(sx * (along + width * 0.5), KERB_HEIGHT, sz * (front + BUILDING_DEPTH * 0.5))
		)
		along += width
	# A row facing the side road, starting behind the corner building.
	along = front + BUILDING_DEPTH
	while along < SIDE_HALF_LENGTH - 6.0:
		var width := minf(_rng.randf_range(8.0, 16.0), SIDE_HALF_LENGTH - along)
		var height := _rng.randf_range(6.0, 12.0)
		_building(
			Vector3(BUILDING_DEPTH, height, width),
			Vector3(sx * (front + BUILDING_DEPTH * 0.5), KERB_HEIGHT, sz * (along + width * 0.5))
		)
		along += width


## A solid grey box. `base` is the centre of its footprint at ground level.
func _building(size: Vector3, base: Vector3) -> void:
	var shade := _rng.randf_range(0.28, 0.5)
	var mat := Shapes.material(Color(shade, shade * 0.97, shade * 0.94))
	Shapes.box(self, size, base + Vector3(0.0, size.y * 0.5, 0.0), mat, true)


func _build_lamps() -> void:
	var x := -MAIN_HALF_LENGTH + LAMP_SPACING * 0.5
	var side := 1.0
	while x < MAIN_HALF_LENGTH:
		if absf(x) > HALF_ROAD + 4.0:
			_lamp_post(Vector3(x, KERB_HEIGHT, side * (HALF_ROAD + 0.6)), -side)
		x += LAMP_SPACING
		side = -side


## A lamp post at `base`, its arm reaching `toward_road` along Z (-1 or 1).
## Not lit yet: real lights arrive with the night lighting in P1-03.
func _lamp_post(base: Vector3, toward_road: float) -> void:
	var height := 7.0
	Shapes.cylinder(self, 0.08, height, base + Vector3(0.0, height * 0.5, 0.0), _metal)
	Shapes.box(self, Vector3(0.08, 0.08, 1.6), base + Vector3(0.0, height, toward_road * 0.8), _metal)
	Shapes.box(self, Vector3(0.3, 0.12, 0.7), base + Vector3(0.0, height - 0.08, toward_road * 1.5), _lamp)
