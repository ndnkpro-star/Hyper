// plateau_incline.gdshader (étape 526)
// Le plateau de l'Échiquier penche : de grandes flèches pâles descendent sur tout le sol, dans le
// sens de la pente. « avancee » (m) avance avec le sol (PlateauIncline), « force » le fait paraître.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled;

uniform float avancee = 0.0;
uniform float force : hint_range(0.0, 1.0) = 0.0;
uniform vec2 demi = vec2(17.0, 17.0);
uniform vec3 couleur : source_color = vec3(1.0, 0.86, 0.55);

const float LARGE = 5.0;
const float PAS = 4.2;

varying vec2 lieu;

void vertex() {
	lieu = VERTEX.xz;
}

void fragment() {
	// Une colonne de flèches tous les LARGE mètres, décalée une fois sur deux.
	float colonne = floor(lieu.x / LARGE);
	float cote = abs(fract(lieu.x / LARGE) - 0.5) * LARGE;
	float rang = (lieu.y - avancee + cote * 0.8) / PAS + mod(colonne, 2.0) * 0.5;
	float trait_fleche = abs(fract(rang) - 0.5) * PAS;
	float pixel = max(fwidth(lieu.x), fwidth(lieu.y));
	float dessin = 1.0 - smoothstep(0.2 - pixel, 0.2 + pixel, trait_fleche);
	dessin *= 1.0 - smoothstep(1.7 - pixel, 1.7 + pixel, cote);
	// Elles s'effacent vers les murs.
	vec2 bord = smoothstep(vec2(0.0), vec2(2.0), demi - abs(lieu));
	ALBEDO = couleur;
	ALPHA = dessin * 0.4 * force * bord.x * bord.y;
}
