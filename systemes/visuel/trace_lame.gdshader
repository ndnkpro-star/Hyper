// trace_lame.gdshader
// La trace lumineuse d'un coup d'épée (étape 520, voir TraceLame) : elle se dessine le long de l'arc
// (UV.x : 0 au départ du coup, 1 à la fin) puis s'efface par la queue. UV.y : 0 au bord intérieur,
// 1 au bord tranchant (blanc, souligné d'un trait de couleur) ; entre les deux, la couleur du coup, de
// plus en plus transparente. Elle se dessine PAR-DESSUS les personnages (depth_test_disabled) : vue de
// la caméra, une trace juste devant le héros serait sinon cachée par lui et par l'ennemi (étape 523).
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never,
	depth_test_disabled, blend_mix;

uniform vec4 couleur : source_color = vec4(0.8, 0.9, 1.0, 1.0);
// 0 = rien ; 1 = tout l'arc est dessiné ; 1 + longueur de la queue = tout s'est effacé.
uniform float avance = 0.0;
uniform float queue = 0.9;

void fragment() {
	float derriere = avance - UV.x;
	float visible = step(0.0, derriere) * (1.0 - smoothstep(queue * 0.35, queue, derriere));
	float tranchant = smoothstep(0.55, 0.75, UV.y) * (1.0 - smoothstep(0.86, 0.94, UV.y));
	// La couleur du coup, plus vive : un bleu pâle se perdait sur un sol clair.
	vec3 vive = pow(couleur.rgb, vec3(2.4));
	// Des stries le long de la lame : le coup a l'air rapide.
	float stries = 0.75 + 0.25 * sin(UV.y * 42.0);
	float corps = pow(UV.y, 1.2) * 0.85 * stries;
	ALBEDO = mix(vive, vec3(1.0), tranchant * 0.92);
	ALPHA = clamp(max(corps, tranchant), 0.0, 1.0) * visible * couleur.a;
}
