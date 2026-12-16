extends Node3D
const NAMES = ["Wellington","Flávio","Tamires","Tainá","Katthleen","Flávio (2)","Maíra","Iago","Silvana","Beto","Mayara","Miguel","Noah"]
var actor: Node3D
var status: Label
var selected := 0
var rotation_angle := 0.0
var character_name: LineEdit
const SAVE_PATH = "user://character_profile.cfg"
func _ready():
	Engine.max_fps = 30
	var camera := Camera3D.new()
	add_child(camera)
	camera.position = Vector3(0,1.3,3.5)
	camera.look_at(Vector3(0,1,0))
	camera.current = true
	var light := DirectionalLight3D.new()
	add_child(light)
	light.rotation_degrees = Vector3(-35,-35,0)
	light.shadow_enabled = true
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("#34334d")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 0.7
	add_child(env)
	var ui := CanvasLayer.new()
	add_child(ui)
	var panel := VBoxContainer.new()
	ui.add_child(panel)
	panel.position = Vector2(20,20)
	var picker := OptionButton.new()
	panel.add_child(picker)
	for n in NAMES:
		picker.add_item(n)
	picker.item_selected.connect(select_character)
	status = Label.new()
	panel.add_child(status)
	var turn := HSlider.new()
	turn.max_value = 360
	turn.custom_minimum_size = Vector2(220,40)
	panel.add_child(turn)
	turn.value_changed.connect(_rotate_actor)
	character_name = LineEdit.new()
	character_name.placeholder_text = "Nome personalizado"
	character_name.max_length = 40
	panel.add_child(character_name)
	var save_button := Button.new()
	save_button.text = "Salvar personagem"
	panel.add_child(save_button)
	save_button.pressed.connect(_save_profile)
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		selected = clampi(int(cfg.get_value("character", "index", 0)), 0, NAMES.size() - 1)
		rotation_angle = deg_to_rad(float(cfg.get_value("character", "rotation", 0.0)))
		picker.select(selected)
		turn.set_value_no_signal(rad_to_deg(rotation_angle))
		select_character(selected)
		character_name.text = str(cfg.get_value("character", "name", NAMES[selected]))
	else:
		select_character(0)
func _save_profile():
	var cfg := ConfigFile.new()
	cfg.set_value("character", "index", selected)
	cfg.set_value("character", "name", character_name.text.strip_edges())
	cfg.set_value("character", "rotation", rad_to_deg(rotation_angle))
	var result := cfg.save(SAVE_PATH)
	status.text = "Perfil salvo no dispositivo" if result == OK else "Erro ao salvar perfil"
func _rotate_actor(v: float):
	rotation_angle = deg_to_rad(v)
	if is_instance_valid(actor):
		actor.rotation.y = rotation_angle
func select_character(index: int):
	selected = index
	character_name.text = NAMES[index]
	if is_instance_valid(actor):
		actor.queue_free()
		actor = null
	var female := index in [2,3,4,6,8,10]
	var path := "res://models/female.glb" if female else "res://models/male.glb"
	if not ResourceLoader.exists(path):
		status.text = "Modelo 3D ainda não importado: " + path
		return
	var scene := load(path) as PackedScene
	if scene == null:
		status.text = "Arquivo de modelo inválido"
		return
	actor = scene.instantiate() as Node3D
	if actor == null:
		status.text = "Modelo precisa de raiz Node3D"
		return
	add_child(actor)
	actor.rotation.y = rotation_angle
	status.text = NAMES[index]
