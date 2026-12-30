extends Node
class_name VoiceChat

signal mic_changed(enabled: bool)
signal status_changed(text: String)

var is_web: bool = false
var mic_enabled: bool = false
var active_room: String = ""
var _my_pid: String = ""
var _js_ready: bool = false
var _poll_timer: float = 0.0

func _ready() -> void:
	is_web = OS.has_feature("web")

func start_session(room_code: String, my_pid: String) -> void:
	active_room = room_code
	_my_pid = my_pid
	mic_enabled = false
	if is_web:
		_ensure_js_bridge()
		status_changed.emit("Voz lista (apagada)")
	else:
		status_changed.emit("Voz P2P (Web/PWA)")

func stop_session() -> void:
	if is_web and _js_ready:
		JavaScriptBridge.eval("window.__trucoVoice && window.__trucoVoice.stop();")
	mic_enabled = false
	active_room = ""
	mic_changed.emit(false)

func toggle_mic() -> bool:
	if not is_web:
		mic_enabled = false
		status_changed.emit("El chat de voz funciona en la versión Web/PWA.")
		mic_changed.emit(false)
		return false
	_ensure_js_bridge()
	if not mic_enabled:
		var ok = JavaScriptBridge.eval("window.__trucoVoice ? window.__trucoVoice.enable('%s') : false;" % _my_pid.replace("'", ""))
		mic_enabled = bool(ok) if ok != null else true
		status_changed.emit("Micrófono encendido" if mic_enabled else "No se pudo abrir el micrófono")
	else:
		JavaScriptBridge.eval("window.__trucoVoice && window.__trucoVoice.mute();")
		mic_enabled = false
		status_changed.emit("Micrófono silenciado")
	mic_changed.emit(mic_enabled)
	return mic_enabled

func handle_signal(msg: Dictionary) -> void:
	if not is_web or not _js_ready:
		return
	var t: String = str(msg.get("type", ""))
	if not t.begins_with("rtc_"):
		return
	var sender: String = str(msg.get("sender", ""))
	if sender == "" or sender == _my_pid:
		return
	var to_pid: String = str(msg.get("to", ""))
	if to_pid != "" and to_pid != _my_pid:
		return
	var safe_json: String = JSON.stringify(msg).replace("\\", "\\\\").replace("'", "\\'")
	JavaScriptBridge.eval("window.__trucoVoice && window.__trucoVoice.onSignal(JSON.parse('%s'));" % safe_json)

func _process(delta: float) -> void:
	if not is_web or not _js_ready or active_room == "":
		return
	_poll_timer += delta
	if _poll_timer < 0.08:
		return
	_poll_timer = 0.0
	var out = JavaScriptBridge.eval("window.__trucoVoice ? window.__trucoVoice.drainOutbox() : '';")
	if out is String and out != "" and out != "[]":
		var parsed: Variant = JSON.parse_string(out)
		if parsed is Array:
			for pkt in parsed:
				if pkt is Dictionary:
					OnlineClient.send_game(pkt)

func _ensure_js_bridge() -> void:
	if not is_web or _js_ready:
		return
	var js_code := """
(function() {
  if (window.__trucoVoice) return;
  const ICE = { iceServers: [
    { urls: 'stun:stun.l.google.com:19302' },
    { urls: 'stun:stun1.l.google.com:19302' }
  ]};
  const V = {
    pid: '',
    stream: null,
    peers: {},
    audios: {},
    outbox: [],
    enabled: false,
    _push(obj) {
      obj.sender = V.pid;
      V.outbox.push(obj);
    },
    drainOutbox() {
      if (V.outbox.length === 0) return '';
      const s = JSON.stringify(V.outbox);
      V.outbox = [];
      return s;
    },
    async enable(myPid) {
      V.pid = myPid;
      try {
        if (!V.stream) {
          V.stream = await navigator.mediaDevices.getUserMedia({ audio: { echoCancellation: true, noiseSuppression: true }, video: false });
        }
        V.stream.getAudioTracks().forEach(t => t.enabled = true);
        V.enabled = true;
        for (const peerId in V.peers) {
          const pc = V.peers[peerId];
          const senders = pc.getSenders();
          for (const track of V.stream.getAudioTracks()) {
            if (!senders.find(s => s.track && s.track.id === track.id)) {
              pc.addTrack(track, V.stream);
            }
          }
        }
        V._push({ type: 'rtc_join' });
        return true;
      } catch (e) {
        console.warn('TrucoVoice mic error:', e);
        V.enabled = false;
        return false;
      }
    },
    mute() {
      V.enabled = false;
      if (V.stream) V.stream.getAudioTracks().forEach(t => t.enabled = false);
    },
    stop() {
      V.mute();
      for (const id in V.peers) { try { V.peers[id].close(); } catch (e) {} }
      for (const id in V.audios) { try { V.audios[id].remove(); } catch (e) {} }
      V.peers = {};
      V.audios = {};
      if (V.stream) { V.stream.getTracks().forEach(t => t.stop()); V.stream = null; }
      V.outbox = [];
    },
    _ensurePeer(peerId) {
      if (V.peers[peerId]) return V.peers[peerId];
      const pc = new RTCPeerConnection(ICE);
      V.peers[peerId] = pc;
      if (V.stream) {
        V.stream.getAudioTracks().forEach(t => pc.addTrack(t, V.stream));
      }
      pc.onicecandidate = (ev) => {
        if (ev.candidate) V._push({ type: 'rtc_ice', to: peerId, candidate: ev.candidate });
      };
      pc.ontrack = (ev) => {
        let a = V.audios[peerId];
        if (!a) {
          a = document.createElement('audio');
          a.autoplay = true;
          a.playsInline = true;
          a.style.display = 'none';
          document.body.appendChild(a);
          V.audios[peerId] = a;
        }
        a.srcObject = ev.streams[0];
        a.play().catch(() => {});
      };
      return pc;
    },
    async onSignal(msg) {
      const from = msg.sender;
      if (!from || from === V.pid) return;
      if (msg.type === 'rtc_join') {
        const pc = V._ensurePeer(from);
        if (V.pid < from) {
          const offer = await pc.createOffer();
          await pc.setLocalDescription(offer);
          V._push({ type: 'rtc_offer', to: from, sdp: offer });
        }
      } else if (msg.type === 'rtc_offer') {
        const pc = V._ensurePeer(from);
        await pc.setRemoteDescription(new RTCSessionDescription(msg.sdp));
        const ans = await pc.createAnswer();
        await pc.setLocalDescription(ans);
        V._push({ type: 'rtc_answer', to: from, sdp: ans });
      } else if (msg.type === 'rtc_answer') {
        const pc = V.peers[from];
        if (pc) await pc.setRemoteDescription(new RTCSessionDescription(msg.sdp));
      } else if (msg.type === 'rtc_ice') {
        const pc = V.peers[from];
        if (pc && msg.candidate) {
          try { await pc.addIceCandidate(new RTCIceCandidate(msg.candidate)); } catch (e) {}
        }
      }
    }
  };
  window.__trucoVoice = V;
})();
"""
	JavaScriptBridge.eval(js_code)
	_js_ready = true
