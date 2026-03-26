extends VehicleBody3D

@onready var path_node = get_node("/root/TestWorld/Demo/Path3D")
@export_category("4WS - Four Wheel Steering")
@export var front_left_wheel: VehicleWheel3D
@export var front_right_wheel: VehicleWheel3D
@export var rear_left_wheel: VehicleWheel3D
@export var rear_right_wheel: VehicleWheel3D

@export_category("Setup Rear Steering")
@export var rear_steer_ratio_max: float = 0.5
@export var limit_rear_steer_low_speed: float  = 0.07
@export var limit_rear_steer_high_speed: float = 0.015
@export var max_speed_counterphase_active: float = 15.0
@export var min_speed_phase_active: float = 19.0

@export_category("Speed")
@export var preview_wp: int = 10
@export var curve_degree_threshold: float = 5.0
@export var curve_speed_limit: float = 13.0
@export var target_speed: float = 56.94
@export var V_MAX_REF = 57.0 # 205 km/h per ridurre lo sterzo progressivamente fino alla velcita massima dell'auto

@export_category("PID Steer")
@export var P_factor: float = 1.0
@export var I_factor: float = 0.0
@export var D_factor: float = 0.0
@export var steer_speed: float = 8.0
@export var max_steer: float = 0.8

@export_category("Engine")
@export var max_engine_force: float = 5800.0
@export var brake_power: float = 120.0
@export var wheel_friction: float = 10.5

@export_category("PID Speed")
# PID di velocità
# calcola la forza del motore proporzionalmente all errore di velocita
@export var Kp_v: float= 200.0
@export var Ki_v: float= 20.0 
@export var Kd_v: float = 10.0 # reazione alla variazione di errore
@export var brake_threshold: float= 0.0  # m/s oltre questo frena disattivato è più veloce

@export_category("Path Following")
@export var lookahead_dist: float= 7.0

# LOG CSV
@export_category("Logging")
@export var enable_logging: bool= true
@export var log_every_n_frames: int= 3
@export var csv_filename: String= "log.csv"

var log_file: FileAccess = null
var log_frame_counter: int= 0
var sim_time: float= 0.0

# VARIABILI
var waypoints: Array = []
var wp_idx: int = 0
var angle_integral: float=0.0
var prev_angle_error:float=0.0
var current_steering: float=0.0
var current_rear_steer: float=0.0
var path_ready:bool = false
var debug_rabbit: MeshInstance3D= null
var debug_nearest: MeshInstance3D= null

# PID velocita
var speed_integral:float= 0.0
var prev_forward_speed:float= 0.0
var in_saturation:bool= false  

func _ready():
	for w in [front_left_wheel, front_right_wheel, rear_left_wheel, rear_right_wheel]:
		if w:
			w.wheel_friction_slip  = wheel_friction
			w.wheel_roll_influence = 0.1
	_create_debug_markers()
	_build_path()
	if enable_logging: _init_log()
	print("Vehicle ready. Waypoints: ", waypoints.size())

# ---- LOG -----res://logging/log.csv
func _init_log():
	log_file = FileAccess.open("res://logging/" + csv_filename, FileAccess.WRITE)
	if log_file:
		log_file.store_line(
			"time_s," +  # 1
			"pos_x,"  +  # 2
			"pos_z," +  # 3
			"velocity_ms," +  #+#4
			"front_steer_rad," +  # 5
			"front_steer_deg," +  # 6
			"rear_steer_rad," +  # 7
			"rear_steer_deg," +  # 8
			"angle_error_rad," +  #+#9
			"angle_error_deg," +  # 10
			"pid_output," +  # 11
			"engine_force," +  # 12
			"wp_index," +  # 13
			"wp_total," +  # 14
			"rabbit_x," +  # 15
			"rabbit_z," +  # 16
			"cross_track_error_m," +  # 17
			"target_speed_ms," +  # 18
			"velocity_error_ms," +  # 19
			"speed_pid_output" #+# 20
		)
		print(">> log csv aperto", csv_filename)
	else:
		print(">> error file log")
		enable_logging = false

# ###################################
#  Path
func _build_path():
	if path_node == null: print("pathnode error"); return
	var points = path_node.curve.get_baked_points()
	if points.size() == 0: print("path nide error"); return
	var out: Array = []; var accumulated = 0.0
	out.append(points[0])
	for i in range(1, points.size()):
		accumulated += points[i].distance_to(points[i-1])
		if accumulated >= 1.0:
			out.append(points[i]); accumulated = 0.0
	waypoints = out
	wp_idx    = _nearest_idx_full(global_transform.origin)
	path_ready = true
	print("Path size:", waypoints.size(), " wpstart=", wp_idx)
# ---------------------------
func calculate_rear_steering(front_steer: float, speed: float) -> float:
	var abs_speed = abs(speed)
	var phase_factor: float
	if abs_speed <= max_speed_counterphase_active:
		phase_factor = -1.0
	elif abs_speed >= min_speed_phase_active:
		phase_factor = 1.0
	else:
		var t = (abs_speed - max_speed_counterphase_active) / (min_speed_phase_active - max_speed_counterphase_active)
		phase_factor = lerp(-1.0, 1.0, t)
	return front_steer * rear_steer_ratio_max * phase_factor
