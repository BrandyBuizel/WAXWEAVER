extends CanvasLayer

signal closed

const ATLAS_GRID_SIZE := 8 # don't go smaller than 8
const MAX_TEXTURE_SIZE := 64 # grabs mostly everything
const MAX_ATLAS_DIMENSION := 16384 # HD textures maybe later

# paths for texture overrides, staging, and backups
const OVERRIDE_ROOT := "user://texture_overrides"
const STAGING_ROOT := "user://texture_overrides_staging"
const BACKUP_ROOT := "user://texture_overrides_previous"

# texture packer blacklist (high priority)
const EXCLUDED_TEXTURE_PATHS: Array[String] = [
	# remove folders or specific textures
	"res://addons/",
	# achievement icons
	"res://ui_scenes/achievements/",
	# main menu graphics
	"res://ui_scenes/mainMenu/cool.png",
	"res://ui_scenes/mainMenu/creditIcons.png",
	"res://ui_scenes/mainMenu/folder.png",
	"res://ui_scenes/mainMenu/reload.png",
	# additional exclusions can be added below
	"res://items/testBorder.png",
	"res://ui_scenes/creativeMenu/",
	"res://ui_scenes/multiplayer/",
]

# texture packer whitelist (low priority)
const INCLUDE_TEXTURE_PATHS: Array[String] = [
	# exact texture paths or folders ending with `/`
	"res://items/",
	"res://ui_scenes/camera/",
	"res://ui_scenes/mainMenu/logo.png",
	# enemy animations
	"res://object_scenes/entity/enemy_scenes/apparition/sprite.png",
	"res://object_scenes/entity/enemy_scenes/bosses/finalBoss/pupil.png",
	"res://object_scenes/entity/enemy_scenes/bosses/miniboss/robe.png",
	"res://object_scenes/entity/enemy_scenes/bosses/shipBossForest/angry.png",
	"res://object_scenes/entity/enemy_scenes/bosses/shipBossForest/idle.png",
	"res://object_scenes/entity/enemy_scenes/butterfly/spr.png",
	"res://object_scenes/entity/enemy_scenes/cobble/cobble.png",
	"res://object_scenes/entity/enemy_scenes/evilBird/spr.png",
	"res://object_scenes/entity/enemy_scenes/evilBird/stand.png",
	"res://object_scenes/entity/enemy_scenes/flower/sprite.png",
	"res://object_scenes/entity/enemy_scenes/mimic/sprite.png",
	"res://object_scenes/entity/enemy_scenes/mimic/stab.png",
	"res://object_scenes/entity/enemy_scenes/mummyPraffin/praffin.png",
	"res://object_scenes/entity/enemy_scenes/penguin/sprite.png",
	"res://object_scenes/entity/enemy_scenes/praffin/praffin.png",
	"res://object_scenes/entity/enemy_scenes/snowman/sprite.png",
	"res://object_scenes/entity/enemy_scenes/spider/sprite.png",
	# player animations
	"res://object_scenes/player/sprites/fullbody.png",
	"res://object_scenes/player/sprites/layerEye.png",
	"res://object_scenes/player/sprites/layerEyepupilmenu.png",
	"res://object_scenes/player/sprites/layerHandFront.png",
	# additional inclusions can be added below
	"res://ui_scenes/playerHUD/crafting/organizecategory.png",
	"res://ui_scenes/playerHUD/crafting/visibleEyes.png",
]

@onready var status_label: Label = get_node_or_null("UI/Content/Status") as Label
@onready var export_button: Button = $UI/Content/ExportButton
@onready var import_button: Button = $UI/Content/ImportButton
@onready var open_folder_button: Button = $UI/Content/OpenFolderButton
@onready var mouse_icon: Sprite2D = $CursorLayer/MouseIcon

var _fallback_dialog: FileDialog
var _fallback_path_callback: Callable
var _mouse_mode_before_dialog: int = Input.MOUSE_MODE_VISIBLE
var _file_dialog_active := false

