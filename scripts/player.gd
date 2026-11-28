extends CharacterBody2D

var enemies_in_range = []
var enemy_attack_cooldown = true
var player_attack_cooldown = true
var health = 200
var player_alive = true
var attack_damage = 25

var attack_ip = false

const speed = 100
var current_dir = "none"

func _ready():
	$AnimatedSprite2D.play("front_idle")

func _physics_process(delta):
	player_movement(delta)
	enemy_attack()
	player_attack()
	attack()
	if health <= 0:
		player_alive = false
		health = 0
		print("You Died")
		queue_free()

func player_movement(_delta):
	if Input.is_action_pressed("ui_right"):
		current_dir = "right"
		play_anim(1)
		velocity.x = speed
		velocity.y = 0
	elif Input.is_action_pressed("ui_left"):
		current_dir = "left"
		play_anim(1)
		velocity.x = -speed
		velocity.y = 0
	elif Input.is_action_pressed("ui_down"):
		current_dir = "down"
		play_anim(1)
		velocity.y = speed
		velocity.x = 0
	elif Input.is_action_pressed("ui_up"):
		current_dir = "up"
		play_anim(1)
		velocity.y = -speed
		velocity.x = 0
	else:
		play_anim(0)
		velocity.x = 0
		velocity.y = 0

	move_and_slide()

func play_anim(movement):
	var dir = current_dir
	var anim = $AnimatedSprite2D

	if dir == "right":
		anim.flip_h = false
		if movement == 1:
			anim.play("side_walk")
		elif movement == 0:
			if attack_ip == false:
				anim.play("side_idle")
	if dir == "left":
		anim.flip_h = true
		if movement == 1:
			anim.play("side_walk")
		elif movement == 0:
			if attack_ip == false:
				anim.play("side_idle")
	if dir == "down":
		anim.flip_h = true
		if movement == 1:
			anim.play("front_walk")
		elif movement == 0:
			if attack_ip == false:
				anim.play("front_idle")
	if dir == "up":
		anim.flip_h = true
		if movement == 1:
			anim.play("back_walk")
		elif movement == 0:
			if attack_ip == false:
				anim.play("back_idle")

func player():
	pass

# --- Deteksi slime di dekat player ---
func _on_player_hitbox_body_entered(body):
	if body.has_method("enemy"):
		enemies_in_range.append(body)

func _on_player_hitbox_body_exited(body):
	enemies_in_range.erase(body)

# --- Slime menyerang player ---
func enemy_attack():
	if enemies_in_range.size() > 0 and enemy_attack_cooldown:
		health -= 10
		enemy_attack_cooldown = false
		print("Player health: ", health)
		await get_tree().create_timer(1.0).timeout
		enemy_attack_cooldown = true

# --- Player menyerang slime ---
func player_attack():
	if Input.is_action_just_pressed("ui_accept") and player_attack_cooldown:
		player_attack_cooldown = false
		for enemy in enemies_in_range.duplicate():
			if is_instance_valid(enemy):
				enemy.take_damage(attack_damage)
		await get_tree().create_timer(0.5).timeout
		player_attack_cooldown = true


func attack():
	var dir = current_dir
	
	if Input.is_action_just_pressed("attack"):
		global.player_current_attack = true
		attack_ip = true
		if dir == "right":
			$AnimatedSprite2D.flip_h = false
			$AnimatedSprite2D.play("side_attack")
			$deal_attack_timer.start()
		if dir == "left":
			$AnimatedSprite2D.flip_h = true
			$AnimatedSprite2D.play("side_attack")
			$deal_attack_timer.start()
		if dir == "down":
			$AnimatedSprite2D.play("front_attack")
			$deal_attack_timer.start()
		if dir == "up":
			$AnimatedSprite2D.play("back_attack")
			$deal_attack_timer.start()
			
			


func _on_deal_attack_timer_timeout():
	$deal_attack_timer.stop()
	global.player_current_attack = false
	attack_ip = false
