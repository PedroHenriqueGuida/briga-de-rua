# Briga de Rua — fase teste (Godot 4.7)

Abra a pasta no Godot 4.7 e rode (F5). O jogo começa no menu de escolha de personagem (`scenes/menu.tscn`). A fase é a `scenes/main.tscn`.

## Controles

| Ação | Celular | Teclado |
|---|---|---|
| Andar (lados e profundidade) | joystick na metade esquerda (aparece onde você toca) | setas ou WASD |
| Soco / combo de 3 | SOCO | J ou Z |
| Pulo (soco no ar = voadora) | PULO | K, X ou Espaço |
| Especial (gasta 8 de vida, derruba todos em volta) | ESPECIAL | L ou C |
| Magia (bola de energia) | baixo → frente + SOCO (pode ser bem rápido; também fecha o combo) | ↓ → + J |
| Pedrada (pega a pedra no chão e taca) | dois toquinhos rápidos no lado do joystick (à direita ou à esquerda do centro dele) + SOCO; ou frente, solta, frente + SOCO (gasta 15) | → → + J |

**Combo da voadora:** pule, acerte a voadora (soco no ar) e, logo que cair, aperte SOCO 4 vezes:
soco → chute rodado → chute virado → **gancho**, que joga o inimigo para o alto.
Nessa sequência o Pedro dá um passo rápido para frente a cada golpe, para os golpes emendarem.
Os golpes e a ordem ficam em `NORMAL` e `CHAIN` no `player.gd`.

**Virar no meio do combo:** depois que o golpe acerta, segure para trás + SOCO para virar e socar o outro lado na hora.

**Agarrão:** ande contra o inimigo. Um RayCast2D nos pés encosta no corpo dele e agarra, desde que ele não esteja atacando.
Segurando: **SOCO** dá joelhadas (a 3ª derruba) e **PULO** arremessa para frente. Segure **para trás + PULO** para jogar para trás.
O inimigo arremessado derruba os colegas em que bater.

## Energia da magia

A barra azul embaixo da vida é a energia da magia. Cada magia gasta 35: com a barra cheia saem umas 3 seguidas, e depois é preciso esperar recarregar.

- **Recupera sozinha:** 5 por segundo.
- **Recupera batendo:** +4 a cada golpe que acerta.
- **Indicador:** a barra fica mais clara quando tem energia para uma magia.
- **Sem energia:** aparece "SEM ENERGIA", a barra pisca vermelha e sai um soco normal no lugar.
- **Onde mudar:** `CUSTO_MAGIA`, `ENERGIA_POR_SEG` e `ENERGIA_POR_ACERTO`, no `player.gd`.

## Itens, power-ups e figurantes

- **Comida:** pastel de nata (+20 de vida), bifana (+40) e frango (vida cheia).
- **Dinheiro:** moeda (+500) e notas (+2000).
- **Power-ups:**
  - **luva**: Força, dano em dobro por 12 s
  - **ténis**: Velocidade, 45% mais rápido por 12 s
  - **estrela**: Invencível por 8 s

  O ícone e os segundos aparecem embaixo da barra de vida.
- **Caixotes e contentores do lixo:** quebram com 2 pancadas e soltam itens. Os inimigos às vezes deixam cair alguma coisa.
- **Bêbadas:** atravessam a rua com uma garrafa e não entram na briga. Se um inimigo arremessado bater nelas, gritam "AI!", caem, levantam e voltam a beber.
- **Doidão de trotinete:** de vez em quando aparece um aviso "!" na beira da tela, e ele passa a toda velocidade na faixa em que você está. Se te pegar, você cai.
  Só cai com chute na cabeça (voadora, chute do combo, chute rodado ou virado) e dá +1500. Pular por cima também desvia. Ele atropela capangas e bêbadas pelo caminho. O código fica em `scooter.gd`.
- Tudo isso fica configurado em `ITEMS`, `DROPS` e `OBJETOS`, no `main.gd`.

## Fases

