# Sets up your own free online room service at Cloudflare, once. The key is used for these calls only: it is
# never saved and never printed. A service that is already there, also one made by the first version of
# Finfrag, is never changed. Its address is simply looked up.
class_name RoomSetup
extends Node

const API := "https://api.cloudflare.com/client/v4"
const SCRIPT := "finfrag"
const KEY_PAGE := "https://dash.cloudflare.com/profile/api-tokens?permissionGroupKeys=%5B%7B%22key%22%3A%22workers_scripts%22%2C%22type%22%3A%22edit%22%7D%2C%7B%22key%22%3A%22account_settings%22%2C%22type%22%3A%22read%22%7D%5D&accountId=*&zoneId=all&name=Finfrag"
const SIGN_UP := "https://dash.cloudflare.com/sign-up"

var problem := ""
var _key := ""
var _status := 0


# the address of the service, or "" with the reason in problem
func install(key: String) -> String:
	_key = key
	var u := await _install()
	_key = ""
	return u


func _install() -> String:
	problem = ""
	var accounts = await _call(HTTPClient.METHOD_GET, "/accounts")
	if problem != "":
		if _status in [400, 401, 403]:
			problem = "Cloudflare did not accept that key. Create a new one and paste all of it."
		return ""
	if not accounts is Array or accounts.is_empty():
		problem = "That key cannot see your account. It needs Account Settings: Read as well as Workers Scripts: Edit."
		return ""
	if accounts.size() > 1:
		problem = "That key can reach more than one Cloudflare account. Make one limited to the account you want to use."
		return ""
	var base := "/accounts/" + str(accounts[0].id).uri_encode() + "/workers"

	# the account's free workers.dev name, made only if it has none
	var sub = await _call(HTTPClient.METHOD_GET, base + "/subdomain")
	if problem != "" and _status == 403:
		problem = "That key cannot install Workers. It needs Workers Scripts: Edit."
		return ""
	if problem != "" or not sub is Dictionary or str(sub.get("subdomain", "")) == "":
		var name := "finfrag-" + Crypto.new().generate_random_bytes(4).hex_encode()
		sub = await _call(HTTPClient.METHOD_PUT, base + "/subdomain", "application/json", JSON.stringify({"subdomain": name}).to_utf8_buffer())
		if problem != "":
			return ""
	if not sub is Dictionary:
		problem = "Cloudflare gave an answer the game did not understand."
		return ""
	var there := false
	var list = await _call(HTTPClient.METHOD_GET, base + "/scripts")
	if problem != "":
		return ""
	for s in (list if list is Array else []):
		if s.get("id") == SCRIPT:
			if s.get("migration_tag") != "v1":
				problem = "Your account already has a different Worker called finfrag. Rename or remove it first."
				return ""
			there = true
	if not there:
		var meta := {
			"main_module": "worker.js", "compatibility_date": "2025-09-01",
			"bindings": [{"type": "durable_object_namespace", "name": "ROOMS", "class_name": "Room"}],
			"migrations": {"new_tag": "v1", "new_sqlite_classes": ["Room"]},
		}
		var edge := "finfrag" + Crypto.new().generate_random_bytes(12).hex_encode()
		var form := "--%s\r\nContent-Disposition: form-data; name=\"metadata\"\r\nContent-Type: application/json\r\n\r\n%s\r\n" % [edge, JSON.stringify(meta)]
		form += "--%s\r\nContent-Disposition: form-data; name=\"worker.js\"; filename=\"worker.js\"\r\nContent-Type: application/javascript+module\r\n\r\n" % edge
		form += WORKER + "\r\n--%s--\r\n" % edge
		await _call(HTTPClient.METHOD_PUT, base + "/scripts/" + SCRIPT, "multipart/form-data; boundary=" + edge, form.to_utf8_buffer())
		if problem != "":
			return ""
		await _call(HTTPClient.METHOD_POST, base + "/scripts/" + SCRIPT + "/subdomain", "application/json", '{"enabled":true}'.to_utf8_buffer())
		if problem != "":
			return ""
	var u := Settings.good_address("https://%s.%s.workers.dev" % [SCRIPT, sub.get("subdomain", "")])
	if u == "":
		problem = "Cloudflare returned an unexpected address."
		return ""
	# a brand-new address can take a little while to answer
	for i in 40:
		if await _ping(u):
			return u
		await get_tree().create_timer(3).timeout
	problem = "Installed, but your new address is still waking up. Give it a few minutes, then try to host. It is " + u
	return u


func _ask(url: String, headers: PackedStringArray, method: int, body: PackedByteArray, wait: float) -> Array:
	var r := HTTPRequest.new()
	r.timeout = wait
	add_child(r)
	var got := [HTTPRequest.RESULT_CANT_CONNECT, 0, [], PackedByteArray()]
	if r.request_raw(url, headers, method, body) == OK:
		got = await r.request_completed
	r.queue_free()
	return got


