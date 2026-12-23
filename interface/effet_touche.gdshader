// effet_touche.gdshader
// Le héros est touché (étape 484) : les bords de l'écran rougissent, surtout du côté du coup.
// Sa vie est basse (étape 490) : tous les bords battent comme un cœur.
shader_type canvas_item;

// La couleur des bords ; la force du moment (0 = rien, 1 = très fort).
uniform vec4 couleur : source_color = vec4(0.8, 0.02, 0.04, 1.0);
uniform float force : hint_range(0.0, 1.0) = 0.0;
// Le côté de l'écran d'où vient le coup (x vers la droite, y vers le bas) ; (0, 0) = partout pareil.
uniform vec2 cote = vec2(0.0, 0.0);
// Le battement du cœur (0 = rien) : pareil sur tous les bords.
uniform float coeur : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	// De -1 à 1 : le centre de l'écran est à (0, 0).
	vec2 ecart = (UV - vec2(0.5)) * 2.0;
	// 0 au centre, 1 au milieu d'un bord, plus dans les coins.
	float bord = length(ecart);
	// Le côté du coup : 1 en face, 0 à l'opposé.
	float face = dot(cote, cote) > 0.0 ? 0.5 + 0.5 * dot(ecart / max(bord, 0.001), cote) : 0.75;
	// Du côté du coup, le rouge avance plus loin vers le centre, et il est plus fort.
	float debut = mix(0.78, 0.45, face);
	float part = smoothstep(debut, 1.25, bord) * mix(0.45, 1.0, face);
	// Le battement avance un peu vers le centre quand il est fort.
	float bat = smoothstep(mix(0.95, 0.68, coeur), 1.38, bord) * coeur;
	COLOR = vec4(couleur.rgb, max(part * force, bat));
}
