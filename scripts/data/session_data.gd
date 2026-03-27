class_name SessionData
extends Resource

## A complete stimulation session -- metadata + ordered sequence of steps.

@export var id: String = ""
@export var title: String = ""
@export var description: String = ""
@export var category: String = "General"
@export var icon_name: String = "waves"
@export var accent_color: Color = Globals.COL_PRIMARY
@export var steps: Array[SessionStep] = []


func get_total_duration() -> float:
  var total: float = 0.0
  for step: SessionStep in steps:
    total += step.duration_sec
  return total


func get_duration_string() -> String:
  var total_secs: int = int(get_total_duration())
  var minutes: int = total_secs / 60
  var seconds: int = total_secs % 60
  if minutes > 0:
    return "%d min %d sec" % [minutes, seconds]
  return "%d sec" % seconds


func get_step_durations() -> PackedFloat64Array:
  var durations: PackedFloat64Array = PackedFloat64Array()
  for step: SessionStep in steps:
    durations.append(step.duration_sec)
  return durations