| Fase | O que tem |
|---|---|
| **Lisboa** | A rua com becos, prédios e casinhas. |
| **Porto** | A Ribeira, com casario colorido e roupa estendida nas janelas, a ponte D. Luís I e a Torre dos Clérigos e a Sé ao fundo. O cais é de granito. Com o celular em pé, o rio Douro aparece embaixo, com barcos rabelos navegando. **Começa a chover quando chega a 2ª onda.** |

- **Fim de fase:** ao terminar Lisboa, SOCO leva ao Porto.
- **Menu:** dá para escolher a fase (LISBOA / PORTO) embaixo dos lutadores. No teclado, a tecla de PULO troca a fase.
- **Dados de cada fase:** cenário, ondas, objetos e em que onda começa a chover ficam em `scripts/fases.gd`. O cenário do Porto é gerado pelo `gerar_porto.py`.

**Chuva** (`scripts/chuva.gd`, imagens do `gerar_chuva.py`):
- a tela e o céu escurecem;
- caem duas camadas de pingos na diagonal (a de perto mais rápida);
- aparecem respingos no chão e poças;
- de vez em quando vem um relâmpago.

## Câmera

O jogo se ajusta sozinho ao celular em pé ou deitado:

- **Deitado:** aparece mais prédio e fundo (`ALTURA_DEITADO` no `main.gd`).
- **Em pé:** a rua fica perto do meio da tela, com céu e prédios em cima e a rua continuando embaixo, onde ficam os controles (`LARGURA_EM_PE` e `CENTRO_EM_PE`). Os controles, o HUD e o menu crescem para continuar fáceis de tocar e de ler.

A câmera acompanha o jogador o tempo todo, suave e um pouco à frente de onde ele olha, inclusive durante as ondas. A arena de cada onda é um pouco mais larga que a tela. Quando ele vai para o fundo da rua, a câmera sobe um pouco. Os valores ficam em `ARENA_EXTRA`, `VOLTA_MAX` e `OLHAR_A_FRENTE`, no `main.gd`.

## Cenário com parallax

**Céu:** tem duas camadas de nuvens que andam sozinhas com o vento, a de perto mais rápida, e gaivotas que cruzam o céu de vez em quando em bandos de 1 a 3. Tudo é gerado pelo `gerar_ceu.py`.

O cenário tem 6 camadas, cada uma andando numa velocidade:

| Camada | Velocidade |
|---|---|
| Céu | 0,1 |
| Colina | 0,3 |
| Prédios longe | 0,5 |
| Prédios do meio | 0,75 |
| Fachada da rua e chão | 1 |

Com o celular em pé, aparece também um **primeiro plano** embaixo da rua, o lado de cá. Ele tem 4 camadas, e quanto mais perto da câmera, mais rápido anda:

| Camada | O que tem | Velocidade |
|---|---|---|
| 1 | Calçada, murinho com grade e roseiras | 1,1 |
| 2 | Fileira de casinhas com árvores | 1,2 |
| 3 | Pista de carro, com carrinhos passando | 1,3 |
| 4 | Casinhas maiores com árvores e jardins | 1,45 |

Tudo é gerado pelo `gerar_frente.py`. As posições e as velocidades ficam em `scripts/frente_dados.gd`.

Os becos com escadinhas e os prédios baixos da fachada deixam ver as camadas de trás. Tudo é gerado pelo `gerar_rua.py`, e as velocidades ficam em `_build_background()` no `main.gd`.

## Como a fase funciona

- 4 ondas de capangas (2, 3, 4 e 5). A câmera trava até a onda acabar e depois aparece "SIGA >>".
- A câmera nunca volta para trás, como nos clássicos.
- A profundidade do chão está em `walk_top(x)` e `walk_bottom(x)` no `main.gd`. Como são funções de x, dá para fazer o caminho subir na diagonal (estilo Golden Axe) em fases futuras.

## Personagens (fotos)

Pedro e Hundalto são montados a partir das fotos em `assets/fonte/<nome>/` pelo `montar_sprites_fotos.py`.
Para colocar mais um personagem:

