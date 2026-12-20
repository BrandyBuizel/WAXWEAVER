extends ResourceFormatLoader

const OVERRIDE_ROOT := "user://texture_overrides" # local folder for texture overrides

func _get_recognized_extensions() -> PackedStringArray:
	return PackedStringArray(["png"])

func _handles_type(type_name: StringName) -> bool:
	return type_name == &"Texture2D"

func _get_resource_type(path: String) -> String:
	if path.get_extension().to_lower() != "png" or not path.begins_with("res://"):
		return ""
	return "Texture2D" if FileAccess.file_exists(_override_path(path)) else ""

# might be redundant but it works
func _load(path: String, _original_path: String, _use_sub_threads: bool, _cache_mode: int) -> Variant:
	var override_path := _override_path(path)

	if not FileAccess.file_exists(override_path):
		return ERR_FILE_UNRECOGNIZED
	
	var image := Image.new()
	var error := image.load(override_path)

	if error != OK:
		push_error("could not load texture override '%s': %s" % [override_path, error_string(error)])
		return error
	return ImageTexture.create_from_image(image)

func _override_path(resource_path: String) -> String:
	return OVERRIDE_ROOT.path_join(resource_path.trim_prefix("res://"))
