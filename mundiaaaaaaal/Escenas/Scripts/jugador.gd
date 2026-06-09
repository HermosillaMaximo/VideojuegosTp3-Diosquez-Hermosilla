extends CharacterBody2D

@export var velocidad : float = 150.0
@export var vida_maxima : int = 100
@export var numero_jugador : int = 1
@export var danio_ataque : int = 10 

@export var escena_super : PackedScene
@export var escena_explosion : PackedScene

@export var arriba : String = "ar_a"
@export var abajo : String = "ab_a"
@export var izquierda : String = "izq_a"
@export var derecha : String = "der_a"
@export var atacar : String = "atacar_a"
@export var transformar : String = "transformar_a"

var vida : int = vida_maxima
var atacando : bool = false
var transformado : bool = false
var rival : CharacterBody2D = null

func _ready() -> void:
	if rival == null:
		for personj in get_tree().get_nodes_in_group("jugador"):
			if personj != self:
				rival = personj

func _physics_process(delta: float) -> void:
	if atacando:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	
	var direccion := Vector2.ZERO
	direccion.x = Input.get_action_strength(derecha) - Input.get_action_strength(izquierda)
	direccion.y = Input.get_action_strength(abajo) - Input.get_action_strength(arriba)
	direccion = direccion.normalized()
	
	velocity = direccion * velocidad
	move_and_slide()
	flipear()
	animacion(direccion)
	
	if Input.is_action_just_pressed(atacar) and not atacando:
		iniciarAtaque()
	if Input.is_action_just_pressed(transformar) and not transformado:
		iniciarTransformacion()

func flipear() -> void:
	if rival != null and is_instance_valid(rival):
		var mirando_izquierda = rival.global_position.x < global_position.x
		$AnimatedSprite2D.flip_h = mirando_izquierda
		if has_node("AttackZone"):
			$AttackZone.position.x = abs($AttackZone.position.x) * (-1 if mirando_izquierda else 1)

func animacion(direccion: Vector2) -> void:
	if atacando:
		return
	if direccion != Vector2.ZERO:
		$AnimatedSprite2D.play("walk")
	else:
		$AnimatedSprite2D.play("idle")

func iniciarAtaque() -> void:
	atacando = true
	$AnimatedSprite2D.play("hit")
	
	
	if has_node("AttackZone"):
		var areas_golpeadas = $AttackZone.get_overlapping_areas()
		for area in areas_golpeadas:
			var cuerpo = area.get_parent() 
			if cuerpo != null and cuerpo.is_in_group("jugador") and cuerpo != self:
				cuerpo.recibirDanio(danio_ataque)
	await $AnimatedSprite2D.animation_finished
	atacando = false

func iniciarTransformacion() -> void:
	transformado = true
	
	if escena_explosion != null:
		var explosion = escena_explosion.instantiate()
		explosion.global_position = global_position
		get_parent().add_child(explosion)
	
	if escena_super != null:
		var super_pj = escena_super.instantiate()
		
		super_pj.numero_jugador = numero_jugador
		super_pj.arriba = arriba
		super_pj.abajo = abajo
		super_pj.izquierda = izquierda
		super_pj.derecha = derecha
		super_pj.atacar = atacar
		super_pj.transformar = transformar
		super_pj.rival = rival
		
		get_parent().add_child(super_pj)
		
		super_pj.vida = vida
		super_pj.global_position = global_position
		super_pj.add_to_group("jugador")
		
		if is_instance_valid(rival):
			rival.rival = super_pj
		
		queue_free()

func recibirDanio(cantidad: int) -> void:
	vida -= cantidad
	if vida <= 0:
		morir()

func morir() -> void:
	vida = 0
	set_physics_process(false)
	hide()
	await get_tree().create_timer(2.0).timeout
	get_tree().change_scene_to_file("res://Escenas/victoria.tscn")
