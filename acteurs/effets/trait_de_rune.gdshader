// trait_de_rune.gdshader (étape 593, puis les runes de l'atelier 3D) : l'inscription qui relie un pylône à l'Écho des Ruines, une bande plate posée au sol (UV.y = 0 au pied du pylône, 1 aux pieds du boss).
// Entre deux filets fins, les 8 runes de runes_echo.png (blanc sur noir), tirées au hasard, glissent lentement vers le boss. Le fond n'est qu'un voile bleu nuit : ce n'est pas une zone de danger, on voit le sol à travers.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;

uniform vec3 clair : source_color = vec3(0.55, 0.93, 1.0);
uniform vec3 sombre : source_color = vec3(0.03, 0.16, 0.34);
uniform sampler2D runes : filter_linear_mipmap, repeat_disable;
// Le côté (m) d'une case de l'image : une rune en remplit les trois quarts.
uniform float case_rune = 0.72;
uniform float longueur = 8.0;
uniform float largeur = 0.9;
uniform float ecart = 0.78;
uniform float avance = 1.0;
uniform float brule = 0.0;
uniform float force : hint_range(0.0, 1.0) = 0.85;

float hasard(float n) {
	return fract(sin(n * 12.9898 + 4.137) * 4375.5453);
}

void fragment() {
	float le_long = UV.y * longueur;
	float en_travers = (UV.x - 0.5) * largeur;
	float place = (le_long - TIME * 0.3) / ecart;
	float numero = floor(place);
	// La case de l'image : le haut de la rune est vers un bord du trait, comme un texte qui se lit en le suivant.
	vec2 p = vec2((fract(place) - 0.5) * ecart, en_travers) / case_rune + 0.5;
	float dedans = step(0.0, p.x) * step(p.x, 1.0) * step(0.0, p.y) * step(p.y, 1.0);
	float quelle = floor(hasard(mod(numero, 97.0)) * 7.999);
	// (Les dérivées d'une coordonnée continue : sans elles, un fil gris apparaît au bord de chaque case.)
	vec2 suite = vec2(le_long / case_rune / 8.0, en_travers / case_rune);
	float grave = textureGrad(runes, vec2((p.x + quelle) / 8.0, p.y), dFdx(suite), dFdy(suite)).r * dedans;
	float ombre = textureLod(runes, vec2((p.x + quelle) / 8.0, p.y), 3.0).r * dedans;
	float filet = 1.0 - smoothstep(0.02, 0.042, abs(abs(en_travers) - 0.38));
	float coeur = max(smoothstep(0.3, 0.7, grave), filet);
	float creux = max(clamp(ombre * 3.2, 0.0, 1.0), (1.0 - smoothstep(0.03, 0.1, abs(abs(en_travers) - 0.38)))) * 0.8;
	creux = max(creux, (1.0 - smoothstep(0.34, 0.4, abs(en_travers))) * 0.8);
	float vague = pow(0.5 + 0.5 * sin(le_long * 1.1 - TIME * 4.5), 6.0);
	float front = 1.0 - smoothstep(0.0, 0.5, abs(UV.y - brule) * longueur);
	front *= step(0.001, brule);
	float vu = smoothstep(0.0, 0.06, avance - UV.y) * step(brule, UV.y);
	vu *= smoothstep(0.0, 0.5, le_long) * smoothstep(0.0, 0.5, longueur - le_long + front);
	ALBEDO = mix(sombre, mix(clair, vec3(1.0), max(vague * 0.6, front)), coeur);
	ALPHA = clamp(max(coeur * (0.72 + 0.28 * vague), creux) * force + front * 0.55, 0.0, 1.0) * vu;
}
