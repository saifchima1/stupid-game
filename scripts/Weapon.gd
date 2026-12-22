class_name Weapon extends Node2D

var thename:String = "default"
var theclass:String = "not classefied"

var stats := {}

var debounce := 0.0

func fire() -> void:
	pass #to be overriden from a child class
