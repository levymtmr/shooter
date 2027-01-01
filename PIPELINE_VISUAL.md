# Neon Rift · pipeline visual 1.0.34

A pasta `game/` do repositório corresponde a `res://` no editor. O APK inclui os cinco módulos de borda e 78 arquivos GLB de cenário, veículos e detalhes. Para experimentar um modelo novo, substitua só o encaixe desejado, importe no Godot e gere outro APK. O app não lê modelos da pasta Downloads do celular.

## Kit instalado

- [Distrito](game/art/district) reúne 41 GLBs. Inclui fachadas e interiores de três lojas, ruas, veículos terrestres e aéreos, passarelas, entradas subterrâneas, comportas e os dois biomas. Os arquivos com sufixo `_near` substituem os modelos distantes no raio de detalhe.
- [Dungeons](game/art/dungeon) reúne 37 GLBs. Inclui os cinco núcleos de sala, passarelas, placas, tampas, corredores, portas de cofre, recipientes, três famílias de máquinas e coberturas, sinalização e armadilhas. O kit de borda continua em [base](game/art/base).
- [Acabamentos](game/art/pbr) contém cinco conjuntos de albedo, normal e ORM. O piso de 1024² repete em 8 m. Chapas de serviço, grelhas da fábrica, painéis de laboratório e tampas de inspeção do esgoto compartilham conjuntos de 512² por zona. O canal A da cor de vértice dos modelos internos identifica emissão. A UV0 usa repetição e os shaders aplicam a cor da liga e da pintura. Os mapas usam mipmaps e compressão ASTC no Android.
- O manifesto `BUILT` de [asset_registry.gd](game/asset_registry.gd) seleciona malhas estáticas de uma superfície. Malhas ausentes recorrem à construção anterior. Os testes exigem que todos os recursos novos carreguem para publicar. O posicionamento, a colisão, a geração das alas e a animação de atores e efeitos continuam no código.

### Autoria e testes

Os modelos são originais, produzidos offline a partir dos perfis do jogo, com acabamentos adicionais em [tools/atlas.gd](tools/atlas.gd). A ferramenta reutiliza a geometria anterior como base e exporta malhas prontas. Os mapas PBR são produzidos por [tools/finishes.py](tools/finishes.py) com Python e Pillow. Os comandos abaixo sobrescrevem as peças do kit distribuído. Preserve cópias de personalizações antes de regenerar.

```bash
source env.sh
python3 tools/finishes.py
"$engine" --headless --path game -s ../tools/atlas.gd
"$engine" --headless --path game --editor --quit
"$engine" --headless --path game -s ../tests/play.gd
```

## Migração incremental e arquivos

1. **Layout** — [layout_builder.gd](game/layout_builder.gd) monta as cinco salas a partir dos dados de [levels.gd](game/levels.gd), registra colisões, coberturas, grade e pontos Marker3D. [wings.gd](game/wings.gd) recebe a mesma fórmula de semente. [dungeons.gd](game/dungeons.gd) e [industrial.gd](game/industrial.gd) deixam de fabricar o antigo conjunto de torres e cabos das bordas. A versão 1.0.34 usa malhas importadas na cidade e nas salas. As sementes continuam controlando a posição das alas.
2. **Modelos** — [asset_registry.gd](game/asset_registry.gd) resolve uma vez os recursos importados. A ordem é GLB personalizado, glTF personalizado, GLB de [art/base](game/art/base). Na ausência de todos, omite a camada visual daquele encaixe, preservando o layout. [tools/perimeter.gd](tools/perimeter.gd) é uma ferramenta offline para reconstruir os cinco originais, não é executada pelo jogo. Mantenha os arquivos .import versionados. Os marcadores alimentam um MultiMesh por tipo ao construir a arena.
3. **Materiais** — [material_library.gd](game/material_library.gd) mantém os materiais compartilhados de [kit.gd](game/kit.gd), piso e módulos. [floor_maps.gdshaderinc](game/floor_maps.gdshaderinc) é comum a [wet.gdshader](game/wet.gdshader) e [alloy.gdshader](game/alloy.gdshader). O material das passarelas recebe parâmetros na inicialização. As transições alteram o índice do setor sem recriar shaders.
4. **Ambiente** — [env_controller.gd](game/env_controller.gd) substitui lighting.gd. [sector.gd](game/sector.gd) seleciona District 07, Factory, Lab ou Sewer. [sky.gdshader](game/sky.gdshader), [holo.gdshader](game/holo.gdshader), [fabric.gdshader](game/fabric.gdshader) e [contact.gdshader](game/contact.gdshader) ajustam reflexos, hologramas, recorte de luz e contato. As curvas de cor são preparadas uma vez.
5. **Efeitos** — [vfx_pool.gd](game/vfx_pool.gd) substitui impacts.gd. [main.gd](game/main.gd) aciona os pools e conserva o ciclo de combate. [project.godot](game/project.godot) expõe os diretórios e o diagnóstico. [tests/play.gd](tests/play.gd) verifica carregamento, cache, troca de ambientes, limites, inventário e progressão das ondas. Para reverter uma personalização, retire apenas os arquivos opcionais daquele encaixe e reimporte. Não é necessário converter saves.