func _ready() -> void:
	# disable everything for web builds
	if OS.has_feature("web"):
		export_button.disabled = true
		import_button.disabled = true
		open_folder_button.disabled = true

func _process(_delta: float) -> void:
	mouse_icon.position = get_viewport().get_mouse_position()

func _on_export_button_pressed() -> void:
	_show_native_file_dialog(
		DisplayServer.FILE_DIALOG_MODE_SAVE_FILE,
		"export spritesheet",
		"spritesheet.png", # default name
		_on_export_path_selected
	)

func _on_import_button_pressed() -> void:
	_show_native_file_dialog(
		DisplayServer.FILE_DIALOG_MODE_OPEN_FILE,
		"import spritesheet",
		"",
		_on_import_path_selected
	)

# the in-game file explorer scale pissed me off so i avoid it
func _show_native_file_dialog(mode: DisplayServer.FileDialogMode, dialog_title: String, filename: String, path_callback: Callable) -> void:
	_mouse_mode_before_dialog = Input.get_mouse_mode()
	_file_dialog_active = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	if not DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE):
		_show_fallback_file_dialog(mode, dialog_title, filename, path_callback)
		return

	var parent_window := get_window()
	var native_callback := Callable(self, "_on_file_dialog_completed").bind(path_callback)
	var dialog_error := DisplayServer.file_dialog_show(
		dialog_title,
		OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS),
		filename,
		false,
		mode,
		PackedStringArray(["*.png;png spritesheet;image/png"]),
		native_callback,
		parent_window.get_window_id()
	)
	if dialog_error != OK:
		_restore_mouse_mode()
		_set_status("couldn't open the native file dialog: %s" % error_string(dialog_error).to_lower())

func _show_fallback_file_dialog(mode: DisplayServer.FileDialogMode, dialog_title: String, filename: String, path_callback: Callable) -> void:
	if _fallback_dialog == null:
		_fallback_dialog = FileDialog.new()
		_fallback_dialog.access = FileDialog.ACCESS_FILESYSTEM
		_fallback_dialog.use_native_dialog = false
		_fallback_dialog.size = Vector2i(360, 240)
		_fallback_dialog.filters = PackedStringArray(["*.png ; png spritesheet"])
		_fallback_dialog.file_selected.connect(_on_fallback_file_selected)
		_fallback_dialog.canceled.connect(_on_fallback_file_dialog_cancelled)
		add_child(_fallback_dialog)

	_fallback_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE if mode == DisplayServer.FILE_DIALOG_MODE_SAVE_FILE else FileDialog.FILE_MODE_OPEN_FILE
	_fallback_dialog.title = dialog_title
	_fallback_dialog.current_dir = OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)
	_fallback_dialog.current_file = filename
	_fallback_path_callback = path_callback
	_fallback_dialog.popup_file_dialog()

func _on_fallback_file_selected(selected_path: String) -> void:
	var path_callback := _fallback_path_callback
	_fallback_path_callback = Callable()
	_restore_mouse_mode()
	if path_callback.is_valid():
		path_callback.call(selected_path)

func _on_fallback_file_dialog_cancelled() -> void:
	_fallback_path_callback = Callable()
	_restore_mouse_mode()

func _on_file_dialog_completed(status: bool, selected_paths: PackedStringArray, _selected_filter_index: int, path_callback: Callable) -> void:
	_restore_mouse_mode()
	if status and not selected_paths.is_empty():
		path_callback.call(selected_paths[0])

func _restore_mouse_mode() -> void:
	if not _file_dialog_active:
		return
	_file_dialog_active = false
	Input.set_mouse_mode(_mouse_mode_before_dialog)

func _on_open_folder_button_pressed() -> void:
	var folder_path := ProjectSettings.globalize_path(OVERRIDE_ROOT)
	var make_dir_error := DirAccess.make_dir_recursive_absolute(folder_path)
	if make_dir_error != OK:
		_set_status("couldn't open the texture override folder: %s" % error_string(make_dir_error).to_lower())
		return
	var open_error := OS.shell_open(folder_path) # hail mary play
	if open_error != OK:
		_set_status("couldn't open the texture override folder: %s" % error_string(open_error).to_lower())