func _ping(u: String) -> bool:
	var got := await _ask(u + "/ping", [], HTTPClient.METHOD_GET, [], 5)
	return got[0] == HTTPRequest.RESULT_SUCCESS and got[3].get_string_from_utf8() == "finfrag"


func _call(method: int, path: String, type := "", body := PackedByteArray()):
	problem = ""
	var headers := PackedStringArray(["Authorization: Bearer " + _key])
	if type != "":
		headers.append("Content-Type: " + type)
	var got := await _ask(API + path, headers, method, body, 60)
	_status = got[1]
	if got[0] != HTTPRequest.RESULT_SUCCESS:
		problem = "Could not reach Cloudflare. Check your internet connection."
		return null
	var v = JSON.parse_string(got[3].get_string_from_utf8())
	if not v is Dictionary:
		problem = "Cloudflare gave an answer the game did not understand (%d)." % _status
		return null
	if not v.get("success", false):
		var e = v.get("errors", [])
		problem = "Cloudflare said: " + ("%s (%s)" % [e[0].get("message", ""), str(e[0].get("code", ""))] if e is Array and not e.is_empty() else "error %d" % _status)
		return null
	return v.get("result")


const WORKER := """// Finfrag room service. It introduces players to each other by room code and passes their messages along.
// Nothing about players is stored.
const CODE = /^\\/room\\/([A-HJ-NP-Z2-9]{5})$/;
const MAX_PLAYERS = 8, MAX_MESSAGE = 16384;

function allowed(origin, host) {
  try {
    const o = new URL(origin);
    return o.host === host || (o.protocol === 'http:' && o.hostname === 'localhost');
  } catch { return false; }
}

export default {
  async fetch(req, env) {
    const u = new URL(req.url);
    if (u.pathname === '/ping') return new Response('finfrag', { headers: { 'access-control-allow-origin': '*' } });
    if (u.pathname === '/version') return new Response('relay', { headers: { 'access-control-allow-origin': '*' } });
    const m = CODE.exec(u.pathname);
    if (m) {
      if ((req.headers.get('upgrade') || '').toLowerCase() !== 'websocket') return new Response('WebSocket only', { status: 426 });
      if (!allowed(req.headers.get('origin'), u.host)) return new Response('Not allowed', { status: 403 });
      return env.ROOMS.get(env.ROOMS.idFromName(m[1])).fetch(req);
    }
    if (u.pathname === '/') return new Response('This is a Finfrag room service. Open Finfrag and type this address there.');
    return new Response('Not found', { status: 404 });
  }
};

export class Room {
  constructor(state) {
    this.state = state;
    if (globalThis.WebSocketRequestResponsePair) state.setWebSocketAutoResponse(new WebSocketRequestResponsePair('ping', 'pong'));
  }
  async fetch(req) {
    const q = new URL(req.url).searchParams, pair = new WebSocketPair(), client = pair[0], ws = pair[1];
    const refuse = why => { ws.accept(); ws.send(JSON.stringify({ s: why })); ws.close(4000, why); return new Response(null, { status: 101, webSocket: client }); };
    const hosts = this.state.getWebSockets('host'), key = q.get('key');
    let id = 'host';
    if (key) { // hosting: the key lets the same host come back after a dropped connection
      if (!/^[a-f0-9]{32}$/.test(key)) return refuse('bad');
      const held = await this.state.storage.get('key');
      if (held && held !== key) return refuse('taken');
      if (!held) await this.state.storage.put('key', key);
      for (const h of hosts) { h.serializeAttachment({ id: 'old' }); h.close(4001, 'replaced'); }
    } else {
      if (!hosts.length) return refuse('none');
      if (this.state.getWebSockets().length >= MAX_PLAYERS) return refuse('full');
      id = [...crypto.getRandomValues(new Uint8Array(6))].map(x => x.toString(16).padStart(2, '0')).join('');
    }
    this.state.acceptWebSocket(ws, [id]);
    ws.serializeAttachment({ id });
    ws.send(JSON.stringify({ s: 'hi', id }));
    if (id !== 'host') this.to('host', { s: 'peer', id });
    return new Response(null, { status: 101, webSocket: client });
  }
  to(id, o) { for (const w of this.state.getWebSockets(id)) try { w.send(JSON.stringify(o)); } catch {} }
  webSocketMessage(ws, msg) {
    if (typeof msg !== 'string' || msg.length > MAX_MESSAGE) return;
    let m; try { m = JSON.parse(msg); } catch { return; }
    if (!m || typeof m !== 'object') return;
    const from = ws.deserializeAttachment()?.id;
    this.to(from === 'host' ? String(m.to) : 'host', { from, d: m.d });
  }
  async webSocketClose(ws) {
    const id = ws.deserializeAttachment()?.id;
    try { ws.close(); } catch {}
    if (id === 'old') return;
    if (id !== 'host') this.to('host', { s: 'bye', id });
    if (!this.state.getWebSockets().some(w => w !== ws)) await this.state.storage.deleteAll();
  }
  webSocketError(ws) { return this.webSocketClose(ws); }
}
"""
