extends RefCounted
var english=false
var cache={}
var pattern=RegEx.new()
# Longest phrases win, including compound item names. Keep numeric values intact.
const EN={
 "NINHO DA MATRIARCA":"MATRIARCH NEST","MATRIARCA":"MATRIARCH","COLÔNIA 09":"COLONY 09",
 "CISTERNA DA HIDRA":"HYDRA CISTERN","HIDRA":"HYDRA","BOMBARDEIO":"BARRAGE","CORTE LASER":"LASER CUT","MARÉ ÁCIDA":"ACID TIDE","FASE":"PHASE",
 "Punhos da Forja":"Forge Fists","Olho Espectral":"Spectral Eye","Passos da Hidra":"Hydra Treads",
 "FÁBRICA":"FACTORY","LAB. ABANDONADO":"ABANDONED LAB","ESGOTOS":"SEWERS",
 "ÁREA SECRETA":"SECRET AREA",
 "LARGAR":"DROP","Largue no solo durante a partida":"Drop on ground during play",
 "Largar? Some ao trocar de área ou onda":"Drop? Lost on area or wave change",
 "Sem espaço no chão":"No room on ground","Afaste-se e volte para recolher":"Walk away and return to collect",
 "VER ATUAL":"CURRENT","comparar":"compare",
 "NA MOCHILA":"IN BAG","Saldo após compra":"After purchase","EXCLUSIVO":"EXCLUSIVE","comprar":"buy",
 "Sem alteração":"No change","na reserva do save anterior • libere espaço":"from previous save • free up space",
 "GIRAR":"ROTATE","PRÉVIA":"PREVIEW","PROVAR":"TRY ON","REVERTER":"REVERT","EQUIPAMENTO BASE":"BASE GEAR","Só itens guardados e negociáveis":"Only stored, tradable items",
 "escolher":"choose","confirmar":"confirm","áudio":"audio","voltar à cidade":"return to city","idioma":"language",
 "PAUSA":"PAUSE","SINAL PERDIDO":"SIGNAL LOST","CONTINUAR":"RESUME","JOGAR":"PLAY","ATUALIZAR":"UPDATE","NOVO JOGO":"NEW GAME","CARREGAR":"LOAD","SALVAR":"SAVE","PERSONAGEM":"CHARACTER","VIDA INIMIGA":"ENEMY HP","DANO":"DAMAGE","MÚSICA + EFEITOS":"MUSIC + SFX","SÓ EFEITOS":"SFX ONLY","SEM SOM":"MUTE","VOLTAR À CIDADE":"RETURN TO CITY","RECORDE":"BEST","ABATES":"KILLS","Use o mapa para encontrar as descidas.":"Find dungeon entrances on the map.","A confirmar    Y áudio    X voltar à cidade":"A select    Y audio    X return to city","Confirme para zerar mochila e nível. Save mantido.":"Confirm level and bag reset. Save kept.","DISTRITO":"DISTRICT","NORTE":"NORTH","Você":"You","branco":"white","Toque ou B para fechar":"Tap or press B to close","ESCOLHA UM MOD":"CHOOSE A MOD","ONDA":"WAVE","SAQUE":"LOOT","CAR":"MAG","ALTA":"HIGH","REC":"RLD","GRAN":"FRAG","VELOCIDADE":"SPEED","REPARO TOTAL":"FULL REPAIR","NV":"LV",
 "Erro ao salvar a partida":"Could not save game","Partida salva":"Game saved","Distrito":"District","Nenhuma partida salva":"No saved game","Save incompatível":"Incompatible save",
 "COMUM":"COMMON","RARO":"RARE","ÉPICO":"EPIC","LENDÁRIO":"LEGENDARY","Ferro":"Iron","Trama urbana":"Street weave","Arco azul":"Blue arc","Escamas":"Scales","Íris":"Iris","Carapaça":"Carapace","Martelo do Titã":"Titan Hammer","Égide do Titã":"Titan Aegis","Eco do Espectro":"Specter Echo","Véu do Espectro":"Specter Veil","Mochila cheia • organize ou desmonte":"Bag full • sort or salvage","Toque novamente para deixar o saque":"Tap again to leave loot","AVANÇAR":"ADVANCE","DEIXAR SAQUE":"LEAVE LOOT","BAÚ":"CHEST","COLETAR":"PICK UP",
 "Retire o pacote":"Pick up the package","Entregue a carga":"Deliver the cargo","Colete o soro":"Get the serum","Socorra o ferido":"Help the wounded","Pegue a chave":"Get the key","Hackeie a antena":"Hack the antenna","Carga entregue":"Cargo delivered","Resgate concluído":"Rescue complete","vida restaurada":"health restored","Rede invadida":"Network hacked","velocidade":"speed","Distrito concluído":"District complete","MISSÕES":"MISSIONS","Invadindo":"Hacking","FUNDIÇÃO":"FOUNDRY","NÚCLEO":"CORE","FORJA DO TITÃ":"TITAN FORGE","CÂMARA ESPECTRAL":"SPECTRAL CHAMBER","TITÃ":"TITAN","ESPECTRO":"SPECTER","ENTRAR":"ENTER","CINTURÃO DE CINZAS":"ASH BELT","JARDINS IÔNICOS":"ION GARDENS","Reserva encontrada":"Cache found",
 "Sem espaço para organizar":"No room to sort","Mochila organizada":"Bag sorted","Equipamento básico":"Basic gear","Espaço ocupado ou fora da grade":"Occupied or outside grid","Item movido":"Item moved","Escolha uma peça na mochila":"Select gear in your bag","Confirme a venda por":"Confirm sale for","Confirme para desmontar por":"Confirm salvage for","Peça vendida":"Item sold","Peça desmontada":"Item salvaged","MOCHILA":"BAG","VOLTAR":"BACK","LIVRES":"FREE","Arraste para mover ou equipar":"Drag to move or equip","Dano":"Damage","Vida":"Health","Crítico":"Crit","DESEQUIPAR":"UNEQUIP","EQUIPAR":"EQUIP","INSTALADO":"INSTALLED","ORGANIZAR":"SORT","TOQUE NO DESTINO":"TAP DESTINATION","MOVER":"MOVE","VENDER":"SELL","DESMONTAR":"SALVAGE",
 "abas":"tabs","equipar":"equip","mover":"move","desmontar":"salvage","organizar":"sort","sair":"exit","interagir":"interact","recarga":"reload","alta":"high aim","poderes":"skills","granada":"grenade","mochila":"bag","mapa":"map","páginas":"pages","selecionar":"select","vender":"sell","voltar":"back",
 "VIGOR":"VITALITY","REFLEXOS":"REFLEXES","TÉCNICA":"TECH","BALÍSTICA":"BALLISTICS","SOBRECARGA":"OVERLOAD","RECUPERAÇÃO":"RECOVERY","GATILHO":"TRIGGER","PULSO":"PULSE","EMP dura":"EMP lasts","PROPULSÃO":"THRUST","PERFURAÇÃO":"PIERCING","FORTALEZA":"FORTRESS","Sem pontos de atributo":"No attribute points","Atributo no limite":"Attribute capped","Requer":"Requires","Ganhe um nível para desbloquear outra habilidade":"Level up to unlock another skill","Melhoria aplicada":"Upgrade applied","ATRIBUTOS":"ATTRIBUTES","HABILIDADES":"SKILLS","Siga cada coluna":"Follow each column","Cada nível concede 3 pontos de atributo e 1 de habilidade":"Each level grants 3 attribute points and 1 skill point","vida máxima":"max health","vida por abate":"HP per kill","dano da nova":"nova damage","dano da granada":"grenade damage","dano por tiro":"damage per shot","menos intervalo":"less firing delay","tempo do dash":"dash cooldown","espera do dash":"dash cooldown","vida":"HP","crítico":"crit","movimento":"movement","cadência":"fire rate",
 "Capacete":"Helmet","Luvas":"Gloves","Botas":"Boots","Calças":"Pants","Anel":"Ring","Amuleto":"Amulet","Carbono":"Carbon","Vórtice":"Vortex","ARMA":"WEAPON","COLETE":"VEST","CABEÇA":"HEAD","MÃOS":"HANDS","PÉS":"FEET","PERNAS":"LEGS","ANEL":"RING","PESCOÇO":"NECK",
 "Sem espaço na mochila":"Bag full","Sem espaço para a troca":"No room to swap","Guardado":"Stored","Equipado":"Equipped","Escopeta • Brasa":"Shotgun • Ember","Metralhadora • Turbina":"Machine Gun • Turbine","Precisão • Prisma":"Sniper • Prism","Lança-foguetes • Vulcão":"Launcher • Volcano","ARMAS":"WEAPONS","ARMADURAS":"ARMOR","MELHORIAS":"UPGRADES","Vetor":"Vector","Pulso":"Pulse","Órbita":"Orbit","Macacão":"Jumpsuit","Malha de carbono":"Carbon mesh","Titânio":"Titanium","Pente estendido":"Extended magazine","Servo de recarga":"Reload servo","Recarga em 0,75 s":"Reload in 0.75 s","Propulsor":"Thruster","Esquiva a cada 1,4 s":"Dash every 1.4 s","ESPECIAL":"SPECIAL","URBANO":"URBAN","EQUIPADO":"EQUIPPED","Melhoria permanente":"Permanent upgrade","Equipe outra peça antes de vender.":"Equip another item before selling.","Confirme a venda de":"Confirm sale of","por":"for","Venda concluída":"Sale complete","Falha ao salvar. Tentando novamente.":"Save failed. Retrying.","Item encontrado apenas nas dungeons.":"Dungeon drop only.","Visite uma loja para comprar este item.":"Visit a store to buy this item.","Faltam":"Need","para esta compra":"more to buy","Comprado":"Purchased","NÍVEL":"LEVEL","Pontos disponíveis":"Points available","LOJA":"SHOP","INVENTÁRIO":"INVENTORY","COMPRAR":"BUY","NA LOJA":"AT SHOP","ATIVO":"ACTIVE","CONFIRMAR":"CONFIRM","ANTERIOR":"PREVIOUS","PRÓXIMA":"NEXT","CATÁLOGO":"CATALOG","CHEFES":"BOSSES","Melhorias permanentes":"Permanent upgrades","fragmentos":"pellets","cartuchos":"shells","tiros/s":"shots/s","balas por pente":"rounds per magazine","balas":"rounds","perfura":"piercing","dano radial":"splash damage","foguetes":"rockets","de dano recebido por tiro":"damage taken per shot","dano recebido":"damage taken","dano por impacto":"damage per hit","danos":"damage","dano":"damage","defesa":"defense"
}
func _init():
 var phrases=EN.keys()
 phrases.sort_custom(func(a,b):return a.length()>b.length())
 pattern.compile("(?<![A-Za-zÀ-ÿ])(?:\\Q"+"\\E|\\Q".join(phrases)+"\\E)(?![A-Za-zÀ-ÿ])")

func localize(value):
 if !english:return value
 if EN.has(value):return EN[value]
 if cache.has(value):return cache[value]
 var out=""
 var cursor=0
 for found in pattern.search_all(value):
  out+=value.substr(cursor,found.get_start()-cursor)+EN[found.get_string()]
  cursor=found.get_end()
 out+=value.substr(cursor)
 if cache.size()>=512:cache.clear()
 cache[value]=out
 return out
