extends Node
class_name VoiceChat

signal mic_changed(enabled: bool)
signal status_changed(text: String)

var is_web: bool = false
var is_android: bool = false
var mic_enabled: bool = false
var active_room: String = ""
var _my_pid: String = ""
var _js_ready: bool = false
var _poll_timer: float = 0.0
var _android_plugin: Object = null

func _ready() -> void:
	is_web = OS.has_feature("web")
	is_android = OS.has_feature("android")
	if is_android and Engine.has_singleton("TrucoVoice"):
		_android_plugin = Engine.get_singleton("TrucoVoice")
		if _android_plugin.has_signal("rtc_signal"):
			_android_plugin.connect("rtc_signal", Callable(self, "_on_android_rtc_signal"))
		if _android_plugin.has_signal("mic_state"):
			_android_plugin.connect("mic_state", Callable(self, "_on_android_mic_state"))
		if _android_plugin.has_signal("status_msg"):
			_android_plugin.connect("status_msg", Callable(self, "_on_android_status"))

func _get_bridge_js() -> String:
	return """
(function() {
  if (window.__trucoVoice) return;
  const ICE = { iceServers: [
    { urls: 'stun:stun.l.google.com:19302' },
    { urls: 'stun:stun1.l.google.com:19302' },
    { urls: 'stun:stun2.l.google.com:19302' }
  ]};
  const V = {
    pid: '',
    stream: null,
    peers: {},
    audios: {},
    outbox: [],
    statusQueue: [],
    enabled: false,
    pendingPerm: false,
    _audioCtx: null,
    _unlockAudio() {
      try {
        const AC = window.AudioContext || window.webkitAudioContext;
        if (AC) {
          if (!V._audioCtx) V._audioCtx = new AC();
          if (V._audioCtx.state === 'suspended') V._audioCtx.resume().catch(() => {});
        }
        for (const id in V.audios) {
          try { V.audios[id].play().catch(() => {}); } catch (e) {}
        }
      } catch (e) {}
    },
    _status(t) {
      if (window.GodotVoice && window.GodotVoice.onStatus) {
        window.GodotVoice.onStatus(t);
      } else {
        V.statusQueue.push(t);
      }
    },
    drainStatus() {
      if (V.statusQueue.length === 0) return '';
      const s = JSON.stringify(V.statusQueue);
      V.statusQueue = [];
      return s;
    },
    getMicState() {
      return V.enabled ? 1 : 0;
    },
    _push(obj) {
      obj.sender = V.pid;
      if (window.GodotVoice && window.GodotVoice.emitSignal) {
        window.GodotVoice.emitSignal(JSON.stringify(obj));
      } else {
        V.outbox.push(obj);
      }
    },
    drainOutbox() {
      if (V.outbox.length === 0) return '';
      const s = JSON.stringify(V.outbox);
      V.outbox = [];
      return s;
    },
    setPid(myPid) {
      if (myPid) V.pid = myPid;
    },
    async _sendOffer(peerId, pc) {
      try {
        const offer = await pc.createOffer({ offerToReceiveAudio: true });
        await pc.setLocalDescription(offer);
        V._push({ type: 'rtc_offer', to: peerId, sdp: pc.localDescription });
      } catch (e) {
        console.warn('TrucoVoice offer error:', e);
      }
    },
    async enable(myPid) {
      if (myPid) V.pid = myPid;
      V._unlockAudio();
      if (!window.isSecureContext) {
        V.enabled = false;
        V._status('El micro requiere HTTPS');
        return false;
      }
      if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) {
        V.enabled = false;
        V._status('Navegador sin soporte de micro');
        return false;
      }
      if (V.pendingPerm) return false;
      V.pendingPerm = true;
      try {
        if (!V.stream) {
          try {
            V.stream = await navigator.mediaDevices.getUserMedia({
              audio: { echoCancellation: true, noiseSuppression: true, autoGainControl: true },
              video: false
            });
          } catch (firstErr) {
            if (firstErr && (firstErr.name === 'OverconstrainedError' || firstErr.name === 'TypeError')) {
              V.stream = await navigator.mediaDevices.getUserMedia({ audio: true, video: false });
            } else {
              throw firstErr;
            }
          }
        }
        V.stream.getAudioTracks().forEach(t => t.enabled = true);
        V.enabled = true;
        V.pendingPerm = false;
        // Agregar pista y renegociar con todos los peers existentes
        for (const peerId in V.peers) {
          const pc = V.peers[peerId];
          let added = false;
          const senders = pc.getSenders();
          for (const track of V.stream.getAudioTracks()) {
            const existing = senders.find(s => s.track && s.track.kind === 'audio');
            if (existing) {
              await existing.replaceTrack(track);
            } else {
              pc.addTrack(track, V.stream);
              added = true;
            }
          }
          if (added && pc.signalingState === 'stable') {
            await V._sendOffer(peerId, pc);
          }
        }
        V._push({ type: 'rtc_join' });
        if (window.GodotVoice && window.GodotVoice.onMicState) {
          window.GodotVoice.onMicState(true);
        }
        V._status('Micrófono activo');
        return true;
      } catch (e) {
        console.warn('TrucoVoice mic error:', e);
        V.enabled = false;
        V.pendingPerm = false;
        if (window.GodotVoice && window.GodotVoice.onMicState) {
          window.GodotVoice.onMicState(false);
        }
        const en = (e && e.name) ? e.name : '';
        if (en === 'NotAllowedError' || en === 'PermissionDeniedError') {
          V._status('Permiso de micro denegado (revisá ajustes del sitio)');
        } else if (en === 'NotFoundError') {
          V._status('No se encontró micrófono');
        } else if (en === 'NotReadableError') {
          V._status('Micro ocupado por otra app');
        } else {
          V._status('Error micro: ' + (en || 'sin permiso'));
        }
        return false;
      }
    },
    mute() {
      V.enabled = false;
      if (V.stream) V.stream.getAudioTracks().forEach(t => t.enabled = false);
      if (window.GodotVoice && window.GodotVoice.onMicState) {
        window.GodotVoice.onMicState(false);
      }
      V._status('Micrófono silenciado');
    },
    stop() {
      V.mute();
      for (const id in V.peers) { try { V.peers[id].close(); } catch (e) {} }
      for (const id in V.audios) { try { V.audios[id].pause(); V.audios[id].srcObject = null; V.audios[id].remove(); } catch (e) {} }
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
      } else {
        try { pc.addTransceiver('audio', { direction: 'recvonly' }); } catch (e) {}
      }
      pc.onicecandidate = (ev) => {
        if (ev.candidate) V._push({ type: 'rtc_ice', to: peerId, candidate: ev.candidate });
      };
      pc.onconnectionstatechange = () => {
        if (pc.connectionState === 'connected') V._status('Voz conectada');
        else if (pc.connectionState === 'failed') V._status('Error de conexión de voz');
      };
      pc.ontrack = (ev) => {
        let a = V.audios[peerId];
        if (!a) {
          a = document.createElement('audio');
          a.autoplay = true;
          a.playsInline = true;
          a.muted = false;
          a.volume = 1.0;
          a.setAttribute('playsinline', '');
          a.setAttribute('autoplay', '');
          a.style.display = 'none';
          document.body.appendChild(a);
          V.audios[peerId] = a;
        }
        const stream = (ev.streams && ev.streams[0]) ? ev.streams[0] : new MediaStream([ev.track]);
        a.srcObject = stream;
        a.play().catch(() => {});
        V._status('Audio recibido');
      };
      return pc;
    },
    async onSignal(msg) {
      const from = msg.sender;
      if (!from || from === V.pid) return;
      if (msg.type === 'rtc_join') {
        const pc = V._ensurePeer(from);
        // Si yo ya tengo el mic encendido o tengo pid menor, inicio oferta para evitar empate mudo
        if ((V.pid < from || V.enabled) && pc.signalingState === 'stable') {
          await V._sendOffer(from, pc);
        }
      } else if (msg.type === 'rtc_offer') {
        const pc = V._ensurePeer(from);
        try {
          if (pc.signalingState !== 'stable') {
            await pc.setLocalDescription({ type: 'rollback' });
          }
          await pc.setRemoteDescription(new RTCSessionDescription(msg.sdp));
          const ans = await pc.createAnswer();
          await pc.setLocalDescription(ans);
          V._push({ type: 'rtc_answer', to: from, sdp: pc.localDescription });
        } catch (e) {
          console.warn('TrucoVoice offer handle error:', e);
        }
      } else if (msg.type === 'rtc_answer') {
        const pc = V.peers[from];
        if (pc && pc.signalingState === 'have-local-offer') {
          try { await pc.setRemoteDescription(new RTCSessionDescription(msg.sdp)); } catch (e) {}
        }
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

func start_session(room_code: String, my_pid: String) -> void:
	active_room = room_code
	_my_pid = my_pid
	mic_enabled = false
	if is_web:
		_ensure_js_bridge()
		JavaScriptBridge.eval("window.__trucoVoice && window.__trucoVoice.setPid('%s');" % _my_pid.replace("'", ""))
		status_changed.emit("Voz lista (apagada)")
	elif _android_plugin != null:
		_android_plugin.call("startSession", my_pid, _get_bridge_js())
		status_changed.emit("Voz lista (apagada)")
	else:
		status_changed.emit("Falta plugin TrucoVoice en APK")

func stop_session() -> void:
	if is_web and _js_ready:
		JavaScriptBridge.eval("window.__trucoVoice && window.__trucoVoice.stop();")
	elif _android_plugin != null:
		_android_plugin.call("stopSession")
	mic_enabled = false
	active_room = ""
	mic_changed.emit(false)

func toggle_mic() -> bool:
	if is_web:
		_ensure_js_bridge()
		if not mic_enabled:
			# Llamar síncrono dentro del gesto del usuario para iOS Safari / Chrome PWA
			JavaScriptBridge.eval("window.__trucoVoice && window.__trucoVoice.enable('%s');" % _my_pid.replace("'", ""))
			status_changed.emit("Pidiendo permiso de micro...")
		else:
			JavaScriptBridge.eval("window.__trucoVoice && window.__trucoVoice.mute();")
			mic_enabled = false
			status_changed.emit("Micrófono silenciado")
		mic_changed.emit(mic_enabled)
		return mic_enabled
	elif _android_plugin != null:
		if not mic_enabled:
			_android_plugin.call("enableMic", _my_pid)
			status_changed.emit("Activando micrófono...")
		else:
			_android_plugin.call("muteMic")
			mic_enabled = false
			mic_changed.emit(false)
			status_changed.emit("Micrófono silenciado")
		return mic_enabled
	else:
		mic_enabled = false
		status_changed.emit("Falta plugin TrucoVoice en APK")
		mic_changed.emit(false)
		return false

func handle_signal(msg: Dictionary) -> void:
	var t: String = str(msg.get("type", ""))
	if not t.begins_with("rtc_"):
		return
	var sender: String = str(msg.get("sender", ""))
	if sender == "" or sender == _my_pid:
		return
	var to_pid: String = str(msg.get("to", ""))
	if to_pid != "" and to_pid != _my_pid:
		return
	if is_web and _js_ready:
		var safe_json: String = JSON.stringify(msg).replace("\\", "\\\\").replace("'", "\\'")
		JavaScriptBridge.eval("window.__trucoVoice && window.__trucoVoice.onSignal(JSON.parse('%s'));" % safe_json)
	elif _android_plugin != null:
		_android_plugin.call("onSignal", JSON.stringify(msg))

func _on_android_rtc_signal(json_str: String) -> void:
	var parsed: Variant = JSON.parse_string(json_str)
	if parsed is Dictionary:
		OnlineClient.send_game(parsed)

func _on_android_mic_state(enabled: bool) -> void:
	mic_enabled = enabled
	mic_changed.emit(enabled)

func _on_android_status(text: String) -> void:
	status_changed.emit(text)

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
	var st_out = JavaScriptBridge.eval("window.__trucoVoice ? window.__trucoVoice.drainStatus() : '';")
	if st_out is String and st_out != "" and st_out != "[]":
		var st_arr: Variant = JSON.parse_string(st_out)
		if st_arr is Array:
			for s_txt in st_arr:
				status_changed.emit(str(s_txt))
	var ms = JavaScriptBridge.eval("window.__trucoVoice ? window.__trucoVoice.getMicState() : 0;")
	var real_on: bool = (int(ms) == 1)
	if real_on != mic_enabled:
		mic_enabled = real_on
		mic_changed.emit(mic_enabled)

func _ensure_js_bridge() -> void:
	if not is_web or _js_ready:
		return
	JavaScriptBridge.eval(_get_bridge_js())
	_js_ready = true
