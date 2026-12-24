// ruban_typhon.gdshader (étape 535)
// Le ruban d'eau du Typhon mystique 1 et 2 : derrière chaque orbe, une traînée épaisse qui s'affine et se
// tord comme un vrai ruban ; dès qu'il y a assez d'orbes, les traînées se rejoignent en un anneau.
// La forme (modeles/effets/typhon_eau.glb, « Ruban ») est un tube : UV.x = la place sur le cercle (0 à 1),
// UV.y = la place autour du tube. Un seul dessin pour toutes les orbes.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_back;

const vec3 LUMIERE = vec3(0.31, 0.88, 0.36);

uniform float tour = 0.0;
uniform float orbes = 3.0;
uniform float presence : hint_range(0.0, 1.0) = 1.0;
uniform float rayon = 2.0;
uniform float hauteur = 0.8;
// La longueur d'une traînée (en radians sur le cercle).
uniform float trainee = 2.4;
// (Foncées exprès : la lumière du jeu les éclaircit beaucoup, et les orbes, claires, doivent ressortir.)
uniform vec3 sombre : source_color = vec3(0.03, 0.22, 0.68);
uniform vec3 clair : source_color = vec3(0.09, 0.48, 0.92);
uniform vec3 ecume : source_color = vec3(0.92, 0.99, 1.0);

varying float derriere;
varying float corps;
varying vec3 normale;

void vertex() {
	float a = UV.x * TAU;
	// Tout est compté depuis l'orbe : l'eau tourne avec elle.
	float b = tour - a;
	float nombre = max(orbes, 1.0);
	float loin = fract(b * nombre / TAU) * TAU / nombre;
	float epais = pow(1.0 - clamp(loin / trainee, 0.0, 1.0), 0.8);
	// L'anneau fermé : jamais plus mince que ça quand il y a beaucoup d'orbes.
	epais = max(epais, 0.42 * smoothstep(2.0, 7.0, nombre)) * presence;
	float torsion = TIME * 2.4 - b * 2.0;
	float c = cos(torsion);
	float s = sin(torsion);
	vec2 coupe = vec2(VERTEX.x * 0.29, VERTEX.y * 0.1) * epais;
	coupe = vec2(coupe.x * c - coupe.y * s, coupe.x * s + coupe.y * c);
	vec2 dehors = vec2(VERTEX.x * 0.1, VERTEX.y * 0.29);
	dehors = normalize(vec2(dehors.x * c - dehors.y * s, dehors.x * s + dehors.y * c));
	float r = rayon + 0.07 * sin(3.0 * b + TIME * 4.0) + coupe.x;
	float h = hauteur + 0.12 * sin(2.0 * b + TIME * 3.0) + coupe.y;
	VERTEX = vec3(cos(a) * r, h, sin(a) * r);
	normale = vec3(cos(a) * dehors.x, dehors.y, sin(a) * dehors.x);
	NORMAL = normale;
	derriere = b;
	corps = epais;
}

void fragment() {
	vec3 couleur = mix(sombre, clair, smoothstep(-0.04, 0.04, dot(normalize(normale), LUMIERE)));
	// Des filets de lumière qui filent dans l'eau.
	float filet = 0.6 * sin(UV.y * TAU * 2.0 + 0.8 * sin(derriere * 4.0 - TIME * 5.0))
		+ 0.4 * sin(derriere * 9.0 + UV.y * TAU - TIME * 6.0);
	filet = smoothstep(0.6, 0.72, filet) * 0.85;
	// Le bord d'écume.
	float bord = smoothstep(0.58, 0.72, 1.0 - abs(dot(normalize(NORMAL), VIEW))) * 0.9;
	float blanc = max(filet, bord);
	ALBEDO = mix(couleur, ecume, blanc);
	ALPHA = mix(0.9, 0.98, blanc) * smoothstep(0.0, 0.22, corps);
}
