shader_type canvas_item;

uniform vec4 kontur_rengi : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float kontur_kalinligi : hint_range(0.0, 6.0) = 3.0;
uniform vec4 golge_rengi : source_color = vec4(0.0, 0.0, 0.0, 0.4);
uniform vec2 golge_kaymasi = vec2(2.0, 4.0);

varying vec4 renk;

void vertex() {
	renk = COLOR;
}

void fragment() {
	vec2 p = TEXTURE_PIXEL_SIZE;
	vec2 golge_uv = UV - golge_kaymasi * p;
	vec4 marul = texture(TEXTURE, UV);
	float kontur = marul.a;
	float golge = texture(TEXTURE, golge_uv).a;
	// Marulun etrafını 16 yönde genişletip kontur ve gölge alanını bul
	for (int i = 0; i < 16; i++) {
		float aci = 6.2832 * float(i) / 16.0;
		vec2 yon = vec2(cos(aci), sin(aci)) * p * kontur_kalinligi;
		kontur = max(kontur, max(texture(TEXTURE, UV + yon).a, texture(TEXTURE, UV + yon * 0.5).a));
		golge = max(golge, max(texture(TEXTURE, golge_uv + yon).a, texture(TEXTURE, golge_uv + yon * 0.5).a));
	}
	kontur *= kontur_rengi.a;
	golge *= golge_rengi.a;
	vec4 sonuc = vec4(mix(golge_rengi.rgb, kontur_rengi.rgb, kontur), kontur + golge * (1.0 - kontur));
	sonuc = vec4(mix(sonuc.rgb, marul.rgb, marul.a), marul.a + sonuc.a * (1.0 - marul.a));
	COLOR = sonuc * renk;
}