## Modelos opcionais

Use metros, eixo Y para cima e frente +Z no Godot. Pivô no centro da base, extensão principal em X. Aplique rotação e escala antes de exportar. Exporte uma única MeshInstance3D estática com transformações identidade e UV0, normais e tangentes. O carregador extrai a malha sem instanciar nós auxiliares, luzes ou colisões. Modelos com várias malhas ou transformações pendentes usam o próximo recurso disponível. Ative a geração de LOD no importador. Prefira uma superfície por modelo.

| Arquivo no repositório | Dimensões nominais X × Y × Z, em metros | Uso |
|---|---|---|
| `game/art/modules/wall.glb` | 4 × 1 × 0,68 | Parapeito com painel frontal |
| `game/art/modules/duct.glb` | 4 × 0,68 × 0,35 | Tubos com flanges alinhadas nas pontas |
| `game/art/modules/brace.glb` | 4 × 1 × 0,66 | Contenção, escalada em Y e Z pelo encaixe |
| `game/art/modules/cable.glb` | 4 × 1 × 0,16 | Cabos com flecha e fixação nas pontas |
| `game/art/modules/lamp.glb` | 1 × 0,44 × 0,24 | Luminária de sinalização |

A extensão `.gltf` também funciona com o mesmo nome e seus arquivos .bin e imagens relativos. Os nomes são sensíveis a maiúsculas. O tamanho e o pivô devem ser conferidos pelo artista. O carregador não redimensiona um substituto para corrigir erros de unidade.

## Texturas opcionais

Cada linha abaixo é uma pasta. Use os nomes literais dos arquivos da coluna direita.

| Pasta | Arquivos |
|---|---|
| `game/art/pbr/floor/` | `albedo.png`, `normal.png`, `orm.png`, `roughness.png` |
| `game/art/pbr/wall/` | `albedo.png`, `normal.png`, `orm.png`, `roughness.png`, `emission.png` |
| `game/art/pbr/duct/` | `albedo.png`, `normal.png`, `orm.png`, `roughness.png`, `emission.png` |
| `game/art/pbr/brace/` | `albedo.png`, `normal.png`, `orm.png`, `roughness.png`, `emission.png` |
| `game/art/pbr/cable/` | `albedo.png`, `normal.png`, `orm.png`, `roughness.png`, `emission.png` |
| `game/art/pbr/lamp/` | `albedo.png`, `normal.png`, `orm.png`, `roughness.png`, `emission.png` |

- Albedo e emissão em sRGB. Normal tangente OpenGL (+Y). ORM linear com R para oclusão ambiente, G para rugosidade e B para metalicidade. O canal vermelho de roughness.png substitui G quando ambos existem. Com ORM completo é possível omitir roughness.png.
- O piso repete a cada 8 m. Use texturas sem emendas. Mapas ausentes mantêm os padrões do piso. As faixas de serviço, juntas e umidade continuam no shader.
- Sem mapas externos, modelos personalizados usam os materiais importados. Ao incluir qualquer mapa externo, um material único passa a cobrir o módulo inteiro. Envie o conjunto coerente de mapas, incluindo albedo. Use máscara preta fora do núcleo emissivo. Para preservar vários materiais embutidos, deixe vazia a pasta PBR do módulo.
- Para o S22 Ultra, comece com 1024² no piso e 512² por módulo, mipmaps, compressão VRAM com ASTC no Android. Confira o custo no dispositivo antes de aumentar a resolução. Para outras pastas, altere `visual/modules` e `visual/textures` em project.godot usando caminhos res://.

## Verificação no aparelho

Com `visual/debug_metrics=true`, o jogo imprime a cada três segundos de partida a zona, FPS, chamadas de desenho, luz pontual, decalques, partículas de impacto ativas, capacidade de faíscas e sombras de drops. Desative o diagnóstico após o teste. Os limites são uma OmniLight temporária compartilhada, além do sol direcional, oito decalques (cinco impactos, duas manchas úmidas e contato do jogador), 64 faíscas GPU e 256 fragmentos instanciados. Inimigos usam sombras suaves em planos. Até 33 sombras de itens são agrupadas em um MultiMesh. O efeito mais antigo é reutilizado quando o pool de marcas enche.

