extends RefCounted
class_name UuidSource
## Random version-4 UUIDs for telemetry IDs. Random bytes only, never derived from the
## device (`ADR-0003`).

var _crypto := Crypto.new()


## Returns a new UUID such as "3f2b8c1e-9a4d-4e7f-b6a2-0c5d8e1f2a3b".
func next() -> String:
	var bytes := _crypto.generate_random_bytes(16)
	bytes[6] = (bytes[6] & 0x0f) | 0x40  # version 4
	bytes[8] = (bytes[8] & 0x3f) | 0x80  # RFC 4122 variant
	var hex := bytes.hex_encode()
	return (
		"%s-%s-%s-%s-%s"
		% [
			hex.substr(0, 8),
			hex.substr(8, 4),
			hex.substr(12, 4),
			hex.substr(16, 4),
			hex.substr(20, 12)
		]
	)
