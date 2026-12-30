shader_type canvas_item;

// Rangos moderados para preservar intacto el bigote al gritar o sonreír
uniform float smile : hint_range(0.0, 0.85) = 0.0;
uniform float angry : hint_range(0.0, 1.0) = 0.0;
uniform float brow_l : hint_range(-1.0, 1.0) = 0.0;
uniform float brow_r : hint_range(-1.0, 1.0) = 0.0;
uniform float blink : hint_range(0.0, 1.0) = 0.0;
uniform float wink : hint_range(0.0, 1.0) = 0.0;
uniform float jaw_open : hint_range(0.0, 0.75) = 0.0;
uniform float look_x : hint_range(-1.0, 1.0) = 0.0;
uniform float look_y : hint_range(-1.0, 1.0) = 0.0;

// Coordenadas normalizadas (0..1) dentro de head_base.webp (320x438, asentada +20px en el cuello)
const vec2 EYE_L = vec2(0.4469, 0.4543);
const vec2 EYE_R = vec2(0.7188, 0.4749);
const vec2 BROW_L = vec2(0.4281, 0.3881);
const vec2 BROW_R = vec2(0.7219, 0.4132);
const vec2 CHEEK_L = vec2(0.3781, 0.5868);
const vec2 CHEEK_R = vec2(0.7656, 0.6027);
const vec2 MOUTH_L = vec2(0.4656, 0.6963);
const vec2 MOUTH_R = vec2(0.7063, 0.6941);
const vec2 MOUTH_C = vec2(0.5844, 0.6963);
const vec2 JAW = vec2(0.5531, 0.7854);
const float MUSTACHE_BOTTOM_V = 0.6804;

float gauss(vec2 p, vec2 c, vec2 r) {
	vec2 d = (p - c) / r;
	return exp(-dot(d, d) * 2.2);
}

void fragment() {
	vec2 uv = UV;
	vec2 off = vec2(0.0);

	// Protección estricta del bigote
	float below_mustache = smoothstep(MUSTACHE_BOTTOM_V - 0.025, MUSTACHE_BOTTOM_V + 0.055, uv.y);

	// Cejas (mayor expresividad en enojo y sonrisa pícara)
	float bl = gauss(uv, BROW_L, vec2(0.145, 0.058));
	float br = gauss(uv, BROW_R, vec2(0.145, 0.058));
	off.y += (brow_l * 0.024 - angry * 0.026) * bl;
	off.y += (brow_r * 0.024 - angry * 0.026) * br;
	off.x -= angry * 0.015 * bl;
	off.x += angry * 0.015 * br;

	// Sonrisa más visible (eleva pómulos y comisuras externas sin estirar el bigote)
	float s_clamped = clamp(smile, 0.0, 0.85);
	float cl = gauss(uv, CHEEK_L, vec2(0.13, 0.08));
	float cr = gauss(uv, CHEEK_R, vec2(0.13, 0.08));
	float ml = gauss(uv, MOUTH_L, vec2(0.12, 0.06));
	float mr = gauss(uv, MOUTH_R, vec2(0.12, 0.06));
	float mc = gauss(uv, MOUTH_C, vec2(0.16, 0.048));
	float corner_mask = 0.25 + 0.75 * below_mustache;
	off.y += s_clamped * 0.016 * (cl + cr);
	off.y += (s_clamped * 0.025 - angry * 0.022) * (ml + mr) * corner_mask;
	off.x += s_clamped * 0.011 * (ml - mr) * corner_mask;
	off.y += s_clamped * 0.007 * mc * below_mustache;

	// Tensión leve en párpados inferiores al sonreír / enojarse
	float squint_l = gauss(uv, EYE_L + vec2(0.0, 0.022), vec2(0.08, 0.024));
	float squint_r = gauss(uv, EYE_R + vec2(0.0, 0.022), vec2(0.08, 0.024));
	off.y += (s_clamped * 0.008 + angry * 0.010) * (squint_l + squint_r);

	// Mandíbula moderada (solo barbilla y labio inferior)
	float j_clamped = clamp(jaw_open, 0.0, 0.75);
	float jw = gauss(uv, JAW, vec2(0.21, 0.105)) * below_mustache;
	off.y -= j_clamped * 0.026 * jw;

	// Mirada
	float el = gauss(uv, EYE_L, vec2(0.065, 0.032));
	float er = gauss(uv, EYE_R, vec2(0.065, 0.032));
	off.x -= look_x * 0.011 * (el + er);
	off.y -= look_y * 0.008 * (el + er);

	vec4 col = texture(TEXTURE, clamp(uv + off, vec2(0.0), vec2(1.0)));

	// Párpados dinámicos (parpadeo y guiño)
	float close_l = clamp(blink, 0.0, 1.0);
	float close_r = clamp(max(blink, wink), 0.0, 1.0);
	float lid_l = smoothstep(0.035, 0.006, length((uv - EYE_L) / vec2(1.3, 0.72))) * close_l;
	float lid_r = smoothstep(0.035, 0.006, length((uv - EYE_R) / vec2(1.3, 0.72))) * close_r;
	vec3 lid_skin = vec3(0.71, 0.48, 0.34);
	col.rgb = mix(col.rgb, lid_skin, max(lid_l, lid_r) * 0.92);

	// Calidez en pómulos al sonreír
	col.rgb = mix(col.rgb, col.rgb * vec3(1.08, 1.01, 0.96) + vec3(0.06, 0.015, 0.005), s_clamped * (cl + cr) * 0.48);

	// Entrecejo marcado + leve rubor tenso en frente/pómulos al enojarse
	float furrow = gauss(uv, vec2((BROW_L.x + BROW_R.x) * 0.5, BROW_L.y + 0.016), vec2(0.088, 0.044));
	float brow_shade = gauss(uv, BROW_L + vec2(0.0, 0.016), vec2(0.11, 0.032)) + gauss(uv, BROW_R + vec2(0.0, 0.016), vec2(0.11, 0.032));
	col.rgb = mix(col.rgb, col.rgb * vec3(0.60, 0.42, 0.38), angry * clamp(furrow + brow_shade * 0.65, 0.0, 1.0) * 0.72);
	col.rgb = mix(col.rgb, col.rgb * vec3(1.12, 0.90, 0.86) + vec3(0.05, 0.0, 0.0), angry * (cl + cr) * 0.35);

	COLOR = col;
}
