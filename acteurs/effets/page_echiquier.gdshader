// page_echiquier.gdshader (étape 527)
// La page géante de Gambit : un damier crème et noir bordé d'or, qui se courbe en tournant.
// « courbe » la gonfle au milieu, « opacite » laisse voir ce qu'il y a dessous.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled;

uniform vec2 taille = vec2(17.0, 34.0);
uniform float courbe = 0.0;
uniform float opacite : hint_range(0.0, 1.0) = 0.6;
uniform vec3 clair : source_color = vec3(0.96, 0.92, 0.82);
uniform vec3 sombre : source_color = vec3(0.1, 0.1, 0.13);
uniform vec3 dore : source_color = vec3(1.0, 0.76, 0.32);

varying vec2 lieu;

void vertex() {
	lieu = UV * taille;
	VERTEX.y += sin(UV.x * PI) * courbe;
}

void fragment() {
	vec2 cases = floor((lieu - 1.0) / ((taille - 2.0) / vec2(4.0, 8.0)));
	vec3 teinte = mod(cases.x + cases.y, 2.0) < 0.5 ? clair : sombre;
	vec2 bord = min(lieu, taille - lieu);
	float marge = min(bord.x, bord.y);
	teinte = marge < 1.0 ? sombre : teinte;
	teinte = marge > 0.45 && marge < 0.75 ? dore : teinte;
	ALBEDO = teinte;
	ALPHA = opacite;
}
