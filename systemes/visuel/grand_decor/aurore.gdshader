// aurore.gdshader (étape 447)
// L'aurore boréale du Glacier : des rideaux de lumière qui ondulent. UV.x = le long du ruban,
// UV.y = de haut (0) en bas (1). La lumière s'AJOUTE à ce qui est derrière (blend_add).
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
uniform vec3 couleur_bas : source_color = vec3(0.2, 1.0, 0.55);
uniform vec3 couleur_haut : source_color = vec3(0.5, 0.25, 1.0);
uniform float force = 0.9;
uniform float vitesse = 1.0;
// Le décalage de l'ondulation (pour que deux rubans ne bougent pas pareil).
uniform float decalage = 0.0;

void vertex() {
	// Le ruban ondule d'avant en arrière, comme un rideau dans le vent.
	float onde = sin(UV.x * 17.0 + TIME * 0.35 * vitesse + decalage);
	onde += 0.5 * sin(UV.x * 41.0 - TIME * 0.5 * vitesse + decalage * 2.0);
	VERTEX.z += onde * 0.9;
	VERTEX.y += 0.35 * sin(UV.x * 23.0 + TIME * 0.28 * vitesse + decalage);
}

void fragment() {
	// Des rais verticaux : le bruit lu très étiré.
	float rais = texture(bruit, vec2(UV.x * 3.0 + TIME * 0.012 * vitesse, UV.y * 0.06 + decalage)).r;
	float rais_fins = texture(bruit, vec2(UV.x * 9.0 - TIME * 0.02 * vitesse, 0.3 + decalage)).b;
	float haut = 1.0 - UV.y;
	// Vif en bas (un bord presque net), de plus en plus pâle vers le haut.
	float bas = smoothstep(0.0, 0.1, haut);
	float voile = bas * pow(1.0 - haut, 1.4);
	float bouts = smoothstep(0.0, 0.12, UV.x) * (1.0 - smoothstep(0.88, 1.0, UV.x));
	vec3 couleur = mix(couleur_bas, couleur_haut, smoothstep(0.1, 0.75, haut + (rais - 0.5) * 0.4));
	ALBEDO = couleur * force * voile * bouts * (0.25 + 0.95 * rais * (0.55 + 0.6 * rais_fins));
}
