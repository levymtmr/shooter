# Neon Rift
Godot 4.5.1 Mobile, Android ARM64. Arraste à esquerda para andar e à direita para mirar e disparar. ALTA alterna a altura do tiro. EMP atordoa, NOVA causa dano próximo e REC recarrega. A pausa dá acesso a ECO e ATUALIZAR.

[Baixar APK ARM64](https://github.com/levymtmr/shooter/releases/latest/download/shooter.apk)

## Publicação
Nesta máquina o hook .githooks/pre-commit incrementa a versão em main, assina o APK localmente, testa e inclui shooter.apk no commit. Use git add, git commit e git push na main. Não edite pelo site nem ignore o hook. O GitHub Actions publica o APK, seu SHA-256 e update.json no Releases. No Android toque em ATUALIZAR e autorize a instalação quando solicitado.

Em outra máquina restaure o backup privado de .local/game.jks e .local/pass, configure os caminhos de Godot 4.5.1, JDK 17 e Android SDK 35 em env.sh e ANDROID_JAR e rode git config core.hooksPath .githooks. Nunca publique a chave ou a senha.

## Lojas e mochila
Cada abate rende 10 CR e cada missão concluída rende 100 CR. Perto de uma fachada, toque em LOJA e escolha a categoria. Toque na linha para comprar e equipar. As lojas compartilham o catálogo. MOCHILA permite alternar armas e armaduras adquiridas. As melhorias acumulam e ficam ativas. O saldo, os itens e a seleção ficam em user://equipamento.cfg no dispositivo. Os bônus de onda e missão duram até o fim da partida.

## Áudio
O botão abaixo do menu principal e da pausa alterna entre música com efeitos, só efeitos e silêncio. A seleção fica salva no dispositivo. A trilha instrumental e a ambiência de chuva e trânsito tocam em loop. Os efeitos de combate usam dez canais reutilizáveis.

## Dungeons
A cidade mantém missões, pedestres e lojas, sem ondas nem inimigos. A partir do centro, caminhe até o círculo âmbar à esquerda (Fundição) ou azul à direita (Núcleo) e toque em ENTRAR. Cada incursão começa na onda 1. Use ALTA para atingir guardas atrás das muretas. Os flanqueadores verdes convergem pelos lados, os atiradores roxos disparam de longe e os pesados usam tiros em leque.

A cada quinta onda, Titã e Espectro se alternam. Titã usa uma salva larga e Espectro antecipa o movimento do jogador. Ambos aceleram os ataques abaixo de metade da vida. Cada chefe rende 150 CR. Volte à cidade pela pausa ou entre ondas. Bônus de onda duram só na incursão. Créditos e equipamentos permanecem na mochila.
