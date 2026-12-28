# Ways to reach other computers. Each kind sends and receives whole messages and looks the same to NetPlay:
#   state        "opening", "open" or "closed", with the reason in problem
#   poll()       new messages as [who, message]. {"t": "_left"} means that player's connection closed
#   send(to, message, sure)   to "" sends to everyone. sure means it must arrive
# The host is called "host"; everyone else has a name the link gives them.
class_name Links
extends RefCounted


class Link:
	var state := "opening"
	var problem := ""
	var hosting := false
	var rate := 46.0 # how many times a second the match is sent

	func poll() -> Array:
		return []

	func send(_to: String, _msg: Dictionary, _sure := true) -> void:
		pass

	func close() -> void:
		state = "closed"


# straight to the other computer: home networks, Hamachi, Radmin and the like
class Lan extends Link:
	const PORT := 7777
	var peer := ENetMultiplayerPeer.new()
	var port := PORT
	var _in: Array = []

	func host() -> void:
		hosting = true
		for i in 20:
			port = PORT + i
			if peer.create_server(port, 7) == OK:
				state = "open"
				peer.peer_disconnected.connect(func(id): _in.append([str(id), {"t": "_left"}]))
				return
			peer = ENetMultiplayerPeer.new()
		state = "closed"
		problem = "Could not start hosting. Another program may be using the network ports 7777 to 7796."

	func join(address: String, to_port: int) -> void:
		if peer.create_client(address, to_port) != OK:
			state = "closed"
			problem = "That address does not work. Check it with the host."

	func poll() -> Array:
		if state == "closed":
			return []
		peer.poll()
		if not hosting:
			var s := peer.get_connection_status()
			if state == "opening" and s == MultiplayerPeer.CONNECTION_CONNECTED:
				state = "open"
			elif s == MultiplayerPeer.CONNECTION_DISCONNECTED:
				problem = "Nothing answered at that address. Check it, and that your friend is hosting. Their firewall must allow Finfrag, on public networks too if you use Hamachi." if state == "opening" else "Lost the connection to the match."
				state = "closed"
				return []
		while peer.get_available_packet_count() > 0:
			var from := peer.get_packet_peer()
			var m = Links.unpack(peer.get_packet())
			if m != null:
				_in.append([str(from) if hosting else "host", m])
		var o := _in
		_in = []
		return o

	func send(to: String, msg: Dictionary, sure := true) -> void:
		if state != "open":
			return
		peer.transfer_mode = MultiplayerPeer.TRANSFER_MODE_RELIABLE if sure else MultiplayerPeer.TRANSFER_MODE_UNRELIABLE
		peer.set_target_peer(1 if to == "host" else (0 if to == "" else int(to)))
		peer.put_packet(var_to_bytes(msg))

	func close() -> void:
		if state == "open":
			peer.poll()
		peer.close()
		state = "closed"


