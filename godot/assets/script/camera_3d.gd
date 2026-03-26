extends CharacterBody3D
@onready var cam_auto  = $CameraAuto # La camera che è già dentro il drone
var  cam_drone: Camera3D             # Variabile per ospitare la camera dell'auto
# --- VARIABILI DI MOVIMENTO ---
var speed = 10.0                
const MIN_SPEED = 2.0           
const MAX_SPEED = 100.0         
const SCROLL_SENSITIVITY = 5.0  

var muovi_camera_auto = true
# Variabili per la gestione delle due modalità
@export var usa_riferimento_mondo : bool = true # Se TRUE, ignora la rotazione dell'auto
var pos_iniziale : Vector3
var rot_iniziale : Vector3
					   
const PRESET_INTERIOR_POS = Vector3(0.35, 1.15, -0.4)  #(w,h,z)
const PRESET_INTERIOR_ROT = Vector3(0, deg_to_rad(180), 0) #(x,y,z)
const PRESET_FRONT_POS = Vector3(0, 1.2, 1.2) 
const PRESET_FRONT_ROT = Vector3(0, deg_to_rad(180), 0) 
const PRESET_REAR_POS = Vector3(0, 2.5, -6.0)
const PRESET_REAR_ROT = Vector3(deg_to_rad(-15), deg_to_rad(180), 0)
const PRESET_L_SIDE_POS = Vector3(3, 1.5, -2.0)
const PRESET_L_SIDE_ROT = Vector3(deg_to_rad(-5), deg_to_rad(130), 0)
const PRESET_R_SIDE_POS = Vector3(-3, 1.5, -2.0)
const PRESET_R_SIDE_ROT = Vector3(deg_to_rad(-5), deg_to_rad(230), 0)
func _ready():
	pos_iniziale = $CameraAuto.position
	rot_iniziale = $CameraAuto.rotation
	# Modifica "Auto/CameraAuto" con il percorso reale del nodo nella tua scena
	cam_drone = get_parent().get_parent().get_node("CharacterBody3D/CameraDrone")

func _physics_process(delta: float) -> void:
	if not muovi_camera_auto:
		return
	else: 
		# LEGGE SIA TASTIERA CHE JOYSTICK/TASTI VIRTUALI
		var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		
		# Se il joystick è inclinato, usa quello
		#var joystick = get_parent().get_parent().get_parent().get_node("MobileUI/JoystickCont").joystick_vector
		#if joystick != Vector2.ZERO:
		#	input_dir = joystick
		var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		
		if usa_riferimento_mondo:
			# Calcoliamo il movimento basandoci sulla rotazione della CAMERA, 
			# ma proiettata sul piano orizzontale (ignora la rotazione dell'auto)
			var cam_basis = $CameraAuto.global_transform.basis
			direction = (cam_basis.z * input_dir.y + cam_basis.x * input_dir.x).normalized()
			direction.y = 0 # Mantieni il movimento perfettamente piatto
		else:
			# Movimento classico basato sul corpo (se preferisci quello vecchio)
			direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		
		# 2. GESTIONE ALTEZZA (Q per scendere, Spazio per salire)
		var up_down = 0.0
		if Input.is_action_pressed("ui_accept") or Input.is_key_pressed(KEY_SPACE):
			up_down = 1.0
		elif Input.is_key_pressed(KEY_SHIFT) or Input.is_key_pressed(KEY_Q):
			up_down = -1.0
			
		# 3. APPLICAZIONE MOVIMENTO
		if direction != Vector3.ZERO or up_down != 0:
			# Nota: se direction è calcolata dalla camera, input_dir.y va verso Z
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
			velocity.y = up_down * speed
		else:
			velocity.x = move_toward(velocity.x, 0, speed)
			velocity.z = move_toward(velocity.z, 0, speed)
			velocity.y = move_toward(velocity.y, 0, speed)

		move_and_slide()

func applica_preset(nuova_pos: Vector3, nuova_rot: Vector3 = Vector3.ZERO):
	# Resetta la velocità a 0 se necessario per evitare scatti
	velocity = Vector3.ZERO 
	
	# Applica posizione e rotazione locali rispetto all'auto
	self.position = nuova_pos
	self.rotation = nuova_rot
	
	# IMPORTANTE: Se usi $CameraAuto come figlio, resetta anche lui
	$CameraAuto.position = Vector3.ZERO
	$CameraAuto.rotation = Vector3.ZERO

func _input(event):
	
# CAMBIO CAMERA CON I TASTI 1 E 2
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_1:
			muovi_camera_auto = true
			cam_auto.make_current()
			applica_preset(PRESET_REAR_POS, PRESET_REAR_ROT)
			print("Visuale Auto")
		if event.keycode == KEY_6:
			if cam_drone:
				muovi_camera_auto = false
				cam_drone.make_current()
				print("Visuale Drone")
		# PRESET ABITACOLO (Tasto 2)
		if event.keycode == KEY_2:
			cam_auto.make_current()
			muovi_camera_auto = true
			applica_preset(PRESET_INTERIOR_POS, PRESET_INTERIOR_ROT)
		# PRESET FRONTALE (Tasto 3)
		if event.keycode == KEY_3:
			muovi_camera_auto = true
			cam_auto.make_current()
			applica_preset(PRESET_FRONT_POS, PRESET_FRONT_ROT)
		if event.keycode == KEY_4:
			muovi_camera_auto = true
			cam_auto.make_current()
			applica_preset(PRESET_L_SIDE_POS, PRESET_L_SIDE_ROT)
		if event.keycode == KEY_5:
			muovi_camera_auto = true
			cam_auto.make_current()
			applica_preset(PRESET_R_SIDE_POS, PRESET_R_SIDE_ROT)

	if not muovi_camera_auto:
		return
	# --- GESTIONE VISUALE MOUSE ---
	if event is InputEventMouseMotion:
		if not muovi_camera_auto:
			return
		# Ruotiamo sempre basandoci sul movimento relativo del mouse
		rotate_y(deg_to_rad(-event.relative.x * 0.1))
		$CameraAuto.rotate_x(deg_to_rad(-event.relative.y * 0.1))
		$CameraAuto.rotation.x = clamp($CameraAuto.rotation.x, deg_to_rad(-89), deg_to_rad(89))
		
	# --- GESTIONE ROTELLA ---
	if event is InputEventMouseButton:
		if not muovi_camera_auto:
			return
		if event.pressed:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			speed = clamp(speed + SCROLL_SENSITIVITY, MIN_SPEED, MAX_SPEED)
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			speed = clamp(speed - SCROLL_SENSITIVITY, MIN_SPEED, MAX_SPEED)
	
