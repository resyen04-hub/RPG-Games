extends CharacterBody2D

var speed = 25
var player_chase = false
var player = null
var health = 100
var player_inattack_zone = false
var can_take_damage = true


func _physics_process(_delta):
	deal_with_damage()
	
	if player_chase and player != null:
		var direction = (player.global_position - global_position).normalized()
		velocity = direction * speed
		$AnimatedSprite2D.play("side_walk")
		if(player.position.x - position.x) < 0:
			$AnimatedSprite2D.flip_h = true
		else:
			$AnimatedSprite2D.flip_h = false
		move_and_slide()
	else:
		velocity = Vector2.ZERO
		$AnimatedSprite2D.play("idle")

func _on_detection_area_body_entered(body):
	if body.has_method("player"):
		player = body
		player_chase = true

func _on_detection_area_body_exited(body):
	if body.has_method("player"):
		player = null
		player_chase = false



func enemy():
	pass

func take_damage(amount):
	health -= amount
	print("Slime health: ", health)
	if health <= 0:
		queue_free()


func _on_enemy_hitbox_body_entered(body):
	if body.has_method("player"):
		player_inattack_zone = true
	if body.has_method("player"):
		player = body
		$AnimatedSprite2D.play("attack_orc2")


func _on_enemy_hitbox_body_exited(body):
	if body.has_method("player"):
		player_inattack_zone = false
		
func deal_with_damage():
	if player_inattack_zone and global.player_current_attack == true:
		if can_take_damage == true:
			health = health - 20
			$take_damage_cooldown.start()
			can_take_damage = false
			print("slime health = ", health)
			if health <= 0:
				self.queue_free()


func _on_take_damage_cooldown_timeout():
	can_take_damage = true
