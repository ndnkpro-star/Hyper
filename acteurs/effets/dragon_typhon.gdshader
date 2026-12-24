// dragon_typhon.gdshader (étape 536)
// Le dragon d'eau du Typhon mystique 3. Sa forme (modeles/effets/typhon_eau.glb, « Dragon ») est toute
// droite ; ici, chaque point est posé sur un chemin qui s'enroule autour du héros : le cou relevé derrière
// la perle (la 1re orbe), le corps qui ondule, la queue qui passe dessous. Un seul dessin, sans squelette.
// UV2.x = l'ancre (la distance derrière le cou d'une pièce, qui ne s'étire pas), UV2.y = la souplesse,
// UV.y = 0 le corps, 1 une pièce peinte par sa couleur, 2 le contour (voir construire_typhon.py).
shader_type spatial;
render_mode unshaded, shadows_disabled, cull_back;

const float LONGUEUR_FORME = 12.0;
const vec3 LUMIERE = vec3(0.31, 0.88, 0.36);

// L'angle de la perle, la longueur (m) et la grosseur du corps, le cercle des orbes et sa hauteur.
uniform float tour = 0.0;
uniform float longueur = 12.0;
uniform float grosseur = 0.86;
uniform float rayon = 2.0;
uniform float hauteur = 1.2;
uniform vec3 dos : source_color = vec3(0.05, 0.25, 0.72);
uniform vec3 flanc : source_color = vec3(0.1, 0.46, 0.95);
uniform vec3 ventre : source_color = vec3(0.8, 0.95, 1.0);
uniform vec3 ecaille : source_color = vec3(0.25, 0.68, 1.0);
uniform vec3 ecume : source_color = vec3(0.85, 0.97, 1.0);
uniform vec3 contour : source_color = vec3(0.02, 0.09, 0.27);

varying float derriere;
varying vec3 normale;

// Le point du chemin à « l » mètres derrière le cou.
vec3 chemin(float l) {
	float fin = smoothstep(TAU * rayon * 0.72, TAU * rayon * 1.12, l);
	float vif = smoothstep(0.3, 2.2, l);
	float r = rayon - 0.55 * fin + 0.1 * vif * sin(l * 1.5 - TIME * 5.0);
	float h = hauteur - 0.6 * fin + 0.5 * (1.0 - smoothstep(0.0, 1.9, l))
		+ 0.13 * vif * sin(l * 1.1 - TIME * 4.0 + 1.0);
	float a = tour - (0.6 + 1.25 * grosseur + l) / rayon;
	return vec3(cos(a) * r, h, sin(a) * r);
}

void vertex() {
	float ancre = UV2.x;
	vec3 p = VERTEX;
	// La crinière et les moustaches flottent.
	p.x += UV2.y * 0.12 * sin(p.z * 4.0 + TIME * 6.0);
	p.y += UV2.y * 0.1 * sin(p.z * 5.0 - TIME * 5.0 + p.x * 3.0);
	p.z += ancre;
	p *= grosseur;
	float l = ancre * longueur / LONGUEUR_FORME - p.z;
	float ici = max(l, 0.0);
	vec3 centre = chemin(ici);
	vec3 avant = normalize(chemin(max(ici - 0.06, 0.0)) - chemin(ici + 0.06));
	// La tête se tourne vers la perle, et baisse un peu le museau.
	float tete = 1.0 - smoothstep(0.0, 0.7, ici);
	float c = cos(0.3 * tete);
	float s = sin(0.3 * tete);
	avant = normalize(vec3(avant.x * c - avant.z * s, avant.y - 0.25 * tete, avant.x * s + avant.z * c));
	vec3 cote = normalize(cross(vec3(0.0, 1.0, 0.0), avant));
	vec3 haut = cross(avant, cote);
	VERTEX = centre + cote * p.x + haut * p.y + avant * max(-l, 0.0);
	normale = normalize(cote * NORMAL.x + haut * NORMAL.y + avant * NORMAL.z);
	NORMAL = normale;
	derriere = l;
}

void fragment() {
	vec3 couleur = pow(COLOR.rgb, vec3(2.2));
	float eclaire = mix(0.62, 1.0, smoothstep(0.03, 0.08, dot(normalize(normale), LUMIERE)));
	if (UV.y > 1.5) {
		couleur = contour;
	} else if (UV.y > 0.5) {
		couleur *= eclaire;
		// Le même bord d'eau que le corps, sinon les pattes et la tête paraissent en plastique.
		float arete = 1.0 - abs(dot(normalize(NORMAL), VIEW));
		couleur = mix(couleur, ecume, smoothstep(0.62, 0.8, arete) * 0.5);
	} else {
		float haut = sin(UV.x * TAU);
		couleur = mix(ventre, mix(flanc, dos, smoothstep(0.32, 0.38, haut)), smoothstep(-0.28, -0.22, haut));
		// Les écailles : des arcs en quinconce.
		float rang = floor(derriere * 3.4);
		vec2 dans = vec2(1.0 - fract(derriere * 3.4), fract(UV.x * 14.0 + 0.5 * mod(rang, 2.0)) - 0.5);
		float arc = sqrt(dans.x * dans.x * 0.9 + dans.y * dans.y * 1.6);
		arc = smoothstep(0.62, 0.7, arc) * (1.0 - smoothstep(0.8, 0.88, arc));
		couleur = mix(couleur, ecaille, arc * 0.7 * step(-0.2, haut));
		// Des éclats de lumière courent de la tête à la queue : c'est de l'eau.
		float eclat = sin(UV.x * TAU * 2.0 + 1.2 * sin(derriere * 1.3 + TIME * 2.0) + 0.6)
			* sin(derriere * 1.7 - TIME * 7.0);
		couleur = mix(couleur, ecume, smoothstep(0.72, 0.86, eclat) * 0.75 * step(-0.3, haut));
		couleur *= eclaire;
		float bord = 1.0 - abs(dot(normalize(NORMAL), VIEW));
		couleur = mix(couleur, ecume, smoothstep(0.55, 0.72, bord) * 0.75);
	}
	ALBEDO = couleur;
}
