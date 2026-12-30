extends CharacterBody2D

# --------- VARIABLES ---------- #

@export var move_speed : float = 420
@export var jump_force : float = 610
@export var gravity : float = 28
@export var max_jump_count : int = 2
var jump_count : int = 2

@export_group("Toggle Functions") 
@export var double_jump : = true

@export_group("Combat")
@export var stomp_bounce : float = 450 

var movement_enabled : bool = true

@onready var player_sprite = $AnimatedSprite2D
@onready var spawn_point = %SpawnPoint
@onready var particle_trails = $ParticleTrails
@onready var death_particles = $DeathParticles

# --------- BUILT-IN FUNCTIONS ---------- #
var original_sprite_scale: Vector2
var original_sprite_position: Vector2  
var stretch_tween: Tween

func _ready():
	original_sprite_scale = player_sprite.scale
	original_sprite_position = player_sprite.position

func _physics_process(_delta):
	movement()

func _process(_delta):
	player_animations()
	flip_player()
	
# --------- CUSTOM FUNCTIONS ---------- #

func movement():
	# Gravity
	if !is_on_floor():
		velocity.y += gravity
	elif is_on_floor():
		jump_count = max_jump_count
	
	handle_jumping()
	
	
	var inputAxis = 0.0
	if movement_enabled:
		inputAxis = Input.get_axis("ui_left", "ui_right")
	velocity.x = inputAxis * move_speed
	move_and_slide()

func handle_jumping():
	if Input.is_action_just_pressed("Jump") and movement_enabled:
		if is_on_floor() and !double_jump:
			jump()
		elif double_jump and jump_count > 0:
			jump()
			jump_count -= 1

func jump():
	jump_tween()
	AudioManager.jump_sfx.play()
	velocity.y = -jump_force


func player_animations():
	particle_trails.emitting = false
	
	if is_on_floor():
		if abs(velocity.x) > 0:
			particle_trails.emitting = true
			player_sprite.play("Walk", 1.5)
		else:
			player_sprite.play("Idle")
	else:
		player_sprite.play("Jump")


func flip_player():
	if velocity.x < 0: 
		player_sprite.flip_h = true
	elif velocity.x > 0:
		player_sprite.flip_h = false


func death_tween():
	movement_enabled = false
	if stretch_tween:
		stretch_tween.kill()
	var tween = create_tween()
	tween.tween_property(player_sprite, "scale", Vector2.ZERO, 0.15)
	tween.parallel().tween_property(player_sprite, "position", Vector2.ZERO, 0.15)
	await tween.finished
	global_position = spawn_point.global_position
	await get_tree().create_timer(0.3).timeout
	movement_enabled = true
	AudioManager.respawn_sfx.play()
	respawn_tween()

# Kapının ortasına yürür, sonra karanlığa doğru küçülerek kaybolur
func kapidan_gir(kapi_konumu : Vector2):
	movement_enabled = false
	velocity = Vector2.ZERO
	set_physics_process(false)
	set_process(false)
	if stretch_tween:
		stretch_tween.kill()
	player_sprite.scale = original_sprite_scale
	particle_trails.emitting = false
	player_sprite.play("Walk", 1.5)
	var hedef = Vector2(kapi_konumu.x, kapi_konumu.y + 58)
	player_sprite.flip_h = hedef.x < global_position.x
	var tween = create_tween()
	tween.tween_property(self, "global_position", hedef, clampf(global_position.distance_to(hedef) / 250.0, 0.1, 0.45))
	tween.tween_property(player_sprite, "scale", original_sprite_scale * 0.55, 0.5)
	tween.parallel().tween_property(player_sprite, "modulate", Color(0.05, 0.03, 0.02, 0.0), 0.5)
	await tween.finished

# Kapının arkasında bölüm ya da video yoksa başlangıca döner
func kapidan_don():
	global_position = spawn_point.global_position
	player_sprite.scale = original_sprite_scale
	player_sprite.modulate = Color.WHITE
	set_physics_process(true)
	set_process(true)
	movement_enabled = true

func respawn_tween():
	var tween = create_tween()
	tween.stop(); tween.play()
	tween.tween_property(player_sprite, "scale", original_sprite_scale, 0.15)
	tween.parallel().tween_property(player_sprite, "position", original_sprite_position, 0.15)

func jump_tween():
	
	if stretch_tween:
		stretch_tween.kill()
	stretch_tween = create_tween()
	stretch_tween.tween_property(player_sprite, "scale", original_sprite_scale * Vector2(0.7, 1.4), 0.1)
	stretch_tween.tween_property(player_sprite, "scale", original_sprite_scale, 0.1)

# --------- SIGNALS ---------- #

func _on_collision_body_entered(body):
	if body.is_in_group("Enemy") and body.has_method("take_hit") and not body.is_dead:
		if velocity.y > 0 and global_position.y < body.global_position.y - 20:
			body.take_hit()
			velocity.y = -stomp_bounce
			jump_count = max_jump_count
			return
	if body.is_in_group("Traps"):
		AudioManager.death_sfx.play()
		death_particles.emitting = true
		death_tween()
