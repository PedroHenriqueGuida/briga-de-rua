shader_type canvas_item;
// Ilusao de giro no eixo Y para sprites de lado (foto plana).
// O lado que "vai para longe" fica mais baixo e mais escuro (trapezio, como uma carta girando),
// e o corpo fica um pouco mais estreito. A distorcao e feita pixel a pixel (cada ponto busca de onde
// vem a cor), entao funciona mesmo com o corpo estreito no meio de um quadro largo.
// Nada e desenhado de novo: so a placa de video lendo a imagem que ja existe.

uniform float giro = 0.0;       // -1..1: positivo = o lado +x (direita local) vai para longe
uniform float largura = 1.0;    // achatamento na virada (passa pelo "fino" ao trocar de lado)
uniform float forca = 0.15;     // diferenca de altura entre o lado de perto e o de longe
uniform float meia = 70.0;      // meia largura do CORPO, a partir do pe (x = 0)
uniform float espelho = 1.0;    // -1 quando o sprite esta virado (flip_h)
uniform vec2 quadro_min = vec2(-160.0, -278.0);   // retangulo do quadro em coordenadas locais
uniform vec2 quadro_max = vec2(160.0, 10.0);
// volume (sprite stacking do Jardim de Aventuras, modo "de perfil"): copias mais escuras atras
// formam a espessura; quando gira, a lateral aparece do lado certo
uniform int camadas = 10;           // 0 desliga
uniform float espessura = 26.0;     // espessura total em px
global uniform int volume_camadas;  // limite do modo leve (Ctl): 10 normal, 3 no leve

varying vec2 pos;
varying vec4 cor;

void vertex() {
	pos = VERTEX;
	cor = COLOR;
}

void fragment() {
	float g = abs(giro);
	float lado = clamp(pos.x / meia, -1.0, 1.0);
	float longe = 0.5 + 0.5 * sign(giro) * lado;       // 1 no lado de longe, 0 no de perto
	float s = 1.0 - forca * g * (longe - 0.4);         // perto cresce um pouco, longe encolhe (o pe fica no chao)
	float w = largura * (1.0 - 0.08 * g);
	vec2 q = vec2(pos.x / w, pos.y / s);               // de onde vem a cor
	vec2 px = vec2(TEXTURE_PIXEL_SIZE.x * espelho, TEXTURE_PIXEL_SIZE.y);
	// passo de cada copia: um pouco para tras (contra a frente) e para cima; girando, puxa para o lado
	vec2 passo = vec2(-0.1 * espelho - 0.18 * giro, -0.22) * espessura / max(float(min(camadas, volume_camadas)), 1.0);
	vec3 soma = vec3(0.0);
	float a = 0.0;
	int n = min(camadas, volume_camadas);
	for (int j = 0; j <= n; j++) {
		vec2 qj = q - passo * float(j);
		if (qj.x < quadro_min.x || qj.x > quadro_max.x || qj.y < quadro_min.y || qj.y > quadro_max.y) {
			continue;
		}
		vec4 c = texture(TEXTURE, UV + (qj - pos) * px);
		float dk = 1.0;
		if (j > 0) {
			dk = 0.25 + 0.45 * (1.0 - float(j) / float(n));   // a de tras mais escura
		}
		soma += (1.0 - a) * c.rgb * dk * c.a;
		a += (1.0 - a) * c.a;
		if (a > 0.995) {
			break;
		}
	}
	float luz = 1.0 - 0.12 * g * longe;
	vec3 rgb = a > 0.0 ? soma / a : vec3(0.0);
	COLOR = vec4(rgb * luz, a) * cor;
}
