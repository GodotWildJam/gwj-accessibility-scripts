@tool
extends EditorPlugin

const SETTINGS_AUTOLOAD := "GWJAccessibilitySettings"
const SETTINGS_SCRIPT := "res://addons/gwj_accessibility_scripts/options/settings_initializer.gd"


func _enter_tree():
	if not ProjectSettings.has_setting("autoload/" + SETTINGS_AUTOLOAD):
		add_autoload_singleton(SETTINGS_AUTOLOAD, SETTINGS_SCRIPT)
		ProjectSettings.save()


func _disable_plugin():
	if ProjectSettings.get_setting("autoload/" + SETTINGS_AUTOLOAD, "") == "*" + SETTINGS_SCRIPT:
		remove_autoload_singleton(SETTINGS_AUTOLOAD)
		ProjectSettings.save()
