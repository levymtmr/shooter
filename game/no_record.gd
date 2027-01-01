extends RefCounted
# Step 21 was the end of 1.0.40. Its payment was already booked.
enum {LOG=21,TRACE,EXIT,COWORKER,WITNESS,REGISTRY,EMPTY,SHOP,FILES,WRONG,PLAYBACK,RETURN_HOME,DESK,TALK,REACTION,AFTER,DONE}
const TARGETS={LOG:Vector2(2,-1.55),EXIT:Vector2(3,2),COWORKER:Vector2(13.25,-5.23),REGISTRY:Vector2(9.4,-5.23),SHOP:Vector2(5.65,-5.23),RETURN_HOME:Vector2(2,-5.23),DESK:Vector2(1,-1)}
const MARKERS={COWORKER:"IVO",REGISTRY:"ID  /  07",SHOP:"FIX  •  24",RETURN_HOME:"07  /  412"}
const TASKS={
 LOG:["02   /   Consulte o histórico da cadeira","02   /   Check the chair log"],
 EXIT:["Saia da Vektor pelo elevador","Take the elevator out of Vektor"],
 COWORKER:["Fale com Ivo, seu colega de turno","Talk to Ivo from your shift"],
 REGISTRY:["Pesquise Lyra no registro civil","Look up Lyra in the civil registry"],
 SHOP:["Leve o cache à assistência técnica","Take the cache to the repair shop"],
 RETURN_HOME:["19:30   /   Volte para casa","19:30   /   Return home"],
 DESK:["Organize as pistas na mesa","Review the clues at your desk"]}
const DIALOG={
 TRACE:["VEKTOR   /   8841","Uma sessão nas últimas 72 h. Só a sua.","Queda às 08:17:06. O cache local ficou aberto.","One session in 72 hours. Yours.","Link lost at 08:17:06. Local cache still open.","Copiar cache","Copy cache"],
 WITNESS:["IVO   /   VEKTOR","Eu ouvi você dizer “Lyra” antes da queda.","Tenta o registro civil. A Vektor só guarda IDs.","I heard you say “Lyra” before the link dropped.","Try the civil registry. Vektor only keeps IDs.","Procurar Lyra","Find Lyra"],
 EMPTY:["DISTRITO 07   /   ID NULL","Nenhum registro de Lyra com esse sinal neural.","Há três arquivos de voz no cache da cadeira.","No Lyra on file matching this neural signature.","The chair cache contains three voice files.","Ver assistência","Find repair shop"],
 FILES:["FIX 24   /   CACHE","O link caiu às 08:17:06. A gravação termina aí.","Qual trecho de três segundos vamos restaurar?","The link dropped at 08:17:06. Recording ends there.","Which three seconds should we restore?"],
 WRONG:["FIX 24   /   CRC","Só ruído do ventilador. O cache está intacto.","Subtraia três segundos do horário da queda.","Just fan noise. The cache is intact.","Subtract three seconds from the disconnect time.","Tentar de novo","Try again"],
 PLAYBACK:["LYRA   /   8841.WAV     •     00:03","“Você consegue me ver?”","Voz recuperada da memória local da cadeira.","“Can you see me?”","Voice recovered from the chair's local memory."],
 TALK:["412   /   19:42","Um colchão, duas caixas e um áudio de três segundos.","Onde procurar o corpo de Lyra primeiro?","A mattress, two boxes and three seconds of audio.","Where should I start looking for Lyra's body?"]}
const BUTTONS={
 FILES:[["08:17:00","08:17:00"],["08:17:03","08:17:03"],["08:17:06","08:17:06"]],
 PLAYBACK:[["Ouvir de novo","Replay"],["Voltar para casa","Head home"]],
 TALK:[["Clínicas","Clinics"],["Desaparecidos","Missing people"],["Origem do sinal","Signal source"]]}
const LEADS=[
 ["O ruído lembra o pulso de um monitor neural.","Uma clínica pode reconhecer a frequência.","That noise sounds like a neural monitor.","A clinic might recognize the frequency."],
 ["Sem registro civil. E se Lyra for um apelido?","Vou cruzar a voz com os relatos das famílias.","No civil record. What if Lyra is a nickname?","I'll compare her voice with the families' reports."],
 ["Há um segundo pulso antes da desconexão.","Alguém transmitiu de fora da Vektor.","There's a second pulse before disconnect.","Someone transmitted from outside Vektor."]]
var lead=-1
var pending=false
var voice=AudioStreamPlayer.new()
var actors={}
var evidence=false
func setup(w,k,office,home):
 w.mixer.add_child(voice)
 for id in MARKERS:
  var n=k.citizen(w,2 if id==COWORKER else 0) if id in [COWORKER,SHOP] else k.metropolis.prop(w,"terminal",Vector3.ZERO)
  n.position=w.xyz(TARGETS[id])
  n.rotation.y=PI if id in [COWORKER,SHOP] else 0.
  actors[id]=n
 k.metropolis.prop(office,"panel",Vector3(3.66,1.1,2),-PI*.5)
func reset(data={}):
 lead=data.get("lead",-1)
 evidence=data.get("evidence",false)
 pending=data.get("pending",false)
func snapshot():
 return {lead=lead,evidence=evidence,pending=pending}
func play(w):
 if w.mixer.mode==2:return
 voice.stream=preload("res://audio/lyra_en.wav") if w.lang.english else preload("res://audio/lyra_pt.wav")
 voice.play()
func sync(w,step):
 voice.stop()
 voice.stream_paused=false
 for id in actors:actors[id].visible=step==id or (id==SHOP and step in [FILES,WRONG,PLAYBACK]) or (id==COWORKER and step==WITNESS) or (id==REGISTRY and step==EMPTY)
 if step==PLAYBACK:play(w)
func line(step,en):
 if step==REACTION:return ["LYRA   /   8841"]+LEADS[lead]+["Anotar","Save lead"]
 if step==AFTER:return ["02   /   412","Guardei o áudio. Amanhã vou seguir essa pista.","Os túneis guardam arquivos. Vou investigar a pé.","I saved the recording. Tomorrow I'll follow this lead.","There are records in the tunnels. I’ll go on foot.","Concluir capítulo","Finish chapter"]
 return DIALOG.get(step,[])
func interact(w,s,i):
 var next=s.step+1
 match s.step:
  EXIT:
   w.dungeon.arrival=w.shift.STOP
   w.spawn()
  FILES:
   if i==1:
    evidence=true
    next=PLAYBACK
  WRONG:next=FILES
  PLAYBACK:
   if i==0:next=PLAYBACK
  RETURN_HOME:
   s.pos=Vector2(3,2)
   w.net.life.advance(maxi(0,19-w.net.life.hour%24))
  DESK:s.pos=Vector2(.64,.1)
  TALK:lead=i
  AFTER:
   w.dungeon.arrival=TARGETS[RETURN_HOME]
   w.spawn()
 s.go(w,next)
