extends RefCounted
class_name SteadyClock
## Milliseconds from a steady clock, for telemetry's `t_ms`. Never wall-clock time
## (`design/telemetry.md`). Lives in data/, because the core reads no clock (core-rule 9).


func now_ms() -> int:
	return Time.get_ticks_msec()
