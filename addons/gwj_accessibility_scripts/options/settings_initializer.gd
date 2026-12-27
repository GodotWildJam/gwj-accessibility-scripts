class_name GWJSettingsInitializer
extends Node

## Restore built-in audio and input preferences before the first game scene.

const AUDIO_CONFIG_SECTION = "Audio"
const MUTE_BUS_PREFIX = "%sMute"
const INPUT_CONFIG_SECTION = "Input"

static var _original_bus_volumes: Dictionary[StringName, float] = {}


## The saved volume is a multiplier of the original bus volume, not of
## a previously restored or adjusted volume. Option menus share this baseline.
static func original_bus_volume(bus_name: StringName) -> float:
	if not _original_bus_volumes.has(bus_name):
		var bus_index := AudioServer.get_bus_index(bus_name)
		_original_bus_volumes[bus_name] = db_to_linear(AudioServer.get_bus_volume_db(bus_index))
	return _original_bus_volumes[bus_name]


func _ready() -> void:
	for bus_index in AudioServer.get_bus_count():
		var bus_name := AudioServer.get_bus_name(bus_index)
		if Config.has_section_key(AUDIO_CONFIG_SECTION, bus_name):
			var volume = Config.get_config(AUDIO_CONFIG_SECTION, bus_name)
			if (volume is float or volume is int) and is_finite(float(volume)) and volume >= 0.0:
				AudioServer.set_bus_volume_db(bus_index, linear_to_db(volume * original_bus_volume(bus_name)))

		var mute_key := MUTE_BUS_PREFIX % bus_name
		if Config.has_section_key(AUDIO_CONFIG_SECTION, mute_key):
			var muted = Config.get_config(AUDIO_CONFIG_SECTION, mute_key)
			if muted is bool:
				AudioServer.set_bus_mute(bus_index, muted)

	for action in Config.get_section_keys(INPUT_CONFIG_SECTION):
		if not InputMap.has_action(action):
			continue
		var event = Config.get_config(INPUT_CONFIG_SECTION, action)
		if event is InputEvent:
			InputMap.action_erase_events(action)
			InputMap.action_add_event(action, event)
