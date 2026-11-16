extends Control
class_name UpgradePopup

var selected_city: City

func _ready() -> void:
	%Cancel.pressed.connect(hide)
	%Factory.pressed.connect(_upgrade.bind(City.TYPE.factory))
	%PowerPlant.pressed.connect(_upgrade.bind(City.TYPE.powerplant))
	%Fort.pressed.connect(_upgrade.bind(City.TYPE.fort))
	%Artillery.pressed.connect(_upgrade.bind(City.TYPE.artillery))
	%Destroy.pressed.connect(_destroy)

func _upgrade(type: City.TYPE) -> void:
	selected_city.req_attempt_upgrade.rpc_id(1, type)
	hide()

## (❤️ ω ❤️)
func _destroy() -> void:
	if selected_city.data.ownership == Variables.my_team:
		if selected_city.data.type != City.TYPE.capital:
			selected_city.sync_city.rpc("", selected_city.data.type, -1)
			selected_city.city_manager.recount_troops.rpc()
	
	hide()
