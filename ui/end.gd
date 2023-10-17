extends Control


@onready var money = %Money
@onready var trays = %Trays


func _ready():
	money.text = "$ %.2f" % Global.money
	trays.text = "%d" % 1