func _on_close_button_pressed() -> void:
	closed.emit()
	queue_free()

func _on_export_path_selected(selected_path: String) -> void:
	var atlas_path := selected_path # export directory
	if atlas_path.get_extension().to_lower() != "png":
		atlas_path += ".png"
	_set_status("scanning textures..." if randi_range(0, 1) == 0 else "counting quarks...")

	var result := _build_atlas()
	if not result["ok"]:
		_set_status(result["error"])
		return

	var atlas: Image = result["image"]
	var save_error := atlas.save_png(atlas_path)

	# failure
	if save_error != OK:
		_set_status("could not save the spritesheet: %s" % error_string(save_error).to_lower())
		return

	# success
	_set_status("exported %d of %d game textures!\nedit this .png and do not resize it :D" % [
		result["manifest"]["textures"].size(),
		result["total_texture_count"]
	])

# blacklist step
func _is_texture_excluded(path: String) -> bool:
	for excluded_path in EXCLUDED_TEXTURE_PATHS:
		if _matches_texture_path(path, excluded_path):
			return true
	return false

# whitelist check
func _is_texture_always_included(path: String) -> bool:
	for included_path in INCLUDE_TEXTURE_PATHS:
		if _matches_texture_path(path, included_path):
			return true
	return false

# select whole folders with `/` or exact paths
func _matches_texture_path(path: String, rule: String) -> bool:
	return path == rule or (rule.ends_with("/") and path.begins_with(rule))

