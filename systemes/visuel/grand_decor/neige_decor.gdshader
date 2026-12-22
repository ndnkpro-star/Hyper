// neige_decor.gdshader (étape 451)
// Les pièces du Glacier, enneigées : tout ce qui regarde vers le ciel (dessus des murs, des
// piliers, des caisses) blanchit ; au sol, la neige fait des plaques. L'aurore boréale teinte
// doucement cette neige. Pas une forme de plus à dessiner : c'est la même pièce, peinte autrement.
shader_type spatial;
render_mode diffuse_toon, specular_disabled;

uniform sampler2D palette : source_color, filter_linear_mipmap;
uniform sampler2D lueurs : source_color, filter_linear_mipmap, hint_default_black;
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
uniform float force_lueurs = 2.0;
uniform vec3 couleur_neige : source_color = vec3(0.76, 0.85, 0.95);
// La pierre est un peu assombrie et bleuie : la neige se détache.
uniform vec3 teinte_pierre : source_color = vec3(0.74, 0.83, 0.93);
uniform float quantite : hint_range(0.0, 1.0) = 1.0;
uniform vec3 aurore_verte : source_color = vec3(0.12, 0.75, 0.45);
uniform vec3 aurore_violette : source_color = vec3(0.42, 0.24, 0.85);
uniform float force_aurore = 0.16;

varying vec3 lieu;

void vertex() {
	lieu = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// La normale est vue de la caméra : on la remet dans le monde pour savoir ce qui regarde en haut.
	vec3 dessus = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 taches = texture(bruit, lieu.xz * 0.055).rgb;
	float grain = texture(bruit, lieu.xz * 0.31).b;
	float en_hauteur = smoothstep(0.12, 0.6, lieu.y);
	float seuil = mix(0.6, 0.12, en_hauteur) + (1.0 - quantite);
	float neige = smoothstep(seuil, seuil + 0.05, taches.r * 0.75 + grain * 0.25);
	neige *= smoothstep(0.5, 0.7, dessus.y);
	// Au sol, on devine les dalles sous la neige : les attaques annoncées y restent lisibles.
	neige *= mix(0.72, 1.0, en_hauteur);
	ALBEDO = mix(texture(palette, UV).rgb * teinte_pierre, couleur_neige, neige);
	float onde = 0.5 + 0.5 * sin(lieu.x * 0.16 + TIME * 0.3 + taches.b * 2.5);
	vec3 aurore = mix(aurore_verte, aurore_violette, onde);
	aurore *= 0.55 + 0.45 * sin(lieu.z * 0.13 - TIME * 0.21);
	EMISSION = texture(lueurs, UV).rgb * force_lueurs * (1.0 - neige) + aurore * force_aurore * neige;
	ROUGHNESS = 0.08;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}
