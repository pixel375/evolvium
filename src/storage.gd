extends RefCounted

const SAVE_PATH = "user://organism.save"

static func write(model, path: String = SAVE_PATH) -> Error:
	if model.step_pending:
		return ERR_BUSY
	var temp: String = path + ".tmp"
	var file = FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_var(model.snapshot(), false)
	file.flush()
	var err: Error = file.get_error()
	file.close()
	if err != OK:
		return err
	var absolute: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(path):
		# Do not overwrite a known-good backup with an invalid primary.
		var validator = model.get_script().new()
		if _load_one(validator,path):
			var backup_temp: String = absolute + ".bak.tmp"
			err = DirAccess.copy_absolute(absolute,backup_temp)
			if err != OK:
				return err
			err = DirAccess.rename_absolute(backup_temp,absolute + ".bak")
			if err != OK:
				return err
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(temp), absolute)

static func _load_one(model, path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	# Check the outer Variant length before attempting to decode.
	if file.get_length() < 4:
		file.close()
		return false
	var size: int = file.get_32()
	if size < 4 or size != file.get_length()-4:
		file.close()
		return false
	file.seek(0)
	var data = file.get_var(false)
	file.close()
	return data is Dictionary and model.restore(data)

static func load_into(model, path: String = SAVE_PATH) -> bool:
	return _load_one(model,path) or _load_one(model,path + ".bak")

# Fixed names prevent arbitrary paths from UI input. Main retains legacy path.
static func slot_path(slot: int) -> String:
	match slot:
		0: return SAVE_PATH
		1: return "user://laboratory-a.save"
		2: return "user://laboratory-b.save"
	return ""

static func slot_exists(path: String) -> bool:
	return FileAccess.file_exists(path) or FileAccess.file_exists(path+".bak") or FileAccess.file_exists(path+".tmp") or FileAccess.file_exists(path+".bak.tmp")

static func clone_new(model, destination: String) -> Error:
	if destination.is_empty():
		return ERR_INVALID_PARAMETER
	if slot_exists(destination):
		return ERR_ALREADY_EXISTS
	return write(model,destination)
