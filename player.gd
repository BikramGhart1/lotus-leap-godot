extends CharacterBody2D


const SPEED = 300.0
const walkSpeedd=SPEED/4
const JUMP_VELOCITY = -750.0
var JUMP_COUNT=0
var MAX_JUMPS=3
var accn_due_to_g=1.15
var is_dashing=false
var dash_timer=0.3
var dash_speed=SPEED*5


# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var sprite;
var current_anim='';
var is_in_double_jump=false;

func _ready():
	sprite = get_node("AnimatedSprite2D");
	sprite.play('idle')
	sprite.connect("animation_finished",Callable(self,"_on_animation_finished"))

func _on_animation_finished():
	if current_anim=='doublejumpafterimage':
		is_in_double_jump=false;
	

func set_animation(new_anim): # if not work remove this and just play respective animations
	if current_anim!=new_anim and not (is_in_double_jump and new_anim=='fall'):
		current_anim=new_anim
		sprite.play(new_anim)

func _physics_process(delta):
	# Add the gravity.
	if not is_on_floor():
		velocity.y += gravity * delta
		#get_node("AnimatedSprite2D").play("fall")
		#make player fall with acceleration
		if velocity.y>0:
			velocity.y+=accn_due_to_g * gravity * delta
			if not is_in_double_jump:
				set_animation('fall')
		elif velocity.y<0 and not is_in_double_jump:
			velocity.y+=gravity * delta
			set_animation('jump')
			
	#else:
		#JUMP_COUNT=0
	
	if is_on_floor():
		JUMP_COUNT=0;
	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and JUMP_COUNT<MAX_JUMPS:
		velocity.y = JUMP_VELOCITY
		
		#get_node("AnimatedSprite2D").play('jump');
		if JUMP_COUNT==0:
			set_animation('jump');
		else:
			is_in_double_jump=true;
			set_animation('doublejumpafterimage');
		JUMP_COUNT += 1
		
		
	# Get the input direction and handle the movement/deceleration.
	var direction = Input.get_axis("ui_left", "ui_right")
	if direction:
		if Input.is_action_pressed("ui_walk"):
			velocity.x = direction * walkSpeedd
		else:
			velocity.x = direction * SPEED
			
		sprite.flip_h=(direction==-1) #use scale.x later for hitboxes
		
		if is_on_floor():
			if Input.is_action_pressed("ui_walk"):
				set_animation('walk2')
			else:
				set_animation('run2')
		
	else: #when need to stay idle
		velocity.x = move_toward(velocity.x, 0, SPEED)
		if is_on_floor() and not Input.is_action_just_pressed("ui_accept"):
			set_animation('idle')
		
	# Dash Handler
	if Input.is_action_just_pressed("ui_dash"):
		if velocity.x>0:
			velocity.x=dash_speed
		elif velocity.x<0:
			velocity.x=-dash_speed
		else:
			velocity.x=direction*dash_speed

	move_and_slide()
