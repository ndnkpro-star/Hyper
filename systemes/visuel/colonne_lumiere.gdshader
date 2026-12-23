// colonne_lumiere.gdshader
// La colonne de lumière d'une montée de niveau (CelebrationNiveau), posée sur un cylindre ouvert.
// Comme rayon_lumiere.gdshader, mais elle RECOUVRE ce qu'il y a derrière au lieu de s'y ajouter :
// elle se voit aussi sur un sol très clair (les Ruines), et même vue de haut.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

// La couleur (sa transparence = sa force) et la hauteur du cylindre (en mètres).
uniform vec4 couleur : source_color = vec4(1.0, 0.8, 0.35, 0.6);
uniform float hauteur = 7.0;

// 1 en bas, 0 en haut.
varying float bas;

void vertex() {
	bas = clamp(0.5 - VERTEX.y / hauteur, 0.0, 1.0);
}

void fragment() {
	// 1 au milieu de la colonne, 0 sur ses deux côtés (à l'écran, de gauche à droite).
	float milieu = sqrt(max(1.0 - NORMAL.x * NORMAL.x, 0.0));
	ALBEDO = couleur.rgb;
	ALPHA = couleur.a * smoothstep(0.0, 0.75, bas) * milieu * milieu;
}