Teste o mesmo save antes e depois, em modo normal e econômico. Confira a ida e volta à cidade, passagens laterais, portas secretas, boss da quinta onda, disparos contínuos e descarte de itens. Meça no S22 Ultra fora do carregador por pelo menos 15 minutos. A meta de 60 FPS equivale a 16,67 ms por quadro. O contador de draw calls sozinho não mede estabilidade térmica.

### Comparação renderizada

Com uma sessão gráfica Vulkan, execute `"$engine" --path game --resolution 1280x720 -s ../tests/visual.gd` após carregar `env.sh`. O teste usa um save temporário, grava as capturas em `.local/visual-*.png` e mede 120 quadros estáticos e 300 quadros com disparos, movimento e inimigos na onda 10. O log indica o percentil 95 do tempo de quadro em milissegundos e o pico de chamadas de desenho. Analise as amostras cronometradas separadamente dos instantes de gravação das imagens.

## Personagens e Colônia 09 • 1.0.37

O registro usa 37 arquivos em `game/art/actors/*.glb` no lugar dos antigos recursos de malha. Cada arquivo carrega uma superfície, 15 juntas e quatro pesos por vértice. A ordem das juntas segue `game/puppet.gd`. O jogo extrai o ArrayMesh da cena importada e vincula a pele ao esqueleto compartilhado do ator. A animação continua dirigida pelo jogo. Os pares `_near` preservam os índices de ossos. UV2 guarda a projeção da pose de repouso e identifica tecido. O shader combina o atlas PBR com `patina.png` (desgaste, camuflagem, quitina em RGB).

A entrada em (0, -27) leva à zona 2. Ela usa a planta 1 para as alas procedurais e a planta 4 para as ondas de chefe. As defesas adicionais são registradas antes da geração do grafo de navegação. Os oito módulos em `game/art/hive/` incluem três criaturas e cinco conjuntos de cenário. Os grupos em UV2.x animam os dois tripés e as mandíbulas no shader de vértices. Cada inimigo usa uma única malha de criatura e reaproveita o nó de combate. A Matriarca usa até três alvos de ácido.

Para reproduzir os modelos originais a partir da raiz com Godot 4.5.1, execute `python3 tools/patina.py`, importe o projeto, rode `godot --headless --path game -s ../tools/characters.gd` e `godot --headless --path game -s ../tools/brood.gd`, depois reimporte com `godot --headless --path game --editor --quit`. Mantenha a compressão de vértices e LOD automático desativados nos arquivos de importação do conjunto. O APK contém as cenas compiladas pelo importador do Godot.

## Elenco externo • 1.0.38

