// projecteur_faisceau.gdshader
// Le faisceau d'un projecteur du Cirque (étape 465) : un cône de lumière très léger, plus visible
// près de la lampe, qui s'efface sur ses bords.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec4 couleur : source_color = vec4(1.0, 0.84, 0.5, 1.0);
uniform float force = 0.17;
uniform float longueur = 9.0;

varying float haut;

void vertex() {
	haut = VERTEX.y / longueur + 0.5;
}

void fragment() {
	float de_face = abs(dot(normalize(NORMAL), VIEW));
	ALBEDO = couleur.rgb;
	ALPHA = force * pow(de_face, 1.6) * mix(0.35, 1.0, haut);
}
