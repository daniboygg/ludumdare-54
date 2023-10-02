extends Node

signal new_ingredient(int)
signal sushi_placed(SushiPiece)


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