func _build_atlas(create_image: bool = true) -> Dictionary:
	# first pass - collect eligible textures
	var paths: Array[String] = []
	var scan_error := _collect_png_paths("res://", paths)
	if scan_error != OK:
		return {"ok": false, "error": "could not scan project textures: %s" % error_string(scan_error).to_lower()}
	paths.sort()

	var assets: Array[Dictionary] = []
	var widest := 0
	for path in paths:
		if _is_texture_excluded(path):
			continue
		var texture := ResourceLoader.load(path)
		if not (texture is Texture2D):
			return {"ok": false, "error": "could not load texture resource: %s" % path}
		var image: Image = texture.get_image()
		if image == null or image.is_empty():
			return {"ok": false, "error": "could not read texture pixels: %s" % path}
		if not _is_texture_always_included(path) and (image.get_width() != image.get_height() or image.get_width() > MAX_TEXTURE_SIZE):
			continue
		image.convert(Image.FORMAT_RGBA8)

		var width := image.get_width()
		var height := image.get_height()
		if width > MAX_ATLAS_DIMENSION or height > MAX_ATLAS_DIMENSION:
			return {"ok": false, "error": "texture exceeds the maximum spritesheet size: %s" % path}
		
		var used_rect := image.get_used_rect()
		var top_offset := used_rect.position.y if used_rect.size != Vector2i.ZERO else 0
		assets.append({
			"path": path,
			"image": image,
			"width": width,
			"height": height,
			"top_offset": top_offset
		})
		widest = maxi(widest, maxi(width, height))

	if assets.is_empty():
		return {"ok": false, "error": "no eligible textures were found :("}

	# dynamic atlas packing to group textures by type 
	assets.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["height"] == b["height"]:
			if a["width"] == b["width"]:
				return a["path"] < b["path"]
			return a["width"] > b["width"]
		return a["height"] > b["height"]
	)

	# group textures by type for better atlas layout like minecraft
	var item_assets: Array[Dictionary] = []
	var block_assets: Array[Dictionary] = []
	var other_assets: Array[Dictionary] = []
	for asset in assets:
		var path: String = asset["path"]
		if path.begins_with("res://items/blocks/"):
			block_assets.append(asset)
		elif path.begins_with("res://items/"):
			item_assets.append(asset)
		else:
			other_assets.append(asset)

	var grouped_assets := {
		"items": item_assets,
		"blocks": block_assets,
		"other": other_assets
	}

	# grow the square atlas until every texture group fits
	var atlas_size := Vector2i.ZERO
	var atlas_dimension := _next_power_of_two(maxi(256, widest))
	while atlas_dimension <= MAX_ATLAS_DIMENSION:
		var regions := _get_group_regions(item_assets, block_assets, other_assets, atlas_dimension)
		if regions["ok"]:
			var group_positions: Dictionary = {}
			var all_groups_fit := true
			for group_name in ["items", "blocks", "other"]:
				var group_textures: Array[Dictionary] = grouped_assets[group_name]
				if group_textures.is_empty():
					continue
				var group_region: Rect2i = regions[group_name]
				var packed_group := _pack_assets(group_textures, group_region.size)
				if not packed_group["ok"]:
					all_groups_fit = false
					break
				group_positions[group_name] = packed_group["positions"]

			if all_groups_fit:
				atlas_size = Vector2i(atlas_dimension, atlas_dimension)
				for group_name in ["items", "blocks", "other"]:
					var group_textures: Array[Dictionary] = grouped_assets[group_name]
					if group_textures.is_empty():
						continue
					var group_region: Rect2i = regions[group_name]
					var positions: Array[Vector2i] = group_positions[group_name]
					for i in range(group_textures.size()):
						group_textures[i]["x"] = group_region.position.x + positions[i].x
						group_textures[i]["y"] = group_region.position.y + positions[i].y
				break
		atlas_dimension *= 2

	# edge case error handling
	if atlas_size == Vector2i.ZERO:
		return {"ok": false, "error": "textures exceed the maximum spritesheet size (%d x %d)." % [MAX_ATLAS_DIMENSION, MAX_ATLAS_DIMENSION]}

	var atlas: Image
	if create_image:
		atlas = Image.create(atlas_size.x, atlas_size.y, false, Image.FORMAT_RGBA8)
	
	var texture_entries: Array[Dictionary] = []
	var ordered_assets: Array[Dictionary] = []
	
	ordered_assets.append_array(item_assets)
	ordered_assets.append_array(block_assets)
	ordered_assets.append_array(other_assets)
	
	for asset in ordered_assets:
		var width: int = asset["width"]
		var height: int = asset["height"]
		var top_offset: int = asset["top_offset"]
		var position := Vector2i(asset["x"], asset["y"])
		if create_image:
			if top_offset == 0:
				atlas.blit_rect(asset["image"], Rect2i(0, 0, width, height), position)
			else:
				atlas.blit_rect(
					asset["image"],
					Rect2i(0, top_offset, width, height - top_offset),
					position
				)
				atlas.blit_rect(
					asset["image"],
					Rect2i(0, 0, width, top_offset),
					position + Vector2i(0, height - top_offset)
				)
		texture_entries.append({
			"path": asset["path"],
			"x": position.x,
			"y": position.y,
			"width": width,
			"height": height,
			"top_offset": top_offset
		})

	var result := {
		"ok": true,
		"total_texture_count": paths.size(),
		"manifest": {
			"atlas_size": [atlas_size.x, atlas_size.y],
			"textures": texture_entries
		}
	}
	if create_image:
		result["image"] = atlas
	return result

