extends Node2D
class_name Health

@export var capasity:float = 100
@export var health:float = 100

func get_percentage()-> float:
	return (health/capasity)*100
func damage(dmg:float)-> void:
	health -= dmg
	if health < 0:
		health = 0.0
func damage_percentage(dmg:float)-> void:
	health -= (dmg*capasity)/100
	if health < 0:
		health = 0.0
func heal(hl:float)-> void:
	health += hl
	if health > capasity:
		health = capasity
func heal_percentage(hl:float)-> void:
	health -= (hl*capasity)/100
	if health > capasity:
		health = capasity
