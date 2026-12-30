// malus.gdshader — l'élément accroché à un ennemi (atelier 3D, point 13 du 28/12/2026). Un seul dessin par malus : la couleur est sur les sommets ; tout le reste est fait ici : combien de morceaux on voit
// (« charge »), leur vie (flammes, éclairs, gouttes, volutes) et la taille de l'ennemi. (Ce que veulent dire UV, UV2 et CUSTOM0 : en tête de modeles/malus_elementaires/construire.py, dépôt hyper-atelier-3d.)
shader_type spatial;
// (depth_draw_always : à moitié transparent, il garde quand même le bon ordre entre ses morceaux.)
render_mode unshaded, cull_back, shadows_disabled, depth_draw_always;

// La part des charges : de 0 (rien) à 1 (toutes : l'image choisie par la personne).
uniform float charge : hint_range(0.0, 1.0) = 1.0;
// Le corps de l'ennemi, par rapport à celui du squelette : son ellipse vue d'en haut, et sa hauteur.
uniform mat2 ellipse = mat2(vec2(1.0, 0.0), vec2(0.0, 1.0));
uniform float hauteur = 1.0;
// La taille des morceaux.
uniform float taille = 1.0;
// À quelle hauteur du sol il flotte (« En l'air »), en mètres.
uniform float monte = 1.0;
uniform float decalage = 0.0;
// Étape 614 (demande du 30/12/2026) : aux premières charges, il est à moitié plus petit et presque transparent ; il retrouve sa taille et sa force en proportion des charges.
const float TAILLE_AU_DEBUT = 0.5;
const float OPACITE_AU_DEBUT = 0.3;

float vie(float vitesse, float phase) {
	return fract((TIME + decalage) * vitesse + phase);
}

void vertex() {
	float temps = TIME + decalage;
	vec3 milieu = CUSTOM0.xyz;
	float phase = CUSTOM0.w;
	vec3 p = VERTEX - milieu;
	float sorte = floor(UV.y + 0.5);
	// Il apparaît à sa part des charges, puis grandit jusqu'au maximum.
	float montre = smoothstep(UV.x - 0.12, UV.x - 0.02, charge) * mix(TAILLE_AU_DEBUT, 1.0, charge);
	vec3 place = vec3(ellipse * milieu.xz, milieu.y * hauteur).xzy;
	if (sorte < 0.5) {
		// une flamme : elle s'étire et sa pointe danse
		float pied = UV2.x;
		p.y *= 1.0 + 0.16 * sin(temps * 13.0 * UV2.y + phase * TAU);
		p.xz += vec2(sin(temps * 10.0 * UV2.y + phase * TAU + pied * 3.0), cos(temps * 8.0 * UV2.y + phase * TAU)) * 0.07 * pied * pied;
	} else if (sorte < 1.5) {
		// un éclair : trois dessins qui se relaient
		if (abs(mod(floor(temps * 13.0), 3.0) - phase) > 0.5) {
			montre = 0.0;
		}
		if (UV2.x > 0.5) {
			p.xz = ellipse * p.xz / taille;
		}
	} else if (sorte < 2.5) {
		// une goutte qui coule le long du corps
		float v = vie(UV2.y, phase);
		place.y -= 0.42 * v * v * hauteur;
		montre *= smoothstep(0.0, 0.18, v) * (1.0 - smoothstep(0.86, 1.0, v));
		p.y *= 1.0 + 0.35 * v;
	} else if (sorte < 3.5) {
		// une goutte qui tombe
		float v = vie(UV2.y, phase);
		place.y *= 1.0 - v * v;
		montre *= smoothstep(0.0, 0.12, v) * (1.0 - smoothstep(0.93, 1.0, v));
	} else if (sorte < 4.5) {
		// une braise qui monte
		float v = vie(UV2.y, phase);
		place += vec3(0.10 * sin(temps * 5.0 + phase * TAU), (v - 0.5) * 1.1, 0.0) * taille;
		montre *= sin(v * PI);
	} else if (sorte < 5.5) {
		// une volute : elle tourne sous lui, et le porte
		float a = -temps * 7.0 * UV2.y;
		p.xz = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * p.xz;
		place.y = milieu.y * max(monte, 0.35);
	} else {
		// une feuille, emportée
		float v = vie(UV2.y, phase);
		float a = -temps * 5.0 * UV2.y;
		place.xz = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * place.xz;
		place.y = v * (monte + 1.2 * hauteur);
		montre *= sin(v * PI);
	}
	VERTEX = place + p * montre * taille;
	if (montre < 0.01) {
		VERTEX = vec3(0.0, -50.0, 0.0);
	}
}

void fragment() {
	ALBEDO = COLOR.rgb * COLOR.a * 2.5;
	ALPHA = mix(OPACITE_AU_DEBUT, 1.0, charge);
}