1. Ponha as fotos em `assets/fonte/<nome>/`.
2. Adicione o personagem em `PERSONAGENS` no script, dizendo qual foto é parado, guarda, socos, salto, pulo e andar.
3. Adicione o nome em `PERSONAGENS` no `ctl.gd`.

O menu mostra todos sozinho.

## Trocar pelos seus sprites

Cada animação é uma tira PNG horizontal em `assets/sprites/` (ex.: `pedro_walk.png`).
Para usar os seus:

1. Monte cada animação como uma tira horizontal, com todos os quadros do mesmo tamanho.
2. Substitua o PNG mantendo o nome do arquivo.
3. Ajuste `frame_size`, `foot` (ponto dos pés dentro do quadro), `frames` e `fps` em `scripts/sprite_data.gd`.

As animações usadas são: idle, walk, atk1, atk2, atk3, jump, jumpkick, grab, knee, throw, special, cast, hurt, grabbed, fall, down e getup.

`gerar_sprites.py` e `gerar_rua.py` geram os sprites provisórios e o cenário.

## Pulinho para frente (esquiva)
- Teclado/direcional: frente, solta, frente e SEGURA → pulinho baixo e rápido para frente, passando pelos inimigos sem levar golpe.
- Toque: dois toquinhos do lado da frente do joystick, segurando o segundo.
- Frente-frente + SOCO continua sendo a pedra, também segurando a frente no 2º toque (até 2 s, mesmo depois do pulinho). Segurando sem SOCO por HOP_SEGURA (0,12 s) sai o pulinho.
- Ajustes no começo do `player.gd`: PULO_VZ (altura do pulo), HOP_VZ, HOP_VX, HOP_SEGURA.

## Fase bônus: trotinete (entre Lisboa e Porto)
- Cena própria: `scenes/bonus.tscn` + `scripts/bonus.gd`. Na lista de fases (`fases.gd`) ela é o bloco com `"cena"`.
- Vista diagonal: mundo em (u = avanço, v = faixa, z = altura); tela = FWD*u + LAT*v + (0,-z). A sombra fica no chão e o sprite sobe no pulo.
- Arte toda pré-renderizada por `gerar_bonus.py` (pasta `assets/bonus/`): blocos de rua (casario, calçada, trilho do elétrico, cais e Tejo), cone, barreira, carros, poça, rampa, moeda, faixa de chegada, trotinete (base + haste que estica até a mão do piloto). Ele também gera `scripts/bonus_dados.gd`.
- Comandos: esquerda/direita (ou cima/baixo) troca de faixa, PULO ou SOCO pula. Segurar PULO na pisada = quique bem alto (passa carro); acima de ALTURA_CARRO passa por cima do carro sem bater.
- Pular e cair em cima dos doidões = +500 e um quique alto (passa a barreira logo depois). A pisada dá um pulo extra no ar; apertar PULO na hora da pisada quica mais alto ainda. Bater em cone, barreira, carro ou doidão = cai (perde velocidade). Poça = escorrega. Rampa = pulo grande com arco de moedas.
- No fim: bônus de moedas, pisadas e poucas batidas; os pontos vão para a fase seguinte.
- A pista é sempre a mesma (semente fixa em `_gera_pista`); `FIM` controla o tamanho.

## Ilusão de giro (eixo Y)
- `shaders/giro.gdshader`: ao andar para o fundo da rua o personagem vira de costas (o lado da frente fica mais baixo e escuro); para a frente, vira para a câmera. Ao trocar de lado passa pelo "fino".
- Usado em todos os lutadores (`fighter.gd`, função `_giro`) e na trotinete e doidões do bônus (troca de faixa).
- A distorção é feita pixel a pixel no shader; nada é desenhado por quadro. Ajustes: `forca`, `meia` (meia largura do corpo), GIRO_VEL_REF e GIRO_RAPIDEZ no `fighter.gd`.

