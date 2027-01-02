# Neon Rift
Godot 4.5.1 Mobile, Android ARM64. Arraste à esquerda para andar e à direita para mirar e disparar. ALTA alterna a altura do tiro. EMP atordoa, NOVA causa dano próximo e REC recarrega. A pausa dá acesso a ECO e ATUALIZAR.

[Baixar APK ARM64](https://github.com/levymtmr/shooter/releases/latest/download/shooter.apk)

## Cenas no Godot

Abra `game/project.godot`. A cena principal [main.tscn](game/main.tscn) contém o Distrito 07. Para editar os prédios, dê dois cliques em [Distrito07.tscn](game/scenes/cidade/Distrito07.tscn) no painel de arquivos. Selecione um objeto na árvore e pressione **F** com o mouse sobre o painel 3D para enquadrá-lo. Use **F6** em uma das cenas abaixo para visualizar o ambiente isolado e **F5** para jogar.

| Pasta do projeto | Cenas |
| --- | --- |
| [cidade](game/scenes/cidade) | Distrito07, com Avenida, Quadras e RuaNorte |
| [interiores](game/scenes/interiores) | Apartamento412, Vektor, KaiRamen, RiftMed e IonTech |
| [tuneis](game/scenes/tuneis) | DepositoOeste, ClinicaLeste e ReleNorte |
| [dungeons](game/scenes/dungeons) | Fundicao, Nucleo, ForjaDoTita, CamaraEspectral, Cisterna e Colonia09 |

### Mover edifícios no Distrito 07

1. Abra `res://scenes/cidade/Distrito07.tscn` diretamente. Selecione o nó inteiro na árvore e use **F** no painel 3D para enquadrar.
2. Use **W** e arraste no plano XZ ou edite **Transform > Position** pelo Inspetor. Mantenha Y em zero, escala unitária e rotação original nos lotes jogáveis. Preserve nomes, metadados e filhos.
3. Confira os avisos no nó Distrito07 para sobreposições entre lotes e limites. Deixe livre a frente das portas (+Z), as rotas de trânsito, escadas e acessos a túneis. Esses trajetos não se deslocam com as lojas.
4. Salve com **Ctrl+S** e inicie uma nova execução com **F5**. Para atualizar o celular, é preciso publicar outro APK.

| Nó | Efeito no jogo |
|---|---|
| `Quadras/IonTech…`, `RiftMed…`, `KaiRamen…` | Move loja, base, interior, atendimento, marcadores e colisões |
| `Quadras/Praca…` | Move abrigo e máquina |
| `RuaNorte/HAB412`, `RuaNorte/Vektor` | Move prédio, portas, chegada e objetivos da campanha |
| `Horizonte/Torre01…28` | Move o cenário distante, sem colisão. Preserve a altura desejada |

Os prédios do horizonte são decorativos. As ruas e faixas continuam em uma malha compartilhada. O teste `godot --path game -s ../tests/city_edit.gd` move lotes em memória, sem salvar a cena.

### Outros ambientes

- **Interiores**. A posição da mesa, da cama e do armário define as áreas de uso e colisão. O notebook e a luminária acompanham a mesa. Em Vektor, os nós LinkSeat e LinkSeat2 posicionam a conexão. Nos túneis, Entrada e Terminal indicam o início e a pista. Preserve os nomes dos nós usados pelos scripts.
- **Prévia**. Os nós dentro de `Referencia` oferecem câmera, iluminação e elementos de contexto para edição. Em jogo, os sistemas de iluminação, animação, trânsito e geração procedural assumem essas funções. Os corredores aleatórios, os inimigos, as variantes de máquinas por bioma e os móveis comprados aparecem durante a partida. A geometria fixa das paredes e coberturas é agrupada em malhas. Alterar essa geometria exige revisar as colisões em código.

Execute `godot --headless --path game -s ../tests/scenes.gd` na raiz do repositório para verificar a abertura das 15 cenas.

## Publicação
Nesta máquina o hook .githooks/pre-commit incrementa a versão em main, assina o APK localmente, testa e grava o pacote em partes de até 40 MiB em .release. Use git add, git commit e git push na main. Não edite pelo site nem ignore o hook. O GitHub Actions reúne as partes, verifica o SHA-256 e publica o APK, seu SHA-256 e update.json no Releases. No Android toque em ATUALIZAR e autorize a instalação quando solicitado.

Em outra máquina restaure o backup privado de .local/game.jks e .local/pass, configure os caminhos de Godot 4.5.1, JDK 17 e Android SDK 35 em env.sh e ANDROID_JAR e rode git config core.hooksPath .githooks. Nunca publique a chave ou a senha.

## Lojas e mochila
Cada abate rende 10 CR e cada missão concluída rende 100 CR. Perto de uma fachada, toque em LOJA e escolha a categoria. Toque na linha para comprar e equipar. As lojas compartilham o catálogo. MOCHILA permite alternar armas e armaduras adquiridas. As melhorias acumulam e ficam ativas. O saldo, os itens e a seleção ficam em user://equipamento.cfg no dispositivo. Os bônus de onda e missão duram até o fim da partida.

## Áudio
O botão abaixo do menu principal e da pausa alterna entre música com efeitos, só efeitos e silêncio. A seleção fica salva no dispositivo. A trilha instrumental e a ambiência de chuva e trânsito tocam em loop. Os efeitos de combate usam dez canais reutilizáveis.

## Dungeons
Na Rua Norte do Distrito 07, o HAB 412 fica a oeste e a VEKTOR a leste. Siga a faixa amarela entre as duas fachadas e caminhe em direção à porta da VEKTOR. Caminhe até a estação 01 ou 02 e use MISSÕES. Escolha um contrato para iniciar a conexão ali mesmo. Depois de desconectar, volte até a porta EXIT para sair à rua. As descidas físicas levam a arquivos de Lyra. As missões de limpeza, quarentena e caça à Matriarca pagam 120, 280 e 750 CR ao concluir as ondas 1, 2 e 5 dos respectivos destinos. Use RECEBER ao concluir e escolha voltar à cidade ou prosseguir nas ondas. A desistência mantém o contrato disponível para outra tentativa.

A cada quinta onda, Titã e Espectro se alternam. Titã usa uma salva larga e Espectro antecipa o movimento do jogador. Ambos aceleram os ataques abaixo de metade da vida. Cada chefe rende 150 CR. Volte à cidade pela pausa ou entre ondas. Bônus de onda duram só na incursão. Créditos e equipamentos permanecem na mochila.

## Comércio do Distrito 07
As cores no mapa indicam a especialidade de cada loja. O Kai Ramen (ciano) vende refeições, a Rift Med (rosa) recupera energia e a Ion Tech (âmbar) negocia armas, armaduras e melhorias. As refeições e os tratamentos têm efeito imediato. A loja não cobra quando o atributo já está cheio.

## Saque e venda
Há um baú por onda. Depois de três abates, aproxime-se dele para abrir. Inimigos comuns têm 4% de chance de deixar equipamento comum e elites têm 18% de chance de deixar equipamento raro. Cada grupo pode soltar uma peça por onda. O tipo de equipamento depende da função do inimigo. Baús e chefes têm recompensas separadas desse limite. Aproxime-se das peças no chão antes de avançar. O Titã concede o Martelo ou a Égide. O Espectro concede o Eco ou o Véu. As peças lendárias são exclusivas desses chefes.

Na mochila, escolha Armas ou Armaduras. Use Próxima para ver o saque comum, raro e épico na página 2 e os lendários na página 3. Toque no item para equipá-lo. Na Ion Tech, toque em Vender e depois em Confirmar. O jogo protege a última cópia equipada, as peças iniciais e as melhorias permanentes.

## Controle físico
Use um controle reconhecido pelo Android e pelo Godot. Os comandos seguem o padrão Xbox.

- Analógico esquerdo move. O direito mira e dispara além da zona morta.
- A interage, B esquiva, X recarrega, Y alterna a mira alta. LB ativa EMP e RB ativa NOVA.
- Direcional para cima ou View abre a mochila. Start pausa. Na pausa ou entre ondas, X volta à cidade.
- Nos menus use o direcional e A. Y alterna o áudio. Na mochila e na loja, LB/RB mudam a categoria, esquerda/direita mudam a página, cima/baixo escolhem o item, A equipa ou compra, X vende com confirmação e B fecha.

## Granada
Use GRAN na tela ou ↓ no direcional do controle. A granada segue a mira atual ou a direção do personagem, quica e detona após cerca de um segundo. O dano cai com a distância até 5 metros e obstáculos altos protegem os inimigos. A recarga é de 4 segundos. NOVA (RB) continua sendo uma explosão imediata ao redor do jogador. EMP (LB) mantém o pulso elétrico.

## Arsenal e câmera
Nas lojas, abra Armas e avance para as páginas 2 e 3. A Brasa dispara sete fragmentos a curta distância. A Turbina perde precisão se você mantiver o gatilho pressionado. A Prisma atravessa alvos alinhados até encontrar cobertura e amplia o campo de visão ao mirar. O Vulcão lança foguetes com dano radial. Tanques vermelhos nas dungeons explodem quando destruídos.

A câmera usa perspectiva com 30° de campo de visão vertical e rotação de 45°. Os analógicos e o toque acompanham a orientação da tela. O minimapa mantém o norte fixo. O modo ECO reduz partículas e desativa vapor, tráfego aéreo, brilho, sombras dinâmicas e luzes locais.

## Campanha • Primeiro turno
NOVO JOGO inicia a vida solo no apartamento 412. Na Vektor, selecione a ordem 8841 em qualquer uma das duas estações. MODO LIVRE abre a cidade. O equipamento de combate é usado na NEXUS. No Distrito 07, procure a fachada HAB 412 para acessar o apartamento. Caminhe de frente para as portas do 412 e da Vektor. Os painéis abrem e fecham automaticamente. No interior, caminhe até a mesa para gerenciar a casa, até a cama para descansar ou até a porta para sair.

Escolha um dos três espaços e use CARREGAR ou, na pausa, SALVAR. O primeiro espaço lê o save legado. No controle, LB alterna o espaço e A confirma a opção. Substituir uma partida já salva pede confirmação.

Para testar o percurso, execute `godot --headless --path game -s ../tests/shift.gd` e confira SHIFT OK. O teste simula a eliminação dos inimigos para validar a sequência e o retorno ao diálogo após carregar.

## Capítulo 2 • Sem registro
Após recuperar a gravação, volte ao apartamento e escolha na mesa qual pista investigar. O jogo salva a linha de investigação escolhida. Partidas antigas no diálogo final voltam à seleção de pistas.

A fala sintética de Lyra foi preparada offline com eSpeak NG via `python3 tools/cache_voice.py`. Os dois WAV já estão incluídos.

## Economia e moradia
O relógio avança uma hora a cada dois minutos de exploração ou combate. Contratos consomem de duas a cinco horas. Não há cobrança por tempo offline. Aluguel (350 CR), energia (60 CR) e rede (85 CR) têm vencimentos semanais. Cada pagamento cobre uma semana. Atrasar o aluguel bloqueia novas compras de móveis. Energia ou rede vencidas suspendem a conexão doméstica. Os terminais públicos continuam funcionando.

O apartamento oferece refeições por 20 CR (12 com geladeira) e descanso de oito horas. Fome ou energia zerada reduzem a velocidade. Em Comprar e mover, escolha uma das oito posições, gire e confirme. Só a primeira instalação de cada peça é cobrada. Monte o terminal com monitor, servidor e interface neural para selecionar a missão e acessar a NEXUS em casa. Ao sair do apartamento, use PAUSA → SALVAR para registrar as mudanças.

As descidas oeste, leste e norte têm arquivos sobre Lyra. Aproxime-se de cada arquivo, leia o registro e retorne à escada. Reveja os registros em 412 → Lyra / Evidências.
