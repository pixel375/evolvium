extends RefCounted

const SAVE_PATH = "user://organism.save"

static func write(model, path: String = SAVE_PATH) -> Error:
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
		err = DirAccess.copy_absolute(absolute, absolute + ".bak")
		if err != OK:
			return err
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(temp), absolute)

static func load_into(model, path: String = SAVE_PATH) -> bool:
	for candidate in [path, path + ".bak"]:
		if not FileAccess.file_exists(candidate):
			continue
		var file = FileAccess.open(candidate, FileAccess.READ)
		if file == null:
			continue
		# Never deserialize objects.
		var data = file.get_var(false)
		file.close()
		if data is Dictionary and model.restore(data):
			return true
	return false
