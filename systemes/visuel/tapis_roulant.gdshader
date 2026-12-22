// tapis_roulant.gdshader (étape 461)
// Le dessin d'un tapis roulant de l'Horlogerie, vu de dessus : une bande sombre où des flèches de
// laiton avancent, deux rails de cuivre à rivets, un rouleau d'acier à chaque bout.
// « decalage » (m) avance tout seul (TapisRoulant) ; « sens » retourne les flèches.
shader_type spatial;
render_mode diffuse_toon, specular_disabled;

uniform vec2 taille = vec2(2.6, 9.0);
uniform float decalage = 0.0;
uniform float sens = 1.0;
uniform float eclat : hint_range(0.0, 1.0) = 0.0;
uniform vec3 bande : source_color = vec3(0.17, 0.15, 0.17);
uniform vec3 bande_claire : source_color = vec3(0.23, 0.2, 0.22);
uniform vec3 fleche : source_color = vec3(0.86, 0.63, 0.26);
uniform vec3 rail : source_color = vec3(0.68, 0.36, 0.2);
uniform vec3 rouleau : source_color = vec3(0.5, 0.53, 0.58);
uniform vec3 foudre : source_color = vec3(0.65, 0.72, 1.0);

const float PAS = 1.3;

varying vec2 lieu;

void vertex() {
	lieu = VERTEX.xz;
}

// 1 à moins de « bord » (m), 0 au-delà, sans marches d'escalier.
float dedans(float distance_au_centre, float bord, float pixel) {
	return 1.0 - smoothstep(bord - pixel, bord + pixel, distance_au_centre);
}

void fragment() {
	float pixel = max(fwidth(lieu.x), fwidth(lieu.y)) * 0.7;
	vec2 demi = taille * 0.5;
	float large = abs(lieu.x);
	// Les flèches : leur pointe devance leurs bords.
	float rang = (lieu.y + decalage - sens * large * 0.6) / PAS;
	float dans_le_pas = abs(fract(rang) - 0.5) * PAS;
	// Les lattes de la bande, sous les flèches.
	float latte = abs(fract((lieu.y + decalage) / PAS * 4.0) - 0.5) * PAS * 0.25;
	vec3 couleur = mix(bande_claire, bande, dedans(latte, 0.025, pixel * 0.5));
	float une_fleche = dedans(dans_le_pas, 0.13, pixel) * dedans(large, demi.x - 0.55, pixel);
	couleur = mix(couleur, fleche, une_fleche);
	// Les rails de cuivre et leurs rivets.
	float bord_rail = 1.0 - dedans(large, demi.x - 0.26, pixel);
	couleur = mix(couleur, rail, bord_rail);
	vec2 rivet = vec2(large - demi.x + 0.13, (fract(lieu.y / 0.8) - 0.5) * 0.8);
	couleur = mix(couleur, fleche, dedans(length(rivet), 0.055, pixel));
	// Un rouleau à chaque bout.
	float bout = 1.0 - dedans(abs(lieu.y), demi.y - 0.3, pixel);
	couleur = mix(couleur, rouleau, bout);
	couleur = mix(couleur, rouleau * 0.55, bout * dedans(abs(abs(lieu.y) - demi.y + 0.15), 0.03, pixel));
	ALBEDO = mix(couleur, foudre, eclat * 0.6);
	EMISSION = foudre * eclat * 0.8 + fleche * une_fleche * 0.18;
	ROUGHNESS = 0.05;
}
