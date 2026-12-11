extends Node
# Thin Rivers: lets the river tool draw rivers 1 px wide, below its usual
# 2 px minimum.
#
# The river tool keeps its smallest width in `min_size`. The river panel's
# Size slider copies that value as its minimum when the editor is built, and
# the mouse-wheel width shortcut stops at it. Wonderdraft builds a new canvas
# and editor each time a map opens, so this mod watches for a new canvas and
# lowers both again. Rivers are painted into the map as pixels when finished,
# so a map keeps its thin rivers without this mod.

const MIN_WIDTH = 1
# Frames to wait for the river panel after a new canvas appears, before
# giving up on this canvas (about five seconds at 60 frames a second).
const PANEL_WAIT_FRAMES = 300

var _done_canvas = 0  # instance id of the canvas already handled
var _waiting_canvas = 0
var _waited = 0


# No _cartouche_init: Cartouche calls it before adding this node to the
# tree, where an absolute path such as /root/global can't be looked up.
func _ready():
	if not has_node("/root/global"):
		print("thin-rivers: Wonderdraft's globals are missing; not starting")
		set_process(false)
		return
	set_process(true)


func _process(delta):
	check(get_node("/root/global"))


# Applies the lower minimum once to each new canvas. Returns true when this
# call applied it. `global` is Wonderdraft's global autoload (or a stand-in).
func check(global):
	var canvas = global.get("canvas")  # gd30-ok: Object.get
	if canvas == null:
		return false
	var id = canvas.get_instance_id()
	if id == _done_canvas:
		return false
	if id != _waiting_canvas:
		_waiting_canvas = id
		_waited = 0
	if apply(canvas, global.get("editor")):  # gd30-ok: Object.get
		_done_canvas = id
		return true
	_waited += 1
	if _waited >= PANEL_WAIT_FRAMES:
		print("thin-rivers: the river tool or its Size slider was not found; rivers keep their usual minimum")
		_done_canvas = id
	return false


# Lowers the river tool's minimum width and the Size slider's minimum.
# Returns false if either isn't there yet.
func apply(canvas, editor):
	var river = canvas.get("river_tool")  # gd30-ok: Object.get
	if river == null:
		return false
	var min_size = river.get("min_size")  # gd30-ok: Object.get
	var max_size = river.get("max_size")  # gd30-ok: Object.get
	if min_size == null or max_size == null:
		return false
	var slider = size_slider(editor)
	if slider == null:
		return false
	if min_size > MIN_WIDTH:
		river.min_size = MIN_WIDTH
	slider.update_min_max(river.min_size, max_size)
	return true


# The river panel's Size slider, reached through the editor's own
# references: editor.context_panel.river_panel.brush_size.
func size_slider(editor):
	if editor == null:
		return null
	var panel = editor.get("context_panel")  # gd30-ok: Object.get
	if panel == null:
		return null
	var river_panel = panel.get("river_panel")  # gd30-ok: Object.get
	if river_panel == null:
		return null
	var slider = river_panel.get("brush_size")  # gd30-ok: Object.get
	if slider == null or not slider.has_method("update_min_max"):
		return null
	return slider
