shader_type canvas_item;
// Dunyanin rengi: fade 1 = solgun, 0 = tam renkli
uniform float fade : hint_range(0.0, 1.0) = 0.0;
void fragment() {
	vec4 c = COLOR;
	float g = dot(c.rgb, vec3(0.3, 0.59, 0.11));
	COLOR = vec4(mix(c.rgb, vec3(g) * vec3(1.0, 1.01, 1.04), fade * 0.86), c.a);
}
