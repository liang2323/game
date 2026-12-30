extends SceneTree

func _initialize() -> void:
	var C = load("res://content_catalog.gd")
	var errs: Array = C.check_static()
	if not errs.is_empty():
		push_error("content catalog static mismatches: %s" % str(errs))
		quit(1)
		return
	var all: Array = C.catalog({})
	var kinds := {}
	for e in all:
		kinds[e.kind] = int(kinds.get(e.kind, 0)) + 1
	print("CATALOG_COUNTS ", kinds)
	print("ROOT_AT_START ", C.root_system_unlocked({"stage": 0}), " REVEAL_AT_START ", C.root_revealed({"reveal": 0, "root": 1}), " MERIDIAN_NO_MASTER ", C.meridians_unlocked({"master": ""}))
	print("CONTENT_CATALOG_OK")
	quit(0)
