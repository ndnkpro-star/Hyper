// feu_au_sol.gdshader (étape 615) — le SOL d'une zone de feu, de n'importe quelle forme : la lave et ses croûtes noires, avec les couleurs du feu de l'atelier 3D.
// Tout est dans la forme (FeuAuSol) : la matière dans UV2.x (0 la lave, 1 le liseré rouge d'un feu d'ennemi, 2 à 4 les croûtes), et dans UV le point où chaque sommet se replie : la zone naît d'une ligne (ou d'un
// point) qui s'élargit, et s'éteint en se refermant dessus. Un seul dessin, sans transparence.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, skip_vertex_transform;

uniform float vie : hint_range(0.0, 1.0) = 0.0;
// Rapprochée d'autant (m) de la caméra, sans bouger à l'écran : deux feux l'un sur l'autre ne clignotent pas (voir RANGS). Bien moins que les zones d'attaque (0,08).
uniform float vers_la_camera = 0.0;

varying vec2 place;
varying flat vec3 teinte;

void vertex() {
	vec3 p = vec3(mix(UV.x, VERTEX.x, vie), VERTEX.y, mix(UV.y, VERTEX.z, vie));
	place = p.xz;
	// (Les matières de modeles/effets/sorts/feu_grand.glb, écrites « comme à l'écran » : Godot 4.7 les rend linéaires lui-même.)
	if (UV2.x < 0.5) {
		teinte = vec3(1.25, 0.5, 0.05);
	} else if (UV2.x < 1.5) {
		teinte = vec3(1.25, 0.02, 0.08);
	} else if (UV2.x < 2.5) {
		teinte = vec3(0.135, 0.049, 0.040);
	} else if (UV2.x < 3.5) {
		teinte = vec3(0.184, 0.071, 0.045);
	} else {
		teinte = vec3(0.100, 0.036, 0.034);
	}
	VERTEX = (MODELVIEW_MATRIX * vec4(p, 1.0)).xyz;
	VERTEX *= 1.0 - vers_la_camera / max(length(VERTEX), 0.5);
}

void fragment() {
	float braise = 0.93 + 0.07 * sin(TIME * 3.1 + place.x * 1.9 + place.y * 1.3);
	ALBEDO = teinte * braise;
}
