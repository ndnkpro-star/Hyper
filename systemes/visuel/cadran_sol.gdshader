// cadran_sol.gdshader (étape 502)
// Le cadran de LUMIÈRE au sol, autour du Banquier du temps : la même heure que sur sa porte, lisible
// même quand il tourne le dos. Une couronne à 12 repères, le quart de 9 h à midi rouge ; l'or avance
// comme l'aiguille. Sans sa porte, la couronne devient blanche et se vide : le temps qu'il lui
// reste avant de la reprendre (« reste » : 1 → 0).
// Midi est en haut de l'écran (vers -Z), et l'on tourne comme une vraie horloge.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform float heures = 0.0;
uniform float reste = -1.0;
uniform float force : hint_range(0.0, 1.0) = 1.0;
uniform float rayon_dedans = 2.15;
uniform float rayon_dehors = 2.75;
uniform vec3 fond : source_color = vec3(0.09, 0.07, 0.1);
uniform vec3 laiton : source_color = vec3(1.0, 0.76, 0.3);
uniform vec3 rouge : source_color = vec3(1.0, 0.24, 0.16);
uniform vec3 blanc : source_color = vec3(0.75, 0.93, 1.0);

varying vec2 lieu;

void vertex() {
	lieu = VERTEX.xz;
}

// 1 entre a et b, 0 dehors, sans marches d'escalier.
float entre(float valeur, float a, float b, float pixel) {
	return smoothstep(a - pixel, a + pixel, valeur) * (1.0 - smoothstep(b - pixel, b + pixel, valeur));
}

void fragment() {
	float loin = length(lieu);
	float pixel = max(fwidth(lieu.x), fwidth(lieu.y)) * 0.8;
	// L'heure de ce point (0 à 12) : midi en haut, puis vers la droite.
	float heure = fract(atan(lieu.x, -lieu.y) / TAU + 1.0) * 12.0;
	float bord = pixel / max(loin, 0.1) * 12.0 / TAU;
	float couronne = entre(loin, rayon_dedans, rayon_dehors, pixel);
	float dans_le_quart = step(9.0, heure);
	float bat = 0.5 + 0.5 * sin(TIME * 13.0);
	// Le fond : sombre, un peu rouge dans le quart rouge.
	vec3 couleur = mix(fond, rouge * 0.45, dans_le_quart * 0.75);
	float opacite = couronne * 0.55;
	// Ce qui est rempli : l'heure en banque, ou le temps qu'il reste sans la porte.
	float fin = reste >= 0.0 ? reste * 12.0 : heures;
	float rempli = 1.0 - smoothstep(fin - bord, fin + bord, heure);
	rempli *= step(0.001, fin);
	vec3 plein = mix(laiton, rouge, step(9.0, heures) * (0.55 + 0.45 * bat));
	if (reste >= 0.0) {
		plein = blanc;
	}
	couleur = mix(couleur, plein, rempli);
	opacite = max(opacite, couronne * rempli * 0.85);
	// Les 12 repères (plus longs à 12, 3, 6 et 9 h), et les deux bords.
	float pres = abs(fract(heure + 0.5) - 0.5);
	float numero = floor(heure + 0.5);
	float gros = 1.0 - step(0.1, abs(fract(numero / 3.0 + 0.5) - 0.5));
	float large = mix(0.045, 0.09, gros) / max(loin, 0.1) * 12.0 / TAU;
	float repere = (1.0 - smoothstep(large - bord, large + bord, pres))
		* entre(loin, rayon_dedans - mix(0.0, 0.18, gros), rayon_dehors, pixel);
	float cercle = entre(loin, rayon_dedans - 0.04, rayon_dedans + 0.03, pixel)
		+ entre(loin, rayon_dehors - 0.03, rayon_dehors + 0.04, pixel);
	vec3 trait_clair = reste >= 0.0 ? blanc : mix(laiton, rouge, step(8.5, numero));
	float dessin = clamp(max(repere, cercle), 0.0, 1.0);
	couleur = mix(couleur, trait_clair, dessin);
	opacite = max(opacite, dessin * 0.9);
	ALBEDO = couleur;
	ALPHA = opacite * force;
}
