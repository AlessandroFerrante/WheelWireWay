extends CharacterBody3D
@onready var cam_drone = $CameraDrone  # La camera che è già dentro il drone
var cam_auto : Camera3D             # Variabile per ospitare la camera dell'auto
# --- VARIABILI DI MOVIMENTO ---
var speed = 10.0                
const MIN_SPEED = 2.0           
const MAX_SPEED = 100.0         
const SCROLL_SENSITIVITY = 5.0  # Aumentata per sentire meglio la differenza
var muovi_drone = false

func _ready():
	# Modifica "Auto/CameraAuto" con il percorso reale del nodo nella tua scena
	cam_auto = get_parent().get_node("VehicleRigidBody/CharacterBody3D/CameraAuto")
	
func _physics_process(delta: float) -> void:
	if not muovi_drone:
		return
	else:
		# LEGGE SIA TASTIERA CHE JOYSTICK/TASTI VIRTUALI
		var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		
		# Se il joystick è inclinato, usa quello
		#var joystick = get_parent().get_parent().get_parent().get_node("MobileUI/JoystickCont").joystick_vector
		#if joystick != Vector2.ZERO:
		#	input_dir = joystick
		var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		
		# 2. GESTIONE ALTEZZA (Sostituisce il salto)
		# Usiamo 'ui_accept' (Spazio) per salire e creiamo un'azione per scendere
		var up_down = 0.0
		if Input.is_action_pressed("ui_accept"): # Spazio
			up_down = 1.0
		elif Input.is_key_pressed(KEY_SPACE):
			up_down = 1.0  # Sali
		elif Input.is_key_pressed(KEY_SHIFT):   # Shift / Maiusc
			up_down = -1.0
		elif Input.is_key_pressed(KEY_Q):
			up_down = -1.0 # Scendi
			
		# 3. APPLICAZIONE MOVIMENTO (Senza gravità)
		if direction or up_down != 0:
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
			velocity.y = up_down * speed # Muove su/giù alla stessa velocità di WASD
		else:
			# Si ferma dolcemente quando lasci i tasti
			velocity.x = move_toward(velocity.x, 0, speed)
			velocity.z = move_toward(velocity.z, 0, speed)
			velocity.y = move_toward(velocity.y, 0, speed)

		move_and_slide()

func _input(event):
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_1:
			muovi_drone = false
			cam_auto.make_current()
			print("Visuale Retro Auto")
		if event.keycode == KEY_6:
			if cam_drone:
				muovi_drone = true
				cam_drone.make_current()
				print("Visuale Drone Libera")
		# PRESET ABITACOLO (Tasto 2)
		if event.keycode == KEY_2:
			muovi_drone = false
			cam_auto.make_current()
			print("Visuale Abitacolo Auto")
		# PRESET FRONTALE (Tasto 3)
		if event.keycode == KEY_3:
			muovi_drone = false
			cam_auto.make_current()
			print("Visuale Cofano Auto")
		if event.keycode == KEY_4:
			muovi_drone = false
			cam_auto.make_current()
			print("Visuale Laterale Sinistra Auto")
		if event.keycode == KEY_5:
			muovi_drone = false
			cam_auto.make_current()
			print("Visuale Laterale Destra Auto")
	if not muovi_drone:
		return
	# --- GESTIONE VISUALE MOUSE ---
	if event is InputEventMouseMotion:
		if not muovi_drone:
			return
		rotate_y(deg_to_rad(-event.relative.x * 0.1))
		$CameraDrone.rotate_x(deg_to_rad(-event.relative.y * 0.1))
		$CameraDrone.rotation.x = clamp($CameraDrone.rotation.x, deg_to_rad(-89), deg_to_rad(89))
	
	# --- GESTIONE ROTELLA ---
	if event is InputEventMouseButton:
		if not muovi_drone:
			return
		if event.pressed:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			speed = clamp(speed + SCROLL_SENSITIVITY, MIN_SPEED, MAX_SPEED)
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			speed = clamp(speed - SCROLL_SENSITIVITY, MIN_SPEED, MAX_SPEED)
