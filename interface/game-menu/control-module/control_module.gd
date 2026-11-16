extends Control
class_name ControlModule

var curr_key: Key
var curr_amount: int
var is_percentage: bool

#func _ready() -> void:
	#%EditKeybind.pressed.connect()

func setup(key: Key, amount: int, percent: bool) -> void:
	curr_key = key
	curr_amount = amount
	is_percentage = percent
	
	%Amount.text = str(amount)
	if percent:
		#%SelectionAmount.show()
		%Amount.text = str(amount) + "%"
	
	%Keybind.text = OS.get_keycode_string(key)

func change_selection_amount(total_amount: int) -> void:
	if !is_percentage:
		return
	
	if total_amount != 0:
		%SelectionAmount.text = str(ceili(total_amount * (curr_amount / 100.0)))
	else:
		%SelectionAmount.text = "Select Troops"

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and !event.is_echo():
		if event.keycode == curr_key:
			InterfaceManager.shake_a_little(self, 1)
