extends Node2D
@onready var ball: Node2D = $"../snowball"
# max height should be 37ish? (600/16)

var heights: Array[int]
var column_width := 8                  #base unit (16 pixels = 1 unit)
var base_y := 600                       #pixels on screen
var x_offset := 16

const floor_height = 1
const plateau = 9

# Called when the node enters the scene tree for the first time.
# This builds the downward hill
func _ready() -> void:
	hill_build()                  #turn this back on if we need to test the same hill


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	hill_under()

func _draw() -> void:
	for i in heights:
		draw_rect(Rect2(x_offset, (base_y - i * column_width), column_width, (i * column_width)), Color.WHITE)
		x_offset += column_width
	x_offset = 16
	#big ole 1 tile floor on either side
	var floor_h = floor_height * column_width
	var left_h = heights[0] * column_width
	draw_rect(Rect2(x_offset + heights.size() * column_width, base_y - floor_h, 5000, floor_h), Color.WHITE)
	draw_rect(Rect2(x_offset - 5000, base_y - left_h, 5000, left_h), Color.WHITE)
	draw_rect(Rect2(x_offset - 5000, base_y, 10000 + heights.size() * column_width, 2000), Color.WHITE)

func hill_build() -> void:
	heights.clear()
	var height = 50
	var last
	for i in 150:
		last = height
		if i > plateau:
			height = last - (randi() % 2)
			#print(height)
			height = clampi(height, floor_height, 50)
			#print(height)
		heights.append(height)
	queue_redraw()

func hill_under() -> int:
	var cx = ball.position.x - x_offset
	cx = floori(cx/column_width)
	#print(cx)
	return cx

func resting_height(r):
	var best = -100
	var cx = hill_under()
	var temp_place
	
	for dx in range(-r, r+1):
		var col = cx + dx
		var h = floor_height
		if col >= 0 and col <= heights.size() - 1:
			h = heights[col]
		temp_place = h + sqrt(r*r - dx*dx)
		if temp_place > best:
			best = temp_place
	
	return best

func slope_under(k):
	var cx = hill_under()
	if (cx - k) < 0 or (cx + k) > heights.size()-1:
		return 0
	var diff = (heights[cx - k] - heights[cx + k]) / (2.0*k)
	return diff
