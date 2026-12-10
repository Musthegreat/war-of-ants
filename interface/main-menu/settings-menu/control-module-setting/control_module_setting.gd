extends VBoxContainer
class_name ControlModuleSetting

signal editing_keybind(module: ControlModuleSetting)
signal keybind_changed(module: ControlModuleSetting, keybind: Key, old_keybind: Key)

enum MODE {
	idle,
	listening,
	error
}

var curr_mode: MODE = MODE.idle
var curr_id: int
var curr_module: Dictionary

func _ready() -> void:
	%KeyBinding.pressed.connect(change_keybind)
	%SpinBox.value_changed.connect(change_amount)
	%CheckBox.toggled.connect(change_percent_mode)

func setup(module: Dictionary, id: int) -> void:
	curr_id = id
	curr_module = module
	
	%KeyBinding.text = OS.get_keycode_string(module.key)
	%SpinBox.value = module.amount
	%SpinBox.suffix = "units"
	
	if module.percent:
		%SpinBox.max_value = 100
		%SpinBox.suffix = "%"
		%CheckBox.button_pressed = true

func change_amount(new_amount: float) -> void:
	Variables.settings.control_modules[curr_id].amount = new_amount
	ResourceSaver.save(Variables.settings)

func change_percent_mode(toggled_on: bool) -> void:
	Variables.settings.control_modules[curr_id].percent = toggled_on
	ResourceSaver.save(Variables.settings)
	
	if toggled_on:
		%SpinBox.suffix = "%"
	else:
		%SpinBox.suffix = "units"

#region Change Keybind
func change_keybind() -> void:
	%KeyBinding.text = "Press any key..."
	curr_mode = MODE.listening
	
	editing_keybind.emit(self)

func force_change_keybind(key: Key) -> void:
	%KeyBinding.text = OS.get_keycode_string(key)
	
	Variables.settings.control_modules[curr_id].key = key
	curr_module.key = key
	ResourceSaver.save(Variables.settings)

func stop_changing_keybind() -> void:
	%KeyBinding.text = OS.get_keycode_string(curr_module.key)
	curr_mode = MODE.idle

func _unhandled_key_input(event: InputEvent) -> void:
	if curr_mode != MODE.listening:
		return
	
	if event is InputEventKey:
		if !event.pressed or event.is_echo():
			return
		
		if event.keycode == curr_module.key:
			curr_mode = MODE.idle
			%KeyBinding.text = OS.get_keycode_string(event.keycode)
			return
		
		var old_key: Key = curr_module.key
		
		if Variables.settings.control_modules[curr_id].key == curr_module.key:
			Variables.settings.control_modules[curr_id].key = event.keycode
		
		ResourceSaver.save(Variables.settings)
		keybind_changed.emit(self, event.keycode, old_key)
		curr_module.key = event.keycode
		%KeyBinding.text = OS.get_keycode_string(event.keycode)
		curr_mode = MODE.idle
#endregion
