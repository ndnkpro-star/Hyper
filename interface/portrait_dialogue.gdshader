// Le personnage d'un dialogue : le bas de son image s'efface en douceur dans la boîte de verre.
shader_type canvas_item;

void fragment() {
	COLOR.a *= 1.0 - smoothstep(0.84, 1.0, UV.y);
}
