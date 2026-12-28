// zone_lumiere.gdshader — LE TRAIT DE LUMIÈRE : la matière des zones au sol (là où un coup touche), pour le héros comme pour les ennemis.
// Elle calcule elle-même la forme et la distance à son bord : un liseré fin et net, une 2e ligne juste dedans, la couleur qui monte vers le bout, et un front de lumière qui avance
// (quand il touche le bord, le coup part). Elle se règle avec materiau_zone.gd (MateriauZone). Deux triangles et un seul dessin par zone, quelle que soit la forme.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled, fog_disabled, skip_vertex_transform;

uniform vec4 couleur : source_color = vec4(1.0, 0.45, 0.1, 0.45);
uniform float pleine = 0.45;          // l'opacité (celle que donne le jeu) à partir de laquelle la zone est bien visible
uniform int forme = 0;                // 0 part de cercle (et son couloir), 1 rectangle (et son disque), 2 croix, 3 couleur unie (une forme dessinée ailleurs)
uniform float rayon = 2.5;            // le rayon, ou la longueur du rectangle ou d'une branche de la croix
uniform float demi_angle = 3.15;      // la moitié de l'ouverture (rad) ; plus de 3,14 = le cercle entier
uniform float demi_largeur = 1.0;
uniform float couloir = 0.0;          // la longueur du couloir devant la part de cercle (une charge, un tir)
uniform float autour = 0.0;           // le rayon du disque autour du personnage (avec un rectangle)
uniform float tour = 0.0;             // la forme tournée (rad) : la croix en diagonale, la page de Gambit
uniform float avancement = -1.0;      // où en est le front de lumière (0 à 1) ; moins de 0 = pas de front
uniform float eclat = 0.0;            // 1 : le coup vient de tomber, toute la zone est pleine de lumière
uniform bool remplissage = false;     // vrai : cette forme-là EST le front (le jeu l'agrandit jusqu'au bord)

const float BORD = 0.085;             // les épaisseurs, en mètres (1 m = 35 points sur le téléphone)
const float LIGNE = 0.170;
const float LIGNE_FIN = 0.215;
const float VERS_LA_CAMERA = 0.08;    // rapprochée d'autant de la caméra : jamais cachée par une dalle, sans bouger à l'écran

varying vec2 place;
varying flat vec2 taille;

void vertex() {
	taille = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[2].xyz));
	vec2 p = vec2(VERTEX.x, -VERTEX.z) * taille;       // en vrais mètres, l'avant (-Z) vers le haut
	float c = cos(tour);
	float s = sin(tour);
	place = vec2(c * p.x + s * p.y, c * p.y - s * p.x);
	taille = vec2(length(vec2(c, s) * taille), length(vec2(s, c) * taille));
	VERTEX = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX *= 1.0 - VERS_LA_CAMERA / max(length(VERTEX), 0.5);
	NORMAL = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

// Les distances signées : négatives dedans, 0 sur le bord.
float d_boite(vec2 p, float demi, float bas, float haut) {
	vec2 q = vec2(abs(p.x) - demi, abs(p.y - (bas + haut) * 0.5) - (haut - bas) * 0.5);
	return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0);
}

float d_part(vec2 p, float r, float demi) {
	float l = length(p) - r;
	if (demi > 3.13) {
		return l;
	}
	p.x = abs(p.x);
	vec2 c = vec2(sin(demi), cos(demi));
	float m = length(p - c * clamp(dot(p, c), 0.0, r));
	return max(l, m * sign(c.y * p.x - c.x * p.y));
}

vec4 dessus(vec4 dessous, vec3 c, float a) {           // un trait posé par-dessus ce qui est déjà peint
	float reste = dessous.a * (1.0 - a);
	float total = a + reste;
	return vec4((c * a + dessous.rgb * reste) / max(total, 0.0001), total);
}

void fragment() {
	float force = clamp(couleur.a / pleine, 0.0, 1.35);
	vec3 clair = mix(couleur.rgb, vec3(1.0), 0.22);
	vec3 tres_clair = mix(couleur.rgb, vec3(1.0), 0.80);
	if (forme == 3) {
		ALBEDO = mix(couleur.rgb, clair * 1.2, eclat);
		ALPHA = clamp(couleur.a, 0.0, 1.0);
	} else {
		float large = demi_largeur * taille.x;
		float r = rayon * taille.y;
		float d;                                       // la distance au bord
		float v;                                       // où l'on est, du personnage (0) au bout (1)
		float longueur = r;                            // les mètres entre les deux
		float pres = 1.0;                              // les côtés d'une part de cercle ne commencent pas sous les pieds
		if (forme == 0) {
			d = d_part(place - vec2(0.0, couloir), r, demi_angle);
			if (couloir > 0.0) {
				float cote = r * sin(min(demi_angle, 1.5708));
				d = min(d, d_boite(place, cote, 0.0, couloir + r * max(cos(demi_angle), 0.0)));
				longueur = couloir + r;
				v = max(place.y, 0.0) / longueur;
			} else {
				v = length(place) / r;
				pres = demi_angle > 3.13 ? 1.0 : smoothstep(0.10, 0.26, v);
			}
		} else if (forme == 1) {
			d = d_boite(place, large, 0.0, r);
			v = max(place.y, 0.0) / r;
			if (autour > 0.0) {
				d = min(d, length(place) - autour * taille.y);
				v = max(v, length(place) / r);
			}
		} else {
			d = min(d_boite(place, large, -r, r), d_boite(place.yx, large, -r, r));
			v = max(abs(place.x), abs(place.y)) / r;
		}
		float net = max(fwidth(d), 0.0001);
		float dedans = clamp(0.5 - d / net, 0.0, 1.0);
		float loin = -d;                               // en mètres depuis le bord, vers l'intérieur
		v = clamp(v, 0.0, 1.0);
		float du_bout = longueur * (1.0 - v);
		vec4 peint;
		if (remplissage) {                             // le front : une traîne de lumière, et sa tête blanche
			float bande = clamp(1.0 - du_bout / max(0.26 * rayon, 0.05), 0.0, 1.0);
			peint = vec4(clair, 0.46 * bande * bande);
			peint = dessus(peint, tres_clair * 1.3, 1.0 - smoothstep(0.075 - net, 0.075 + net, du_bout));
			peint.a = mix(peint.a * min(force, 1.0), couleur.a, eclat);
			peint.rgb = mix(peint.rgb, couleur.rgb * 1.15, eclat);
		} else {
			peint = vec4(couleur.rgb, mix(0.10, 0.52, v * v) * force);
			if (avancement >= 0.0) {
				float bande = v < avancement ? clamp((v - avancement + 0.26) / 0.26, 0.0, 1.0) : 0.0;
				peint = dessus(peint, clair, 0.46 * bande * bande);
				float tete = abs(longueur * (v - avancement));
				peint = dessus(peint, tres_clair * 1.3, 1.0 - smoothstep(0.04 - net, 0.04 + net, tete));
			}
			peint = dessus(peint, clair * 1.2, eclat * 0.75);
			float ligne = smoothstep(LIGNE - net, LIGNE, loin) * (1.0 - smoothstep(LIGNE_FIN, LIGNE_FIN + net, loin));
			peint = dessus(peint, couleur.rgb * 0.92, 0.85 * ligne * pres * min(force * 1.6, 1.0));
			float bord = 1.0 - smoothstep(BORD, BORD + net, loin);
			peint = dessus(peint, clair * 1.35, bord * pres * min(force * 1.9, 1.0));
		}
		ALBEDO = peint.rgb;
		ALPHA = clamp(peint.a, 0.0, 1.0) * dedans;
	}
}