Os corpos de 1.0.37 e as criaturas de `tools/brood.gd` foram substituídos por 11 modelos prontos do [Mint](https://mint.gg/free-3d-models), publicados sob [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). Os acessórios de classe, armas e mecanismos de fase continuam independentes. O registro carrega os GLBs adaptados em `game/art/cast/` e mantém os materiais originais com os mapas PBR. As cenas compiladas e as texturas ASTC são incluídas no APK.

- [sci-fi-soldier-character](https://mint.gg/free-3d-models/sci-fi-soldier-character) — jogador
- [special-forces-soldier](https://mint.gg/free-3d-models/special-forces-soldier) — soldados
- [robot-soldier](https://mint.gg/free-3d-models/robot-soldier) — base dos chefes humanoides
- [military-paratrooper](https://mint.gg/free-3d-models/military-paratrooper) — tropa pesada
- [soldier-in-snow-camouflage](https://mint.gg/free-3d-models/soldier-in-snow-camouflage) — atirador
- [man-in-trench-coat](https://mint.gg/free-3d-models/man-in-trench-coat) — civil de sobretudo
- [man-in-denim-jacket](https://mint.gg/free-3d-models/man-in-denim-jacket) — civil de jaqueta
- [realistic-female-character](https://mint.gg/free-3d-models/realistic-female-character) — civil de blazer
- [wolf-spider](https://mint.gg/free-3d-models/wolf-spider) — ataque corpo a corpo
- [desert-scorpion](https://mint.gg/free-3d-models/desert-scorpion) — cuspidor
- [stag-beetle](https://mint.gg/free-3d-models/stag-beetle) — Matriarca

Para repetir a adaptação, baixe os GLBs originais com os nomes das páginas acima em uma pasta separada. A partir da raiz, execute `python3 tools/retarget.py PASTA` com Pillow e `python3 tools/arthropods.py PASTA`. Importe no Godot mantendo os arquivos de configuração de importação versionados. O primeiro script alinha mãos e ombros, distribui pesos, cria as 15 juntas e ajusta as texturas. O segundo alinha os eixos e o nível dos pés para a animação por shader. Os geradores antigos agora tratam apenas dos acessórios e do cenário.

A malha inteira usa o espaço do tronco. Os dois suportes dos pés ficam livres para equipamentos. A pose das pernas recebe a transformação relativa dos suportes, inclusive em escadas. O importador gera níveis de detalhe na própria malha. O jogo reduz o viés de LOD à distância e no modo econômico.

## Distrito e instalações • 1.0.39

Fontes Mint, CC0. Baixe cada original como `<slug>.glb` em uma pasta externa e rode `python3 tools/district_pack.py PASTA` com Pillow. Importe no editor e mantenha os JPG extraídos em VRAM Compressed, High Quality com mipmaps. Os arquivos .import acompanham o kit.

- [cyberpunk-city-building](https://mint.gg/free-3d-models/cyberpunk-city-building)
- [futuristic-skyscraper](https://mint.gg/free-3d-models/futuristic-skyscraper)
- [industrial-factory-building](https://mint.gg/free-3d-models/industrial-factory-building)
- [cyberpunk-sports-car](https://mint.gg/free-3d-models/cyberpunk-sports-car)
- [futuristic-concept-car](https://mint.gg/free-3d-models/futuristic-concept-car)
- [futuristic-police-car](https://mint.gg/free-3d-models/futuristic-police-car)
- [futuristic-flying-car](https://mint.gg/free-3d-models/futuristic-flying-car)
- [outdoor-vending-machine](https://mint.gg/free-3d-models/outdoor-vending-machine)
- [sci-fi-computer-terminal](https://mint.gg/free-3d-models/sci-fi-computer-terminal)
- [sci-fi-server-rack](https://mint.gg/free-3d-models/sci-fi-server-rack)
- [sci-fi-power-generator](https://mint.gg/free-3d-models/sci-fi-power-generator)
- [sci-fi-control-panel](https://mint.gg/free-3d-models/sci-fi-control-panel)
- [electrical-transformer-model](https://mint.gg/free-3d-models/electrical-transformer-model)
- [laboratory-incubator](https://mint.gg/free-3d-models/laboratory-incubator)
- [modern-led-street-light](https://mint.gg/free-3d-models/modern-led-street-light)
- [three-lamp-traffic-light](https://mint.gg/free-3d-models/three-lamp-traffic-light)
- [japanese-ramen-shop](https://mint.gg/free-3d-models/japanese-ramen-shop)
- [asphalt-road-segment](https://mint.gg/free-3d-models/asphalt-road-segment)
- [cast-iron-manhole-cover](https://mint.gg/free-3d-models/cast-iron-manhole-cover)

O kit em `game/art/metropolis` usa uma superfície por modelo. `metropolis.gd` compartilha malhas e materiais entre instâncias. O shader lê cor, normal e metal/roughness. As torres retraem com o prédio e a avenida reta mantém as bifurcações originais. As máquinas ocupam pontos das salas industriais e alas. A colmeia conserva o conjunto orgânico.

## Interiores do 412 e da Vektor

Modelos realistas do Mint, CC0. Salve os originais como `<nome>.glb` em uma pasta externa e execute `python3 tools/room_pack.py pasta` na raiz. O preparo ajusta dimensões em metros, combina as três peças da luminária e reduz os mapas PBR. Preserve os arquivos de importação do Godot para os LODs e a compressão mobile.

- [desktop-computer-monitor](https://mint.gg/free-3d-models/desktop-computer-monitor)
- [executive-leather-office-chair](https://mint.gg/free-3d-models/executive-leather-office-chair)
- [fabric-recliner-chair](https://mint.gg/free-3d-models/fabric-recliner-chair)
- [gaming-chair](https://mint.gg/free-3d-models/gaming-chair)
- [industrial-pipe-lamp](https://mint.gg/free-3d-models/industrial-pipe-lamp)
- [mechanical-keyboard](https://mint.gg/free-3d-models/mechanical-keyboard)
- [mini-fridge](https://mint.gg/free-3d-models/mini-fridge)
- [oak-dining-table](https://mint.gg/free-3d-models/oak-dining-table)
- [open-laptop-computer](https://mint.gg/free-3d-models/open-laptop-computer)
- [sliding-door-wardrobe](https://mint.gg/free-3d-models/sliding-door-wardrobe)
- [standing-desk](https://mint.gg/free-3d-models/standing-desk)
- [wooden-platform-bed](https://mint.gg/free-3d-models/wooden-platform-bed)
