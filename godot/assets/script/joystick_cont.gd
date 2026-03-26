extends Control

@onready var knob = $Knob
var max_distance = 50.0  # Quanto può allontanarsi la levetta dal centro
var joystick_vector = Vector2.ZERO # Il valore che leggerà il giocatore

func _input(event):
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		# Calcola la distanza dal centro del joystick
		var distance = event.position.distance_to(global_position)
		
		if distance <= max_distance * 2: # Se il tocco è vicino al joystick
			# Muove la levetta ma non oltre il limite
			knob.global_position = global_position + (event.position - global_position).limit_length(max_distance)
			# Calcola il vettore normalizzato (da -1 a 1)
			joystick_vector = (knob.position).normalized()
	
	if event is InputEventScreenTouch and not event.pressed:
		# Quando alzi il dito, il joystick torna al centro
		knob.position = Vector2.ZERO
		joystick_vector = Vector2.ZERO
