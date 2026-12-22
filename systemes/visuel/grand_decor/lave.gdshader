// lave.gdshader (étape 448)
// La lave des grands décors (porte du Volcan, volcan lointain) : elle brille toute seule et
// palpite doucement. Sa couleur vient de chaque sommet de la forme.
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform float force = 1.7;
uniform float vitesse = 1.6;
// Tout est un peu ramené vers cet orange : pas de jaune ni de rouge criards (étape 454).
uniform vec3 orange : source_color = vec3(1.0, 0.47, 0.12);
uniform float part_orange : hint_range(0.0, 1.0) = 0.45;

varying vec3 lieu;

void vertex() {
	lieu = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// La couleur des sommets est écrite comme sur un écran (sRGB) : on la rend « linéaire ».
	vec3 couleur = mix(pow(COLOR.rgb, vec3(2.2)), orange, part_orange);
	float battement = 0.82 + 0.18 * sin(TIME * vitesse + lieu.x * 1.3 + lieu.y * 0.9);
	ALBEDO = couleur * force * battement;
}
