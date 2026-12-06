extends CharacterBody2D

const RUN_SPEED = 260.0
const ACCEL = 2600.0
const FRICTION = 3200.0
const AIR_ACCEL = 2000.0

const JUMP_VELOCITY = -540.0
const GRAVITY_UP = 1500.0
const GRAVITY_DOWN = 2300.0
const MAX_FALL_SPEED = 800.0
const JUMP_CUT = 0.4

const COYOTE_TIME = 0.10
const JUMP_BUFFER = 0.10

const DASH_SPEED = 640.0
const DASH_TIME = 0.16
const DASH_COOLDOWN = 0.35

const ATTACK_TIME = 0.35

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var facing = 1
var coyote = 0.0
var jump_buffer = 0.0
var dash_timer = 0.0
var dash_cd = 0.0
var can_air_dash = true
var attack_timer = 0.0


func _ready():
	_setup_inputs()


func _physics_process(delta):
	var dir = Input.get_axis("move_left", "move_right")

	coyote = max(coyote - delta, 0.0)
	jump_buffer = max(jump_buffer - delta, 0.0)
	dash_cd = max(dash_cd - delta, 0.0)
	attack_timer = max(attack_timer - delta, 0.0)

	if is_on_floor():
		coyote = COYOTE_TIME
		can_air_dash = true

		if Input.is_action_just_pressed("jump"):
			jump_buffer = JUMP_BUFFER

	if Input.is_action_just_pressed("dash") and dash_cd <= 0.0 and (is_on_floor() or can_air_dash):
		if dir != 0.0:
			facing = 1 if dir > 0.0 else -1
		dash_timer = DASH_TIME
		dash_cd = DASH_COOLDOWN
		if not is_on_floor():
			can_air_dash = false

	if dash_timer > 0.0:
		dash_timer -= delta
		velocity = Vector2(facing * DASH_SPEED, 0.0)
		move_and_slide()
		_animate()
		return

	if Input.is_action_just_pressed("attack") and attack_timer <= 0.0:
		attack_timer = ATTACK_TIME
		if anim != null:
			anim.play("attack" if is_on_floor() else "attack_air")
		# TODO: enable a sword hitbox here

	if not is_on_floor():
		var g = GRAVITY_UP if velocity.y < 0.0 else GRAVITY_DOWN
		velocity.y = min(velocity.y + g * delta, MAX_FALL_SPEED)

	if jump_buffer > 0.0 and coyote > 0.0:
		velocity.y = JUMP_VELOCITY
		jump_buffer = 0.0
		coyote = 0.0

	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= JUMP_CUT

	var target_speed = dir * RUN_SPEED
	if attack_timer > 0.0:
		target_speed *= 0.3

	var rate = ACCEL if dir != 0.0 else FRICTION
	if not is_on_floor():
		rate = AIR_ACCEL
	velocity.x = move_toward(velocity.x, target_speed, rate * delta)

	move_and_slide()
	_animate()


func _animate():
	anim.flip_h = facing < 0

	if dash_timer > 0.0:
		anim.play("dash")
	elif attack_timer > 0.0:
		pass
	elif not is_on_floor():
		if velocity.y < 120.0:
			anim.frame = 2
		else:
			anim.frame = 3
		anim.pause()
	elif absf(velocity.x) > 20.0:
		anim.play("run")
	else:
		anim.play("idle")


#creates the key bindings in code, so you don't have to do it manually in the project settings
func _setup_inputs():
	var map = {
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"jump": [KEY_SPACE, KEY_W, KEY_UP],
		"attack": [KEY_J, KEY_Z],
		"dash": [KEY_K, KEY_SHIFT],
	}
	for action in map:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key in map[action]:
			var ev = InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)
     










            


        