func _get_group_regions(item_assets: Array[Dictionary], block_assets: Array[Dictionary], other_assets: Array[Dictionary], dimension: int) -> Dictionary:
	# reserve regions for grouping
	var group_areas := {"items": 0, "blocks": 0, "other": 0}
	var max_widths := {"items": 0, "blocks": 0, "other": 0}
	var max_heights := {"items": 0, "blocks": 0, "other": 0}
	var grouped_assets := {
		"items": item_assets,
		"blocks": block_assets,
		"other": other_assets
	}

	for group_name in grouped_assets:
		var group_textures: Array[Dictionary] = grouped_assets[group_name]
		for asset in group_textures:
			var width: int = asset["width"]
			var height: int = asset["height"]
			group_areas[group_name] += width * height
			max_widths[group_name] = maxi(max_widths[group_name], width)
			max_heights[group_name] = maxi(max_heights[group_name], height)

	var total_area: int = group_areas["items"] + group_areas["blocks"] + group_areas["other"]
	var bottom_area: int = group_areas["items"] + group_areas["blocks"]
	if total_area == 0:
		return {"ok": false}

	var other_height := 0
	var bottom_height := dimension
	if group_areas["other"] > 0 and bottom_area > 0:
		var minimum_other_height: int = _align_up(max_heights["other"], ATLAS_GRID_SIZE)
		var minimum_bottom_height: int = _align_up(maxi(max_heights["items"], max_heights["blocks"]), ATLAS_GRID_SIZE)
		if minimum_other_height + minimum_bottom_height > dimension:
			return {"ok": false}
		other_height = clampi(
			_align_down(roundi(float(dimension) * group_areas["other"] / total_area), ATLAS_GRID_SIZE),
			minimum_other_height,
			dimension - minimum_bottom_height
		)
		bottom_height = dimension - other_height
	elif group_areas["other"] > 0:
		other_height = dimension
		bottom_height = 0

	var item_width := 0
	var block_width := dimension
	if group_areas["items"] > 0 and group_areas["blocks"] > 0:
		var minimum_item_width: int = _align_up(max_widths["items"], ATLAS_GRID_SIZE)
		var minimum_block_width: int = _align_up(max_widths["blocks"], ATLAS_GRID_SIZE)

		# this might be super redundant but it works
		if minimum_item_width + minimum_block_width > dimension:
			return {"ok": false}
		item_width = clampi(
			_align_down(roundi(float(dimension) * group_areas["items"] / bottom_area), ATLAS_GRID_SIZE),
			minimum_item_width,
			dimension - minimum_block_width
		)
		block_width = dimension - item_width
	elif group_areas["items"] > 0:
		item_width = dimension
		block_width = 0
	elif group_areas["blocks"] > 0:
		item_width = 0
		block_width = dimension
	else:
		bottom_height = 0

	return {
		"ok": true,
		"items": Rect2i(Vector2i(0, other_height), Vector2i(item_width, bottom_height)),
		"blocks": Rect2i(Vector2i(item_width, other_height), Vector2i(block_width, bottom_height)),
		"other": Rect2i(Vector2i.ZERO, Vector2i(dimension, other_height))
	}

func _pack_assets(assets: Array[Dictionary], region_size: Vector2i) -> Dictionary:
	# pack starting from top-left in an 8px grid
	var positions: Array[Vector2i] = []
	var x := 0
	var y := 0
	var row_height := 0

	for asset in assets:
		var width: int = asset["width"]
		var height: int = asset["height"]
		x = _align_up(x, ATLAS_GRID_SIZE)
		if x + width > region_size.x:
			x = 0
			y = _align_up(y + row_height, ATLAS_GRID_SIZE)
			row_height = 0
		if y + height > region_size.y:
			return {"ok": false}
		positions.append(Vector2i(x, y))
		x += width
		row_height = maxi(row_height, height)

	return {"ok": true, "positions": positions}

func _collect_png_paths(directory_path: String, output: Array[String]) -> Error:
	var directory := DirAccess.open(directory_path)
	if directory == null:
		return DirAccess.get_open_error()

	var subdirectories := directory.get_directories()
	subdirectories.sort()
	for subdirectory in subdirectories:
		if subdirectory.begins_with("."):
			continue
		var nested_error := _collect_png_paths(directory_path.path_join(subdirectory), output)
		if nested_error != OK:
			return nested_error

	for file_name in directory.get_files():
		if file_name.get_extension().to_lower() == "png":
			output.append(directory_path.path_join(file_name))
	return OK

