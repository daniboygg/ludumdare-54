extends Node

signal new_ingredient(int)
signal sushi_placed(SushiPiece)
signal placed_sushi_requested
signal added_time(float)


const CELL_SIZE := 64*3
const IMAGE_CELL_SIZE := 64

const SUSHI_SHAPES: Array[String] = [
	"x",
	"xx",
	"xx|ox",
	"xx|xx",
]

var sushi_piece: SushiPiece = null
var pending_sushi_pieces: Array[String] = []
var sushis_placed: Array[SushiPiece] = [] 


func _ready():
	new_ingredient.connect(on_new_ingredient)
	sushi_placed.connect(on_sushi_placed)
	
	

func on_new_ingredient(sushi: SushiPiece):
	pass


func on_sushi_placed(sushi: SushiPiece):
	pass
