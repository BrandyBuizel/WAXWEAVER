extends Node

var _loader: ResourceFormatLoader

func _enter_tree() -> void:
	_loader = preload("res://texture_packer/texture_override_loader.gd").new()
	ResourceLoader.add_resource_format_loader(_loader, true)

func _exit_tree() -> void:
	if _loader != null:
		ResourceLoader.remove_resource_format_loader(_loader)
