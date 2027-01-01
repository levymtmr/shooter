# Neon Rift
Godot 4.5.1 Mobile, Android ARM64. Arraste à esquerda para andar e à direita para mirar e disparar. ALTA alterna a altura do tiro. EMP atordoa, NOVA causa dano próximo e REC recarrega. A pausa dá acesso a ECO e ATUALIZAR.

[Baixar APK ARM64](https://github.com/levymtmr/shooter/releases/latest/download/shooter.apk)

## Publicação
Nesta máquina o hook .githooks/pre-commit incrementa a versão em main, assina o APK localmente, testa e grava o pacote em partes de até 40 MiB em .release. Use git add, git commit e git push na main. Não edite pelo site nem ignore o hook. O GitHub Actions reúne as partes, verifica o SHA-256 e publica o APK, seu SHA-256 e update.json no Releases. No Android toque em ATUALIZAR e autorize a instalação quando solicitado.

Em outra máquina restaure o backup privado de .local/game.jks e .local/pass, configure os caminhos de Godot 4.5.1, JDK 17 e Android SDK 35 em env.sh e ANDROID_JAR e rode git config core.hooksPath .githooks. Nunca publique a chave ou a senha.

## Lojas e mochila
Cada abate rende 10 CR e cada missão concluída rende 100 CR. Perto de uma fachada, toque em LOJA e escolha a categoria. Toque na linha para comprar e equipar. As lojas compartilham o catálogo. MOCHILA permite alternar armas e armaduras adquiridas. As melhorias acumulam e ficam ativas. O saldo, os itens e a seleção ficam em user://equipamento.cfg no dispositivo. Os bônus de onda e missão duram até o fim da partida.

## Áudio
O botão abaixo do menu principal e da pausa alterna entre música com efeitos, só efeitos e silêncio. A seleção fica salva no dispositivo. A trilha instrumental e a ambiência de chuva e trânsito tocam em loop. Os efeitos de combate usam dez canais reutilizáveis.

## Dungeons
A cidade mantém missões, pedestres e lojas, sem ondas nem inimigos. A partir do centro, caminhe até o círculo âmbar à esquerda (Fundição) ou azul à direita (Núcleo) e toque em ENTRAR. Cada incursão começa na onda 1. Use ALTA para atingir guardas atrás das muretas. Os flanqueadores verdes convergem pelos lados, os atiradores roxos disparam de longe e os pesados usam tiros em leque.

A cada quinta onda, Titã e Espectro se alternam. Titã usa uma salva larga e Espectro antecipa o movimento do jogador. Ambos aceleram os ataques abaixo de metade da vida. Cada chefe rende 150 CR. Volte à cidade pela pausa ou entre ondas. Bônus de onda duram só na incursão. Créditos e equipamentos permanecem na mochila.

## Saque e venda
Há um baú por onda. Depois de três abates, aproxime-se dele para abrir. Inimigos comuns têm 24% de chance de deixar um item no chão. Ao vencer a onda, você recebe automaticamente o conteúdo do baú e os itens que sobraram. O Titã concede o Martelo ou a Égide. O Espectro concede o Eco ou o Véu. As peças lendárias são exclusivas desses chefes.

Na mochila, escolha Armas ou Armaduras. Use Próxima para ver o saque comum, raro e épico na página 2 e os lendários na página 3. Toque no item para equipá-lo. Nas lojas, toque em Vender e depois em Confirmar. O jogo protege a última cópia equipada, as peças iniciais e as melhorias permanentes.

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
Confirme NOVO JOGO para acordar no apartamento com Maya. A opção JOGAR mantém o acesso ao modo livre. Use o direcional esquerdo e INTERAGIR ou A. Na conversa com Lyra, use o toque ou esquerda/direita e A. PAUSA → SALVAR registra também a etapa e a resposta escolhida. Um novo salvamento manual substitui o anterior.

Para testar o percurso, execute `godot --headless --path game -s ../tests/shift.gd` e confira SHIFT OK. O teste simula a eliminação dos inimigos para validar a sequência e o retorno ao diálogo após carregar.

## Capítulo 2 • Sem registro
CARREGAR retoma uma partida salva após o turno da versão 1.0.40. Se o personagem estava numa dungeon, volte à cidade para iniciar a investigação. Consulte o terminal da Vektor e siga os marcadores. A gravação tem legendas e repetição em PT-BR e inglês. O modo silencioso mantém as legendas. A escolha do jantar determina a confiança, a tensão e a disposição de Maya para ajudar. Consulte PAUSA e use SALVAR para guardar os resultados.

A fala sintética de Lyra foi preparada offline com eSpeak NG via `python3 tools/cache_voice.py`. Os dois WAV já estão incluídos.
