// grande_roue.gdshader (étape 461)
// Le dessin d'une grande roue dentée à plat dans le sol : le creux sombre, les dents de cuivre, une
// couronne, six rayons de laiton, un moyeu d'acier. « angle » la fait tourner (GrandeRoue).
shader_type spatial;
render_mode diffuse_toon, specular_disabled;

uniform float rayon = 3.0;
uniform float angle = 0.0;
uniform float eclat : hint_range(0.0, 1.0) = 0.0;
uniform vec3 creux : source_color = vec3(0.13, 0.11, 0.13);
uniform vec3 cuivre : source_color = vec3(0.7, 0.38, 0.21);
uniform vec3 plateau : source_color = vec3(0.32, 0.2, 0.16);
uniform vec3 laiton : source_color = vec3(0.86, 0.63, 0.26);
uniform vec3 acier : source_color = vec3(0.55, 0.58, 0.63);
uniform vec3 foudre : source_color = vec3(0.65, 0.72, 1.0);

const float DENTS = 20.0;
const float RAYONS = 6.0;

varying vec2 lieu;

void vertex() {
	lieu = VERTEX.xz;
}

float dedans(float distance_au_centre, float bord, float pixel) {
	return 1.0 - smoothstep(bord - pixel, bord + pixel, distance_au_centre);
}

void fragment() {
	float pixel = max(fwidth(lieu.x), fwidth(lieu.y)) * 0.7;
	float loin = length(lieu);
	float tour = (atan(lieu.y, lieu.x) + angle) / TAU;
	// Les dents : le bord avance et recule en faisant le tour.
	float dent = abs(fract(tour * DENTS) - 0.5) * 2.0;
	float bord = mix(rayon, rayon * 0.88, smoothstep(0.42, 0.62, dent));
	vec3 couleur = mix(creux, cuivre, dedans(loin, bord, pixel));
	couleur = mix(couleur, laiton, dedans(abs(loin - rayon * 0.82), rayon * 0.012 + 0.01, pixel));
	couleur = mix(couleur, plateau, dedans(loin, rayon * 0.74, pixel));
	// Les six rayons, plus larges vers le moyeu.
	float ecart = (fract(tour * RAYONS) - 0.5) / RAYONS * TAU * loin;
	float un_rayon = dedans(abs(ecart), mix(0.3, 0.15, loin / rayon), pixel);
	couleur = mix(couleur, laiton, un_rayon * dedans(loin, rayon * 0.75, pixel));
	couleur = mix(couleur, cuivre, dedans(loin, rayon * 0.27, pixel));
	couleur = mix(couleur, acier, dedans(loin, rayon * 0.2, pixel));
	couleur = mix(couleur, creux, dedans(loin, rayon * 0.07, pixel));
	ALBEDO = mix(couleur, foudre, eclat * 0.6);
	EMISSION = foudre * eclat * 0.8;
	ROUGHNESS = 0.05;
}
