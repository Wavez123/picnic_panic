extends Node3D

var health = 25

func _hit(damage):
	if damage > health:
		damage = health
	health -= damage
	State.food_health.value -= damage
	if health <= 0 :
		self.queue_free()
	elif health <= 10:
		$cupcake/cake.visible = false
	elif health <= 20:
		$cupcake/cherry.visible = false