#-------------------------
#  main LOop 
func _physics_process(delta):
	if not path_ready or waypoints.size() == 0: return
	sim_time += delta
	
# CON Vector3.FORWARD non funziona perchè su blender era al contrario
	var forward_vec= Vector3.BACK 
	var global_fwd = global_transform.basis * forward_vec
	global_fwd.y= 0.0
	var forward_speed = linear_velocity.dot(global_fwd)

	# - nearest point 
	var s = max(0, wp_idx - 5); 
	var e = min(waypoints.size(), wp_idx + 40)
	var best_d2 = INF; 
	var best_i = wp_idx
	for i in range(s, e):
		var d2 = global_transform.origin.distance_squared_to(waypoints[i])
		if d2 < best_d2: best_d2 = d2; best_i = i
	wp_idx = best_i
	var cte = sqrt(best_d2)

	# - rabbit point 
	var rabbit_i = waypoints.size() - 1
	for i in range(wp_idx, waypoints.size()):
		if global_transform.origin.distance_to(waypoints[i]) >= lookahead_dist:
			rabbit_i = i; break
	var rabbit_pos = waypoints[rabbit_i]
	if debug_rabbit:  debug_rabbit.global_position  = rabbit_pos
	if debug_nearest: debug_nearest.global_position = waypoints[wp_idx]

	# fine percorso
	var progress = float(wp_idx) / float(waypoints.size())
	if progress > 0.90 and wp_idx >= waypoints.size() - 15:
		print("TRAGUARDO RAGGIUNTO")
		if enable_logging: _close_log()
		_applica_freno(brake_power)
		set_physics_process(false)
		return

	#Sterzo Anterio 
# Sterzo Anteriore
	var to_rabbit = rabbit_pos - global_transform.origin
	to_rabbit.y   = 0.0
	if to_rabbit.length() < 0.3: return
	var car_fwd = global_transform.basis.z
	car_fwd.y   = 0.0
	var angle_error = car_fwd.signed_angle_to(to_rabbit.normalized(), Vector3.UP)

	# Feedforward: Pure Pursuit geometrico con formula Ackermann
	var wheelbase = 2.819  #2.819m # passo mustang
	var alpha_ff = atan(2.0 * wheelbase * sin(angle_error) / lookahead_dist)

	# Feedback: PID sull'errore residuo
	angle_integral += angle_error * delta
	angle_integral  = clamp(angle_integral, -PI, PI)
	var angle_change = (angle_error - prev_angle_error) / delta
	prev_angle_error = angle_error
	var pid_out = P_factor * angle_error + I_factor * angle_integral + D_factor * angle_change

	# Sterzo totale: feedforward + feedback
	var target_steer = clamp(alpha_ff + pid_out, -max_steer, max_steer)
	current_steering = lerp(current_steering, target_steer, steer_speed * delta)
	if front_left_wheel:  front_left_wheel.steering = current_steering
	if front_right_wheel: front_right_wheel.steering = current_steering
#---------------------------------------------
	#   Sterzo posteriore con controllo velocita
	# V_MAX_REF = 56.94 # 205 km/h per ridurre lo sterzo progressivamente fino alla velcita massima dell'auto
	var dynamic_limit = limit_rear_steer_low_speed
	if forward_speed > 20.0:
		var t = clamp((forward_speed - 20.0) / (V_MAX_REF - 20.0), 0.0, 1.0)
		dynamic_limit = lerp(limit_rear_steer_low_speed, limit_rear_steer_high_speed, t)

	var target_rear = calculate_rear_steering(current_steering, forward_speed)
	target_rear = clamp(target_rear, -dynamic_limit, dynamic_limit)
	current_rear_steer = lerp(current_rear_steer, target_rear, steer_speed * delta)

	if rear_left_wheel:  rear_left_wheel.steering  = current_rear_steer
	if rear_right_wheel: rear_right_wheel.steering = current_rear_steer
#############
	# gestione motore con look-ahead sula curva
	var max_curv_deg = 0.0
	for i in range(wp_idx + 1, min(waypoints.size() - 1, wp_idx + preview_wp + 1)):
		var v1 = (waypoints[i] - waypoints[i-1]); v1.y = 0.0
		var v2 = (waypoints[i+1] - waypoints[i]); v2.y = 0.0
		if v1.length() > 0.01 and v2.length() > 0.01:
			var dot = clamp(v1.normalized().dot(v2.normalized()), -1.0, 1.0) #normalizzazione e calcolo del prodotto scalare
			var curv_deg = rad_to_deg(acos(dot)) # calcolo angolo di deviazione in radianti
			if curv_deg > max_curv_deg: max_curv_deg = curv_deg # parte predittiva per la curvatura massima
	
	
	#Engine - PID velocita
	var speed_range = V_MAX_REF - curve_speed_limit  # sempre 44 m/s
	var curv_norm = clamp(max_curv_deg / curve_degree_threshold, 0.0, 1.0)
	var reduced = V_MAX_REF - speed_range * curv_norm  # calcolo come se fosse a 57
	var current_target_speed = min(target_speed, reduced)
	var error_v = current_target_speed - forward_speed

	var p_out = Kp_v * error_v
	var d_out = -Kd_v * (forward_speed - prev_forward_speed) / delta
	prev_forward_speed = forward_speed 

