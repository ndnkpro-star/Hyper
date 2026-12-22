// mer_decor.gdshader (étape 447)
// La grande étendue tout en bas, autour des salles : une banquise (Glacier), une mer de brume
// (Crypte), une mer de lave (Volcan). Un seul grand carré : presque rien à dessiner.
// L'image « bruit » (dessiner_images.py) donne les taches (rouge, bleu) et les fissures (vert).
shader_type spatial;
render_mode unshaded, fog_disabled;

uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
uniform vec3 couleur_sombre : source_color = vec3(0.1, 0.2, 0.4);
uniform vec3 couleur_claire : source_color = vec3(0.3, 0.5, 0.7);
uniform vec3 couleur_fissures : source_color = vec3(0.05, 0.1, 0.25);
uniform vec3 couleur_loin : source_color = vec3(0.45, 0.6, 0.8);
// Combien de fois l'image se répète par mètre, et la vitesse à laquelle elle dérive.
uniform float echelle = 0.03;
uniform float vitesse = 0.004;
// 0 = pas de fissures ; 1 = des fissures franches. Force > 1 : elles brillent (lave).
uniform float fissures : hint_range(0.0, 1.0) = 1.0;
uniform float force_fissures = 1.0;
// Plus il est grand (0 à 1), plus les fissures sont fines : 0,86 = environ 1/6 de la surface.
uniform float seuil_fissures : hint_range(0.0, 1.0) = 0.86;
// Le milieu de la salle (x, z), et à quelles distances (m) la couleur devient celle du lointain.
uniform vec2 milieu = vec2(0.0);
uniform float debut_loin = 18.0;
uniform float fin_loin = 70.0;

varying vec3 lieu;

void vertex() {
	lieu = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 place = lieu.xz * echelle;
	vec2 derive = vec2(TIME * vitesse, TIME * vitesse * 0.6);
	vec3 grand = texture(bruit, place + derive).rgb;
	vec3 fin = texture(bruit, place * 2.3 - derive * 0.7 + grand.r * 0.07).rgb;
	// Deux marches de couleur (style dessin animé) au lieu d'un dégradé.
	float taches = step(0.42, grand.r) * 0.45 + step(0.6, fin.b) * 0.55;
	vec3 couleur = mix(couleur_sombre, couleur_claire, taches);
	float fissure = smoothstep(seuil_fissures, seuil_fissures + 0.07, fin.g) * fissures;
	float battement = 0.8 + 0.2 * sin(TIME * 1.1 + grand.b * 9.0);
	couleur = mix(couleur, couleur_fissures * force_fissures * battement, fissure);
	float loin = smoothstep(debut_loin, fin_loin, distance(lieu.xz, milieu));
	ALBEDO = mix(couleur, couleur_loin, loin);
}
