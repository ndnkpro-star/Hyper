// source_resurgence.gdshader (étape 530)
// La surface de l'eau de la Résurgence : bleue et vive, des ronds qui s'écartent de la source, un
// filet de lumière qui bouge, et une grosse bordure d'écume : on voit tout de suite jusqu'où va le
// sort. « pouls » (0 -> 1) : l'onde brillante de chaque Mouillé, du centre jusqu'au bord.
// La forme est un carré de -1,1 à 1,1, agrandi au rayon du sort.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform float rayon = 3.0;
uniform float presence : hint_range(0.0, 1.0) = 1.0;
uniform float pouls = 1.0;
uniform vec3 profond : source_color = vec3(0.06, 0.32, 0.88);
uniform vec3 clair : source_color = vec3(0.28, 0.72, 1.0);
uniform vec3 ecume : source_color = vec3(0.93, 0.99, 1.0);

varying vec2 lieu;

void vertex() {
	lieu = VERTEX.xz * rayon;
}

void fragment() {
	float loin = length(lieu);
	float angle = atan(lieu.y, lieu.x);
	float pixel = max(fwidth(lieu.x), fwidth(lieu.y)) * 0.8;
	// Le bord ondule un peu (un nombre entier de vagues : pas de coupure).
	float bord = rayon - 0.08 + 0.06 * sin(angle * floor(rayon * 3.0) + TIME * 1.9)
		+ 0.04 * sin(angle * floor(rayon * 5.0) - TIME * 2.6);
	float dedans = 1.0 - smoothstep(bord - pixel, bord + pixel, loin);
	vec3 couleur = mix(clair, profond, smoothstep(0.0, rayon * 0.85, loin));
	float opacite = 0.5;
	// Le filet de lumière au fond de l'eau.
	float a = sin(lieu.x * 2.3 + TIME * 1.1 + 1.3 * sin(lieu.y * 1.7 + TIME * 0.7));
	float b = sin(lieu.y * 2.3 - TIME * 0.9 + 1.3 * sin(lieu.x * 1.9 - TIME * 0.6));
	float filet = 1.0 - smoothstep(0.06, 0.16, abs(a * b));
	couleur = mix(couleur, clair, filet * 0.55);
	opacite += filet * 0.14;
	// Les ronds qui s'écartent de la source, coupés par endroits.
	float rang = loin / 1.5 - TIME * 0.6;
	float rond = fract(rang);
	float cercle_rond = smoothstep(0.8, 0.86, rond) * (1.0 - smoothstep(0.93, 0.98, rond));
	cercle_rond *= smoothstep(-0.35, 0.0, sin(angle * 3.0 + floor(rang) * 2.4));
	couleur = mix(couleur, ecume, cercle_rond * 0.65);
	opacite += cercle_rond * 0.25;
	// L'onde du Mouillé.
	float ici = pouls * rayon;
	float onde = smoothstep(ici - 0.7, ici, loin) * (1.0 - smoothstep(ici, ici + 0.06, loin));
	onde *= 1.0 - smoothstep(0.75, 1.0, pouls);
	couleur = mix(couleur, ecume, onde * 0.8);
	opacite += onde * 0.4;
	// L'écume du bord : un gros ruban, puis un mince.
	float gros = smoothstep(bord - 0.26 - pixel, bord - 0.26 + pixel, loin);
	float mince = smoothstep(bord - 0.52 - pixel, bord - 0.52 + pixel, loin)
		* (1.0 - smoothstep(bord - 0.44 - pixel, bord - 0.44 + pixel, loin));
	couleur = mix(couleur, ecume, max(gros * 0.95, mince * 0.6));
	opacite = max(opacite, max(gros * 0.95, mince * 0.75));
	ALBEDO = couleur;
	ALPHA = clamp(opacite, 0.0, 1.0) * dedans * presence;
}