# import path before slicing the atlas into `texture_overrides`
func _on_import_path_selected(atlas_path: String) -> void:
	_set_status("loading texture path map...")
	var manifest_result := _load_import_manifest(atlas_path)
	if not manifest_result["ok"]:
		_set_status(manifest_result["error"])
		return
	var manifest: Dictionary = manifest_result["manifest"]
	var validation_error := _validate_manifest(manifest)
	if validation_error != "":
		_set_status(validation_error)
		return

	var atlas := Image.new()
	var image_error := atlas.load(atlas_path)
	if image_error != OK:
		_set_status("could not load the edited spritesheet: %s" % error_string(image_error).to_lower())
		return
	var expected_size: Array = manifest["atlas_size"]
	if atlas.get_width() != expected_size[0] or atlas.get_height() != expected_size[1]:
		_set_status("spritesheet dimensions do not match")
		return

	var install_error := _install_overrides(manifest, atlas)
	if install_error != OK:
		_set_status("could not install texture overrides: %s" % error_string(install_error).to_lower())
		return
	_set_status("installed %d texture overrides!\nrestart the game to apply them" % manifest["textures"].size())

# https://www.youtube.com/watch?v=OYQDnV092hI
func _load_import_manifest(atlas_path: String) -> Dictionary:
	var jason_path := atlas_path.get_basename() + ".json"
	if not FileAccess.file_exists(jason_path):
		var build_result := _build_atlas(false)
		if not build_result["ok"]:
			return build_result
		return {"ok": true, "manifest": build_result["manifest"]}

	var manifest_file := FileAccess.open(jason_path, FileAccess.READ)
	if manifest_file == null:
		return {"ok": false, "error": "could not open the adjacent texture path map: %s" % jason_path}

	var json := JSON.new()
	var parse_error := json.parse(manifest_file.get_as_text())
	if parse_error != OK:
		return {
			"ok": false,
			"error": "could not parse the adjacent texture path map at line %d: %s" % [json.get_error_line(), json.get_error_message().to_lower()]
		}
	if not (json.data is Dictionary):
		return {"ok": false, "error": "invalid texture path map"}
	return {"ok": true, "manifest": json.data}

# status text refresh
func _set_status(message: String) -> void:
	if is_instance_valid(status_label):
		status_label.text = message
	else:
		print(message)

func _validate_manifest(manifest: Dictionary) -> String:
	var atlas_size: Variant = manifest.get("atlas_size")
	var textures: Variant = manifest.get("textures")

	if not (atlas_size is Array) or atlas_size.size() != 2 or not (textures is Array):
		return "invalid texture path map"
	if not _is_integer_number(atlas_size[0]) or not _is_integer_number(atlas_size[1]) or atlas_size[0] < 1 or atlas_size[1] < 1:
		return "invalid atlas dimensions"
	if atlas_size[0] > MAX_ATLAS_DIMENSION or atlas_size[1] > MAX_ATLAS_DIMENSION or textures.is_empty() or textures.size() > 10000:
		return "atlas size or texture count is outside supported limits"
	
	var declared_texture_count: Variant = manifest.get("texture_count", textures.size())
	if not _is_integer_number(declared_texture_count) or declared_texture_count != textures.size():
		return "texture count mismatch"

	var seen_paths: Dictionary = {}
	for entry in textures:
		if not (entry is Dictionary):
			return "invalid texture entry"
		
		var path: Variant = entry.get("path")
		var x: Variant = entry.get("x")
		var y: Variant = entry.get("y")
		var width: Variant = entry.get("width")
		var height: Variant = entry.get("height")
		var top_offset: Variant = entry.get("top_offset", 0)
		
		if not (path is String) or not path.begins_with("res://") or path.contains("\\") or path.contains("/../") or path.ends_with("/..") or path.get_extension().to_lower() != "png":
			return "invalid texture path"
		if seen_paths.has(path):
			return "duplicate texture path: %s" % path
		seen_paths[path] = true
		if not _is_integer_number(x) or not _is_integer_number(y) or not _is_integer_number(width) or not _is_integer_number(height) or not _is_integer_number(top_offset):
			return "invalid coordinates: %s" % path
		if x < 0 or y < 0 or width < 1 or height < 1 or x + width > atlas_size[0] or y + height > atlas_size[1]:
			return "texture is outside atlas bounds: %s" % path
		if top_offset < 0 or top_offset >= height:
			return "invalid texture alignment: %s" % path
		if not FileAccess.file_exists(path):
			return "texture override not found: %s" % path
	return ""