# anti wind-up
	if not in_saturation:
		speed_integral += error_v * delta  # integra solo se non in saturazione
	
	var current_engine: float
	var raw_force = p_out + Ki_v * speed_integral + d_out
	current_engine = clamp(raw_force, -max_engine_force, max_engine_force) #saturazione
	in_saturation = raw_force > max_engine_force or raw_force < -max_engine_force # anti wind-up
	
	if error_v >= -brake_threshold:
		_applica_motore(current_engine)
	else:
		var brake_force = clamp(abs(error_v) * Kp_v * 0.1, 10.0, brake_power)
		_applica_freno(brake_force)

#-----------------------------------------------------------------------------------------
	#   log csv 
	if enable_logging and log_file:
		log_frame_counter += 1
		if log_frame_counter >= log_every_n_frames:
			log_frame_counter = 0
			var pos = global_transform.origin
			log_file.store_line(
				"%.3f,%.3f,%.3f,%.3f,%.4f,%.2f,%.4f,%.2f,%.4f,%.2f,%.4f,%.2f,%d,%d,%.3f,%.3f,%.3f,%.3f,%.3f,%.2f" % [
					sim_time, # 1  time_s
					pos.x, # 2  pos_x
					pos.z, #3  pos_z
					forward_speed, # 4  velocity_ms
					current_steering, # 5  front_steer_rad
					rad_to_deg(current_steering), # 6  front_steer_deg
					current_rear_steer, # 7  rear_steer_rad
					rad_to_deg(current_rear_steer),  # 8  rear_steer_deg
					angle_error, # 9  angle_error_rad
					rad_to_deg(angle_error),# 10 angle_error_deg
					pid_out,   # 11 pid_output
					current_engine, # 12 engine_force
					wp_idx, # 13 wp_index
					waypoints.size(), # 14 wp_total
					rabbit_pos.x, # 15 rabbit_x
					rabbit_pos.z, # 16 rabbit_z
					cte, # 17 cross_track_error_m
					current_target_speed,   # 18 target_speed_ms
					error_v, # 19 velocity_error_ms
					raw_force # 20 speed_pid_output
				]
			)

	if Engine.get_physics_frames() % 60 == 0:
		print("V:%.1f/%.1f  Ev:%.2f  PIDv:%.0f  Eng:%.0f  Err:%.1f°  FrSt:%.1f°  ReaSt:%.1f°  Curv:%.1f°  WP:%d/%d  CTE:%.2f" % [
			forward_speed, current_target_speed, error_v, raw_force, current_engine,
			rad_to_deg(angle_error),
			rad_to_deg(current_steering), rad_to_deg(current_rear_steer),
			max_curv_deg, wp_idx, waypoints.size(), cte
		])

# ----------------------
func _close_log():
	if log_file: log_file.close(); log_file = null
	print("CSV salvato", csv_filename)

func _nearest_idx_full(pos: Vector3) -> int:
	var bi = 0; var bd2 = INF
	for i in range(waypoints.size()):
		var d2 = pos.distance_squared_to(waypoints[i])
		if d2 < bd2: bd2 = d2; bi = i
	return bi

func _applica_motore(force: float):
	var pw = force / 4.0
	for w in [front_left_wheel, front_right_wheel, rear_left_wheel, rear_right_wheel]:
		if w: w.engine_force = pw; w.brake = 0.0

func _applica_freno(force: float):
	for w in [front_left_wheel, front_right_wheel, rear_left_wheel, rear_right_wheel]:
		if w: w.engine_force = 0.0; w.brake = force

func _create_debug_markers():
	debug_rabbit = MeshInstance3D.new()
	var m1 = SphereMesh.new(); m1.radius = 0.4; m1.height = 0.8
	var mat1 = StandardMaterial3D.new()
	mat1.albedo_color = Color(0,1,0); mat1.emission_enabled = true; mat1.emission = Color(0,1,0)
	m1.material = mat1; debug_rabbit.mesh = m1
	get_tree().root.add_child.call_deferred(debug_rabbit)
	debug_nearest = MeshInstance3D.new()
	var m2 = SphereMesh.new(); m2.radius = 0.3; m2.height = 0.6
	var mat2 = StandardMaterial3D.new()
	mat2.albedo_color = Color(0,0.5,1); mat2.emission_enabled = true; mat2.emission = Color(0,0.5,1)
	m2.material = mat2; debug_nearest.mesh = m2
	get_tree().root.add_child.call_deferred(debug_nearest)

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_EXIT_TREE:
		_close_log()
