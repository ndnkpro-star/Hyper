// flammes_au_sol.gdshader (étape 615) — les flammes d'une zone de feu (FeuAuSol) : toutes les copies d'une même flamme (MultiMesh), chacune avec sa danse. Un seul dessin par zone.
// UV.y : la hauteur sur la flamme (0 = le pied, 1 = la pointe) ; UV2.x : 0 la flamme rouge, 1 son cœur jaune. Elles restent debout et tournées vers la caméra : le cœur jaune est devant, comme sur le feu de l'atelier 3D.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, skip_vertex_transform;

uniform float vie : hint_range(0.0, 1.0) = 0.0;
uniform float decalage = 0.0;

varying flat vec3 teinte;

void vertex() {
	float phase = float(INSTANCE_ID) * 2.4 + decalage;
	float h = UV.y;
	teinte = UV2.x < 0.5 ? vec3(0.888, 0.017, 0.003) : vec3(1.7, 0.97, 0.037);
	// Chacune prend feu à son tour, puis respire.
	float debut = fract(phase * 0.37) * 0.45;
	float taille = smoothstep(debut, debut + 0.55, vie) * (0.88 + 0.12 * sin(TIME * 2.3 + phase * 5.0));
	vec3 p = VERTEX;
	p.y *= 0.86 + 0.16 * sin(TIME * 8.3 + phase * 3.1);
	p.x += (0.10 * sin(TIME * 5.2 + phase + h * 2.4) + 0.04 * sin(TIME * 11.0 + phase * 1.7)) * h * h;
	vec3 pied = MODEL_MATRIX[3].xyz;
	float large = length(MODEL_MATRIX[0].xyz) * taille;
	float haut = length(MODEL_MATRIX[1].xyz) * taille;
	vec3 droite = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	vec3 devant = vec3(-droite.z, 0.0, droite.x);
	vec3 lieu = pied + (droite * p.x + devant * p.z) * large + vec3(0.0, p.y * haut + 0.02, 0.0);
	VERTEX = (VIEW_MATRIX * vec4(lieu, 1.0)).xyz;
}

void fragment() {
	ALBEDO = teinte;
}
