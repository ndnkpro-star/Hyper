// filet_eau.gdshader (étape 549)
// Un filet d'eau qui coule (les jarres du Repos des Danaïdes) : des stries claires descendent le
// long du filet, et ses bords ondulent. UV.y = 0 en haut (à la jarre), 1 en bas (dans le bassin).
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;

uniform vec3 profond : source_color = vec3(0.16, 0.5, 0.92);
uniform vec3 clair : source_color = vec3(0.62, 0.88, 1.0);
uniform vec3 ecume : source_color = vec3(0.95, 1.0, 1.0);
uniform float vitesse = 1.6;

void vertex() {
	// Il tremble un peu, de plus en plus vers le bas.
	VERTEX += NORMAL * 0.018 * sin(UV.y * 16.0 - TIME * 13.0) * UV.y;
}

void fragment() {
	float strie = sin(UV.x * 18.85 + 2.0 * sin(UV.y * 5.0 - TIME * vitesse * 3.0));
	float coule = fract(UV.y * 2.2 - TIME * vitesse + 0.18 * strie);
	float bande = smoothstep(0.55, 0.62, coule) * (1.0 - smoothstep(0.82, 0.9, coule));
	vec3 couleur = mix(profond, clair, smoothstep(-0.2, 0.7, strie));
	couleur = mix(couleur, ecume, max(bande * 0.75, smoothstep(0.86, 1.0, UV.y)));
	ALBEDO = couleur;
	ALPHA = mix(0.86, 0.96, bande) * smoothstep(0.0, 0.05, UV.y);
}
