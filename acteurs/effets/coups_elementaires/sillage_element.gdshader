// sillage_element.gdshader — la matière du sillage dessiné par sillage_element.gd : la couleur de chaque sommet, sa force dans l'opacité (plus de 1 : elle a son halo).
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

void fragment() {
	ALBEDO = COLOR.rgb * COLOR.a * 2.5;
}
