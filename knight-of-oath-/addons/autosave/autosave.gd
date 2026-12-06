@tool
extends EditorPlugin

var timer: Timer

func _enter_tree():
    timer = Timer.new()
    timer.wait_time = 60.0
    timer.autostart = true
    timer.timeout.connect(_save)
    add_child(timer)

func _exit_tree():
    if timer:
        timer.queue_free()

func _save():
    EditorInterface.save_all_scenes()
    print("Autosaved")