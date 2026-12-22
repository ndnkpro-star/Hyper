// glace_decor.gdshader (étape 454)
// La glace des grands décors (porte du Glacier, blocs du mammouth, du drakkar et des guerriers).
// Une face vue de face est transparente et bien bleue ; une face vue de côté devient claire et
// presque opaque : on lit les arêtes du cristal, même devant un mur blanc.
shader_type spatial;
render_mode diffuse_toon, specular_disabled, cull_back, depth_draw_always;

uniform vec3 couleur : source_color = vec3(0.24, 0.58, 0.95);
uniform vec3 couleur_arete : source_color = vec3(0.86, 0.97, 1.0);
uniform float opacite : hint_range(0.0, 1.0) = 0.34;
uniform float opacite_arete : hint_range(0.0, 1.0) = 0.85;

void fragment() {
	// La couleur des sommets est écrite comme sur un écran (sRGB) : on la rend « linéaire ».
	vec3 teinte = pow(COLOR.rgb, vec3(2.2));
	float de_face = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float arete = smoothstep(0.3, 0.95, 1.0 - de_face);
	ALBEDO = mix(couleur * teinte, couleur_arete, arete * 0.75);
	EMISSION = ALBEDO * 0.1;
	ALPHA = mix(opacite, opacite_arete, arete);
	ROUGHNESS = 0.1;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}
