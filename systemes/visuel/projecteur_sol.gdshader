// projecteur_sol.gdshader
// La tache de lumière d'un projecteur du Cirque (étape 465), posée à plat sur le sol : pâle au
// milieu, un bord net et doré. Elle s'AJOUTE à la couleur du sol, comme une vraie lumière.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;

uniform vec4 couleur : source_color = vec4(1.0, 0.84, 0.5, 1.0);
uniform float force = 0.34;
// (Le bord suit la même force : plus léger quand les trois ronds se croisent sur la vedette.)

void fragment() {
	float loin = length(UV - vec2(0.5)) * 2.0;
	float dedans = 1.0 - smoothstep(0.94, 0.99, loin);
	float bord = smoothstep(0.86, 0.93, loin) * dedans;
	ALBEDO = couleur.rgb;
	ALPHA = force * dedans * mix(1.0, 0.7, loin) + 1.3 * force * bord;
}