func _is_integer_number(value: Variant) -> bool:
	if value is int:
		return true
	return value is float and not is_nan(value) and not is_inf(value) and floor(value) == value

# slices the spritesheet according to the .json
func _install_overrides(manifest: Dictionary, atlas: Image) -> Error:
	# `texture_overrides` folders
	var staging_path := ProjectSettings.globalize_path(STAGING_ROOT) # temp
	var live_path := ProjectSettings.globalize_path(OVERRIDE_ROOT) # in-game
	var backup_path := ProjectSettings.globalize_path(BACKUP_ROOT) # previous
	
	var cleanup_error := _remove_tree(staging_path)
	if cleanup_error != OK:
		return cleanup_error

	for entry in manifest["textures"]:
		var relative_path: String = entry["path"].trim_prefix("res://")
		var staged_file := staging_path.path_join(relative_path)
		var mkdir_error := DirAccess.make_dir_recursive_absolute(staged_file.get_base_dir())
		if mkdir_error != OK:
			_remove_tree(staging_path)
			return mkdir_error
		
		var region := atlas.get_region(Rect2i(int(entry["x"]), int(entry["y"]), int(entry["width"]), int(entry["height"])))
		var top_offset := int(entry.get("top_offset", 0))
		if top_offset > 0:
			var restored_region := Image.create(int(entry["width"]), int(entry["height"]), false, Image.FORMAT_RGBA8)
			restored_region.blit_rect(
				region,
				Rect2i(0, 0, int(entry["width"]), int(entry["height"]) - top_offset),
				Vector2i(0, top_offset)
			)
			restored_region.blit_rect(
				region,
				Rect2i(0, int(entry["height"]) - top_offset, int(entry["width"]), top_offset),
				Vector2i.ZERO
			)
			region = restored_region
		var save_error := region.save_png(staged_file)
		if save_error != OK:
			_remove_tree(staging_path)
			return save_error

	cleanup_error = _remove_tree(backup_path)
	if cleanup_error != OK:
		_remove_tree(staging_path)
		return cleanup_error

	# saves the previous overrides in case the user wants to revert
	var had_live_overrides := DirAccess.dir_exists_absolute(live_path)
	if had_live_overrides:
		var backup_error := DirAccess.rename_absolute(live_path, backup_path)
		if backup_error != OK:
			_remove_tree(staging_path)
			return backup_error

	var install_error := DirAccess.rename_absolute(staging_path, live_path)
	if install_error != OK:
		if had_live_overrides:
			DirAccess.rename_absolute(backup_path, live_path)
		_remove_tree(staging_path)
		return install_error
	
	return OK #end slice'n'dice

func _remove_tree(absolute_path: String) -> Error:
	if not DirAccess.dir_exists_absolute(absolute_path):
		return OK
	var directory := DirAccess.open(absolute_path)
	if directory == null:
		return DirAccess.get_open_error()
	for subdirectory in directory.get_directories():
		var remove_error := _remove_tree(absolute_path.path_join(subdirectory))
		if remove_error != OK:
			return remove_error
	for file_name in directory.get_files():
		var remove_error := DirAccess.remove_absolute(absolute_path.path_join(file_name))
		if remove_error != OK:
			return remove_error
	directory = null
	return DirAccess.remove_absolute(absolute_path)

# future proof for modders (no reason not to have this, honestly)
func _next_power_of_two(value: int) -> int:
	var result := 1
	while result < value:
		result *= 2
	return result

func _align_up(value: int, alignment: int) -> int:
	return ceili(float(value) / alignment) * alignment

func _align_down(value: int, alignment: int) -> int:
	return floori(float(value) / alignment) * alignment
