// malus_au_sol.gdshader — la suie sous un ennemi qui brûle, la flaque sous un ennemi mouillé (atelier 3D, point 13 du 28/12/2026) : elles s'étendent avec les charges.
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, depth_draw_never;

uniform float charge : hint_range(0.0, 1.0) = 1.0;
uniform mat2 ellipse = mat2(vec2(1.0, 0.0), vec2(0.0, 1.0));

void vertex() {
	VERTEX.xz = ellipse * VERTEX.xz * smoothstep(0.0, 0.12, charge) * mix(0.5, 1.0, charge);
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ALPHA = COLOR.a * smoothstep(0.0, 0.05, charge) * mix(0.3, 1.0, charge);
}
