extends Node2D

func _on_boton_inicio_pressed() -> void:
	get_tree().change_scene_to_file("res://Escenas/inicio.tscn")
	
func _on_boton_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Escenas/menu.tscn")
	
func _on_boton_salir_pressed() -> void:
	get_tree().quit()
func _ready() -> void:
	pass


func _process(delta: float) -> void:
	pass
