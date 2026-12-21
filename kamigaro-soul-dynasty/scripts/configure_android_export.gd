extends SceneTree

func _initialize() -> void:
	var settings := EditorInterface.get_editor_settings()
	settings.set_setting("export/android/java_sdk_path", OS.get_environment("JAVA_HOME"))
	settings.set_setting("export/android/android_sdk_path", OS.get_environment("ANDROID_HOME"))
	settings.set_setting("export/android/debug_keystore", OS.get_environment("GODOT_ANDROID_KEYSTORE_DEBUG_PATH"))
	settings.set_setting("export/android/debug_keystore_user", OS.get_environment("GODOT_ANDROID_KEYSTORE_DEBUG_USER"))
	settings.set_setting("export/android/debug_keystore_pass", OS.get_environment("GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD"))
	settings.save()
	print("Android export paths configured from CI environment.")
	quit()
