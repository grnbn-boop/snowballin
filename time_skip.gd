extends Node2D
@export var sky_bgs: Array[Texture2D]
@export var hill_far: Array[Texture2D]
@export var hill_mid: Array[Texture2D]
@export var trees: Array[Texture2D]
@export var sun_bgs: Array[Texture2D]
@onready var sky_sprite: Sprite2D = $sky/Sprite2D
@onready var hill_f_sprite: Sprite2D = $far/Sprite2D
@onready var hill_m_sprite: Sprite2D = $mid/Sprite2D
@onready var tree_sprite: Sprite2D = $trees/Sprite2D
@onready var bg_snow: CPUParticles2D = $bg_snow/CPUParticles2D

@onready var moon: Sprite2D = $moon/moon
@onready var sun: Sprite2D = $moon/sun

const PIVOT := Vector2(722, 261)
const ORBIT_R := 206.0
const ANGLES: Array[float] = [-135.0, 13.0, 317.0]
const BGS_COLORS: Array[String] = ["e8edf7", "ffd99a", "8fa3d0"]

func orbit(deg: float) -> void:
	var spot := PIVOT + Vector2.from_angle(deg_to_rad(deg)) * ORBIT_R
	sun.position = spot
	moon.position = spot
	sun.visible = deg < 90.0
	moon.visible = deg >= 90.0

func time_skip(i: int) -> void:
	var tween := create_tween().set_parallel(true)
	var snowflake_tween := bg_snow.create_tween()
	fade_layer($sky, sky_bgs[i], tween)
	fade_layer($far, hill_far[i], tween)
	fade_layer($mid, hill_mid[i], tween)
	fade_layer($trees, trees[i], tween)
	
	if i == 0:
		orbit(ANGLES[0])
	else:
		tween.tween_method(orbit, ANGLES[i - 1], ANGLES[i], 0.9)
	
	sun.texture = sun_bgs[i]
	bg_snow_mod(snowflake_tween, BGS_COLORS[i])
	await tween.finished

func fade_layer(layer: Node, tex: Texture2D, t: Tween) -> void:
	var base: Sprite2D = layer.get_child(0)
	var next: Sprite2D = layer.get_child(1)

	next.texture = tex
	t.tween_property(next, "modulate:a", 1.0, 1.0)

	await t.finished

	base.texture = next.texture
	next.modulate.a = 0.0

func bg_snow_mod(i: Tween, m: Color) -> void:
	i.tween_property(bg_snow, "modulate", m, 1.0)
