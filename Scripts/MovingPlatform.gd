extends AnimatableBody2D

@onready var animation_player = $AnimationPlayer

func _ready():
	$AnimationPlayer.play("platform_move")
