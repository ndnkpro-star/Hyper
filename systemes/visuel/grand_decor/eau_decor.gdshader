// eau_decor.gdshader (étape 449)
// L'eau des Ruines (ruisseau et bassin) : des reflets qui ondulent, de l'écume au bord. Un peu
// transparente, et elle n'écrit pas sa profondeur : les cercles des attaques, au sol, restent
// visibles par-dessus. Couleur des sommets : rouge = 0 au bord, 1 au milieu.
shader_type spatial;
render_mode unshaded, depth_draw_never;

uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
uniform vec3 couleur_bord : source_color = vec3(0.45, 0.78, 0.74);
uniform vec3 couleur_fond : source_color = vec3(0.13, 0.44, 0.56);
uniform vec3 couleur_reflet : source_color = vec3(0.86, 0.98, 0.94);
// La direction et la vitesse du courant (m/s).
uniform vec2 courant = vec2(0.6, 0.0);
uniform float opacite : hint_range(0.0, 1.0) = 0.93;

varying vec3 lieu;

void vertex() {
	lieu = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float profond = COLOR.r;
	vec2 place = lieu.xz - courant * TIME;
	float vague = texture(bruit, place * 0.09).r;
	// Les reflets : le réseau clair du bruit, déformé par une autre vague.
	vec2 tordu = place * 0.17 + vec2(vague * 0.12, sin(TIME * 0.5 + vague * 6.0) * 0.02);
	float reflet = smoothstep(0.66, 0.74, texture(bruit, tordu).g);
	vec3 couleur = mix(couleur_bord, couleur_fond, smoothstep(0.1, 0.75, profond + (vague - 0.5) * 0.3));
	couleur = mix(couleur, couleur_reflet, reflet * (0.25 + 0.45 * profond));
	// L'écume : un trait clair, un peu irrégulier, tout au bord.
	float ecume = 1.0 - smoothstep(0.05, 0.12, profond + (vague - 0.5) * 0.08);
	couleur = mix(couleur, couleur_reflet, ecume * 0.7);
	ALBEDO = couleur;
	ALPHA = opacite;
}