# through your own free room service on Cloudflare, by room code
class Room extends Link:
	const LETTERS := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
	const WHY := {"none": "No open match has that code. Check it with the host.", "full": "That match is full.", "taken": "Could not get a room code. Try again.", "bad": "Could not get a room code. Try again."}
	var ws := WebSocketPeer.new()
	var base := ""
	var code := ""
	var others := {}
	var _key := ""
	var _born := 0
	var _ping := 0
	var _retry := 0

	func _init() -> void:
		rate = 20.0

	func host(address: String) -> void:
		hosting = true
		base = address
		var b := Crypto.new().generate_random_bytes(21)
		for i in 5:
			code += LETTERS[b[i] % 32]
		_key = b.slice(5).hex_encode()
		_dial()

	func join(address: String, room: String) -> void:
		base = address
		code = room
		_dial()

	func _dial() -> void:
		ws = WebSocketPeer.new()
		ws.inbound_buffer_size = 1 << 20
		ws.outbound_buffer_size = 1 << 20
		ws.handshake_headers = PackedStringArray(["Origin: " + base])
		_born = Time.get_ticks_msec()
		var url := base.replace("https://", "wss://").replace("http://", "ws://") + "/room/" + code + ("?key=" + _key if hosting else "")
		if ws.connect_to_url(url) != OK:
			_fail("Could not reach the online service. Check the address and your internet connection.")

	func _fail(why: String) -> void:
		state = "closed"
		problem = why

	func poll() -> Array:
		if state == "closed":
			return []
		var now := Time.get_ticks_msec()
		if _retry > 0:
			if now > _retry:
				_retry = 0
				_dial()
			return []
		ws.poll()
		var o := []
		while ws.get_ready_state() != WebSocketPeer.STATE_CONNECTING and ws.get_available_packet_count() > 0:
			var text := ws.get_packet().get_string_from_utf8()
			if text == "pong":
				continue
			var m = JSON.parse_string(text)
			if m is Dictionary:
				_got(m, o)
		if ws.get_ready_state() == WebSocketPeer.STATE_CLOSED and state != "closed":
			if state == "open" and hosting: # the same room can be taken up again with the same key
				_retry = now + 1500
			else:
				_fail("Could not reach the online service. Check the address and your internet connection." if state == "opening" else "Lost the connection to the match.")
		elif state == "opening" and now - _born > 12000:
			ws.close()
			_fail("The online service did not answer. Try again in a moment.")
		if state == "open" and now - _ping > 30000 and ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
			_ping = now
			ws.send_text("ping")
		return o

	func _got(m: Dictionary, o: Array) -> void:
		if m.has("s"):
			match str(m.s):
				"hi":
					state = "open"
				"peer":
					others[str(m.id)] = true
				"bye":
					others.erase(str(m.id))
					o.append([str(m.id), {"t": "_left"}])
				_:
					_fail(WHY.get(str(m.s), "The online service refused. Try again."))
		elif m.get("d") is Dictionary:
			var d: Dictionary = m.d
			if d.get("g") is String:
				var got = Links.unpack(Marshalls.base64_to_raw(d.g).decompress_dynamic(1 << 18, FileAccess.COMPRESSION_DEFLATE))
				if got != null:
					o.append([str(m.get("from", "host")), got])
			elif d.has("o") and not hosting:
				_fail("That match runs on the browser version of Finfrag. Both of you need the same version.")

	func send(to: String, msg: Dictionary, _sure := true) -> void:
		if state != "open" or ws.get_ready_state() != WebSocketPeer.STATE_OPEN:
			return
		var d := {"g": Marshalls.raw_to_base64(var_to_bytes(msg).compress(FileAccess.COMPRESSION_DEFLATE))}
		for id in (others.keys() if to == "" else [to]):
			ws.send_text(JSON.stringify({"to": id, "d": d}))

	func close() -> void:
		ws.close()
		state = "closed"


# several matches inside one program, for the tests. delay is in seconds each way
class Loop extends Link:
	var ends := {} # name: link
	var name := "host"
	var delay := 0.04
	var clock := [0.0]
	var lose := 0.0 # share of messages lost when they do not have to arrive
	var bytes := 0
	var _wait: Array = []

	func _init(host_end: Loop = null, who := "host") -> void:
		state = "open"
		name = who
		if host_end == null:
			hosting = true
			ends = {}
		else:
			clock = host_end.clock
			host_end.ends[who] = self
			ends = {"host": host_end}

	func poll() -> Array:
		var o := []
		while not _wait.is_empty() and _wait[0][0] <= clock[0]:
			var w: Array = _wait.pop_front()
			var m = Links.unpack(w[2])
			if m != null:
				o.append([w[1], m])
		return o

	func send(to: String, msg: Dictionary, sure := true) -> void:
		var raw := var_to_bytes(msg)
		for id in (ends.keys() if to == "" else [to]):
			if ends.has(id) and (sure or randf() >= lose):
				bytes += raw.size()
				ends[id]._wait.append([clock[0] + delay, name, raw])

	func close() -> void:
		if not hosting:
			ends.host._wait.append([clock[0], name, var_to_bytes({"t": "_left"})])
			ends.host.ends.erase(name)
		state = "closed"


# only plain values come out of a message, never objects or scripts
static func unpack(b: PackedByteArray):
	if b.size() < 4 or b.size() > 1 << 18:
		return null
	var m = bytes_to_var(b)
	return m if m is Dictionary and m.get("t") is String else null


# the addresses friends can type, best guesses first: [label, address]
static func addresses() -> Array:
	var o := []
	for n in IP.get_local_interfaces():
		var who := (str(n.get("friendly", "")) + " " + str(n.get("name", ""))).to_lower()
		for a in n.addresses:
			if ":" in a or a.begins_with("127.") or a.begins_with("169.254."):
				continue
			if "hamachi" in who or a.begins_with("25."):
				o.push_front(["Hamachi", a])
			elif "radmin" in who or a.begins_with("26."):
				o.push_front(["Radmin VPN", a])
			elif "zerotier" in who or "tailscale" in who or "wireguard" in who:
				o.append([str(n.friendly), a])
			elif not ("virtual" in who or "vethernet" in who or "docker" in who or "wsl" in who):
				o.append(["Your network", a])
	return o.slice(0, 6)
