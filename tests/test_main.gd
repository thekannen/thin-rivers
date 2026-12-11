extends Reference
# Tests for thin-rivers/main.gd against stand-ins for Wonderdraft's objects.

const Main = preload("res://thin-rivers/main.gd")


class FakeSlider:
	extends Reference
	var calls = []

	func update_min_max(min_value, max_value):
		calls.append([min_value, max_value])


class FakeHolder:
	# Stands in for the editor, its contextual panel and the river panel:
	# each only needs one property.
	extends Reference
	var context_panel = null
	var river_panel = null
	var brush_size = null


class FakeRiverTool:
	extends Reference
	var min_size = 2
	var max_size = 16


class FakeCanvas:
	extends Reference
	var river_tool = FakeRiverTool.new()


class FakeGlobal:
	extends Reference
	var canvas = null
	var editor = null


func _editor(slider):
	var river_panel = FakeHolder.new()
	river_panel.brush_size = slider
	var panel = FakeHolder.new()
	panel.river_panel = river_panel
	var editor = FakeHolder.new()
	editor.context_panel = panel
	return editor


func _world():
	var g = FakeGlobal.new()
	g.canvas = FakeCanvas.new()
	g.editor = _editor(FakeSlider.new())
	return g


func _slider(g):
	return g.editor.context_panel.river_panel.brush_size


func test_lowers_tool_and_slider_minimum(t):
	var g = _world()
	var m = Main.new()
	t.ok(m.check(g), "applied")
	t.eq(g.canvas.river_tool.min_size, 1, "tool minimum")
	t.eq(_slider(g).calls, [[1, 16]], "slider limits")
	m.free()


func test_no_canvas_does_nothing(t):
	var g = FakeGlobal.new()
	var m = Main.new()
	t.ok(not m.check(g), "nothing to apply")
	m.free()


func test_same_canvas_applies_once(t):
	var g = _world()
	var m = Main.new()
	m.check(g)
	t.ok(not m.check(g), "second call skipped")
	t.eq(_slider(g).calls.size(), 1, "slider set once")
	m.free()


func test_new_canvas_applies_again(t):
	var g = _world()
	var m = Main.new()
	m.check(g)
	g.canvas = FakeCanvas.new()
	g.editor = _editor(FakeSlider.new())
	t.ok(m.check(g), "applied to the new map")
	t.eq(g.canvas.river_tool.min_size, 1, "new tool minimum")
	m.free()


func test_waits_for_the_slider(t):
	var g = _world()
	var slider = _slider(g)
	g.editor.context_panel.river_panel.brush_size = null
	var m = Main.new()
	t.ok(not m.check(g), "not yet")
	t.eq(g.canvas.river_tool.min_size, 2, "tool untouched until the slider is there")
	g.editor.context_panel.river_panel.brush_size = slider
	t.ok(m.check(g), "applied once the slider appears")
	t.eq(slider.calls, [[1, 16]], "slider limits")
	m.free()


func test_gives_up_after_waiting(t):
	var g = _world()
	g.editor = null
	var m = Main.new()
	for i in range(Main.PANEL_WAIT_FRAMES):
		m.check(g)
	g.editor = _editor(FakeSlider.new())
	t.ok(not m.check(g), "stopped trying on this canvas")
	t.eq(g.canvas.river_tool.min_size, 2, "tool untouched")
	m.free()


func test_keeps_a_smaller_minimum(t):
	var g = _world()
	g.canvas.river_tool.min_size = 0.5
	var m = Main.new()
	m.check(g)
	t.eq(g.canvas.river_tool.min_size, 0.5, "not raised")
	t.eq(_slider(g).calls, [[0.5, 16]], "slider follows the tool")
	m.free()


func test_canvas_without_river_tool(t):
	var g = _world()
	g.canvas.river_tool = null
	var m = Main.new()
	t.ok(not m.check(g), "nothing to apply")
	m.free()
