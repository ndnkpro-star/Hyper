// trait_de_rune.gdshader (étape 593)
// L'inscription de runes qui relie un pylône à l'Écho des Ruines : une bande plate posée au sol
// (UV.y = 0 au pied du pylône, 1 aux pieds du boss). Deux filets fins, et entre eux des runes tirées au
// hasard (une hampe et quelques branches) qui glissent lentement vers le boss. Le fond n'est qu'un
// voile léger : ce n'est pas une zone de danger, on voit le sol à travers.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;

uniform vec3 clair : source_color = vec3(0.55, 0.93, 1.0);
uniform vec3 sombre : source_color = vec3(0.03, 0.16, 0.34);
// La longueur et la largeur (m) de la bande, et l'écart (m) entre deux runes.
uniform float longueur = 8.0;
uniform float largeur = 0.9;
uniform float ecart = 0.78;
// 0 -> 1 : il se grave depuis le pylône ; puis 0 -> 1 : il brûle depuis le pylône (brisé).
uniform float avance = 1.0;
uniform float brule = 0.0;
uniform float force : hint_range(0.0, 1.0) = 0.85;

float hasard(float n) {
	return fract(sin(n * 12.9898 + 4.137) * 4375.5453);
}

float segment(vec2 p, vec2 a, vec2 b) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0));
}

// La distance (m) à la rune numéro « n » (p.x le long du trait, p.y en travers).
float rune(vec2 p, float n) {
	float d = segment(p, vec2(0.0, -0.27), vec2(0.0, 0.27));
	float sens = hasard(n) < 0.5 ? -1.0 : 1.0;
	p.x *= sens;
	if (hasard(n + 11.0) < 0.62) {
		d = min(d, segment(p, vec2(0.0, 0.27), vec2(0.19, 0.1)));
	}
	if (hasard(n + 23.0) < 0.55) {
		d = min(d, segment(p, vec2(0.0, 0.06), vec2(0.19, -0.11)));
	}
	if (hasard(n + 37.0) < 0.45) {
		d = min(d, segment(p, vec2(0.0, -0.27), vec2(-0.19, -0.1)));
	}
	if (hasard(n + 53.0) < 0.38) {
		d = min(d, segment(p, vec2(0.0, 0.02), vec2(-0.19, 0.19)));
	}
	return d;
}

void fragment() {
	float le_long = UV.y * longueur;
	float en_travers = (UV.x - 0.5) * largeur;
	// Les runes glissent vers le boss ; une vague de lumière y court plus vite.
	float place = (le_long - TIME * 0.3) / ecart;
	float numero = floor(place);
	vec2 p = vec2((fract(place) - 0.5) * ecart, en_travers);
	float d = rune(p, mod(numero, 97.0));
	d = min(d, abs(abs(en_travers) - 0.37) + 0.012);
	float coeur = 1.0 - smoothstep(0.03, 0.055, d);
	float creux = (1.0 - smoothstep(0.045, 0.12, d)) * 0.8;
	// Un voile sombre entre les deux filets : sans lui, les runes se perdent dans l'herbe claire.
	creux = max(creux, (1.0 - smoothstep(0.34, 0.4, abs(en_travers))) * 0.3);
	float vague = pow(0.5 + 0.5 * sin(le_long * 1.1 - TIME * 4.5), 6.0);
	// Le bout qui se grave, et celui qui brûle : un front presque blanc.
	float front = 1.0 - smoothstep(0.0, 0.5, abs(UV.y - brule) * longueur);
	front *= step(0.001, brule);
	float vu = smoothstep(0.0, 0.06, avance - UV.y) * step(brule, UV.y);
	// Il naît au pied du pylône et s'éteint aux pieds du boss.
	vu *= smoothstep(0.0, 0.5, le_long) * smoothstep(0.0, 0.5, longueur - le_long + front);
	ALBEDO = mix(sombre, mix(clair, vec3(1.0), max(vague * 0.6, front)), coeur);
	ALPHA = clamp(max(coeur * (0.72 + 0.28 * vague), creux) * force + front * 0.55, 0.0, 1.0) * vu;
}
