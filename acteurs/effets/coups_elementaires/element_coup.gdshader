// element_coup.gdshader — l'élément autour d'une lame, d'un poing, d'un pied, d'un projectile (atelier 3D, point 12 du 28/12/2026). Un seul dessin par forme : la couleur est sur les sommets, et tout
// le mouvement est fait ici, sans animation : les flammes dansent, l'eau et le vent tournent, l'éclair change de forme 16 fois par seconde, les braises et les gouttes s'envolent.
// (Ce que veulent dire COLOR, UV, UV2 et NORMAL : en tête de modeles/coups_elementaires/construire.py, dépôt hyper-atelier-3d.)
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;

// De 0 (rien) à 1 : l'élément s'allume et s'éteint.
uniform float presence : hint_range(0.0, 1.0) = 1.0;
// Vers où partent les flammes et les petits morceaux.
uniform vec3 fuite = vec3(0.0, 1.0, 0.0);
// Pour que deux projectiles côte à côte ne bougent pas pareil.
uniform float decalage = 0.0;

void vertex() {
	float temps = TIME + decalage;
	vec3 p = VERTEX;
	if (UV.y > 9.5) {
		// un petit morceau : il naît, s'envole, rapetisse, et recommence
		float vie = fract(UV.y - 10.0 + temps * 2.3);
		vec3 centre = NORMAL * UV2.x;
		centre.y = UV2.y;
		p = centre + (p - centre) * sin(vie * PI) + (fuite * 0.55 + NORMAL * 0.12) * (vie - 0.4);
	} else if (UV.y > 0.995) {
		// un éclair : trois dessins qui se relaient
		if (abs(floor(mod(temps * 16.0, 3.0)) - floor(UV.y - 0.5)) > 0.5) {
			p = vec3(0.0);
		}
	} else {
		// une surface souple : plus on est loin du pied, plus elle danse
		float onde = sin(temps * 27.0 + UV.y * 40.0 + dot(p, vec3(9.0, 7.0, 11.0)));
		p += fuite * onde * 0.09 * UV2.x * UV2.x;
	}
	float tour = temps * UV.x * TAU;
	p.xz = mat2(vec2(cos(tour), sin(tour)), vec2(-sin(tour), cos(tour))) * p.xz;
	VERTEX = p * presence;
}

void fragment() {
	ALBEDO = COLOR.rgb * COLOR.a * 2.5;
}