## Volume (sprite stacking do Jardim de Aventuras)
- Mesma técnica do `enemy_sprites.gd` dos insetos, no modo "de perfil": cópias mais escuras atrás (brilho 0,25 + 0,45 × (1 − j/camadas)), cada uma um pouco para trás e para cima (passo (−0,1; −0,22) × espessura/camadas). Girando, a lateral puxa para o lado.
- Personagens animados (lutadores, bêbadas, doidões, piloto do bônus): dentro do `shaders/giro.gdshader` (`camadas` = 10, `espessura` = 26 px), numa passada só.
- Imagens fixas (caixas, lixeiras, itens, carros e barcos da frente, trotinete solta, pedra, moedas e trotinete do bônus): `scripts/volume.gd` → `Volume.aplicar(sprite, espessura, camadas)`, que põe cópias da mesma imagem atrás (nada desenhado por quadro).
- Fora: fundos em camadas (já têm parallax), magias e faíscas (são luz), objetos do bônus já desenhados em 3D (cone, barreira, carro, rampa), interface.

## Otimizações (desempenho e tamanho)
- **Compressão das imagens (Basis Universal)**: cenários, blocos do bônus e tiras de quadros dos personagens/efeitos. Na placa de vídeo viram ETC2/ASTC (celular) ou S3TC (PC): ~4x menos memória (estimativa total 345 MB -> ~120 MB). Interface (botões, cartões, joystick, itens) continua sem compressão (nítida).
  - Imagens comprimidas precisam ter largura/altura múltiplas de 4: `ajustar_multiplo4.py` completa com transparente (os geradores já chamam). Sem isso a imagem some no navegador.
- **Céu**: 512x512 esticado 4x (era 2048x2048, 16x menos memória).
- **Parallax**: `repeat_times = 1` (uma cópia de cada lado já cobre a tela).
- **Pacote**: as fotos originais (`assets/fonte`) não vão mais no jogo.
- **Modo leve automático** (`ctl.gd`, como no Jardim): média > 30 ms por quadro liga (< 21 ms desliga); celular fraco (a página detecta placa de vídeo simples ou pouca memória) começa e fica leve. Leve = volume com 3 cópias (parâmetro global `volume_camadas`), uma camada de chuva e metade dos respingos. `#leve` no endereço força, `#forte` desliga.
- **Resolução da fase**: se continuar lento (> 38 ms por 2 s) desenha menos pixels e o navegador estica: 100% -> 75% -> 60% -> 50%. Menu volta a 100%.
- **Placa de vídeo reiniciou** ("WebGL lost"): a página recarrega sozinha.
- **Processador**: textos do HUD e parâmetros do shader só quando mudam; textos voando, respingos de chuva reaproveitados (sem criar e apagar no meio da luta); sem cópia de lista por quadro no bônus.
- **Motor só 2D**: `/home/claude/motor/compilar.sh` compila o modelo de exportação web sem 3D, XR e módulos que o jogo não usa.

## Combos de pisada
- **Bônus:** pisadas seguidas sem encostar no chão fazem combo (500 × combo). Combo x4 = +3000 e FORÇA no começo da fase seguinte; x6 = +5000 e INVENCÍVEL; acima de x4 cada pisada dá +1000. A pista tem filas de 4 a 6 doidões andando juntos, com o espaço calculado pela velocidade do trecho para o quique normal cair no próximo.
- **Fases de briga:** cair na cabeça do doidão de trotinete derruba ele e quica (`PISAO_QUIQUE`); segurando PULO quica mais alto (`PISAO_ALTO`). O quique sai sempre da altura da cabeça (`CABECA` no `scooter.gd`). O doidão alterna o jeito de chegar (da 2ª onda em diante, sem repetir o mesmo jeito especial seguido): **um** só; **fila** (2 ou 3 na mesma faixa); **lados** (um de cada lado da tela); **faixas** (2 ou 3 em faixas diferentes — no quique da pisada dá para mudar de faixa no ar). Quando vem mais de um, cada um chega 0,52 s depois do outro, para o quique cair no próximo. Pisadas seguidas no ar = combo, 1500 × combo.
