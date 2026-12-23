// Le personnage d'un dialogue : le bas de son image s'efface en douceur dans la boîte de verre, et
// ses côtés aussi (un bras écarté n'est jamais coupé net).
shader_type canvas_item;

void fragment() {
	COLOR.a *= 1.0 - smoothstep(0.84, 1.0, UV.y);
	COLOR.a *= smoothstep(0.0, 0.06, UV.x) * (1.0 - smoothstep(0.93, 1.0, UV.x));
}
