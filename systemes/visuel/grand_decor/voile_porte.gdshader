// voile_porte.gdshader (étape 448)
// Le voile de lumière qui remplit une porte : la couleur de la salle suivante, qui tourbillonne
// doucement. « allumage » : de 0 (terne, la porte s'ouvre) à 1 (on peut passer).
shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
uniform vec3 couleur : source_color = vec3(0.3, 0.85, 1.0);
uniform float allumage : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec2 place = UV * vec2(0.45, 0.62);
	float lent = texture(bruit, place + vec2(0.0, TIME * 0.05)).r;
	float vif = texture(bruit, place * 1.7 + vec2(lent * 0.25, TIME * 0.11)).b;
	float remous = smoothstep(0.35, 0.8, lent * 0.5 + vif * 0.6);
	float bord = min(min(UV.x, 1.0 - UV.x) * 5.0, min(1.0 - UV.y, UV.y + 0.15) * 7.0);
	ALBEDO = mix(couleur, vec3(1.0), remous * 0.55) * mix(0.35, 1.25, allumage);
	ALPHA = clamp(bord, 0.0, 1.0) * mix(0.25, 0.62 + 0.3 * remous, allumage);
}
