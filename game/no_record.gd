extends RefCounted
# Step 21 was the end of 1.0.40. Its payment was already booked.
enum {LOG=21,TRACE,EXIT,COWORKER,WITNESS,REGISTRY,EMPTY,SHOP,FILES,WRONG,PLAYBACK,RETURN_HOME,DINNER,TALK,REACTION,AFTER,DONE}
const TARGETS={LOG:Vector2(2,-1.55),EXIT:Vector2(3,2),COWORKER:Vector2(13.25,-5.23),REGISTRY:Vector2(9.4,-5.23),SHOP:Vector2(5.65,-5.23),RETURN_HOME:Vector2(2,-5.23),DINNER:Vector2(1,-1)}
const MARKERS={COWORKER:"IVO",REGISTRY:"ID  /  07",SHOP:"FIX  •  24",RETURN_HOME:"07  /  412"}
const TASKS={
 LOG:["02   /   Consulte o histórico da cadeira","02   /   Check the chair log"],
 EXIT:["Saia da Vektor pelo elevador","Take the elevator out of Vektor"],
 COWORKER:["Fale com Ivo, seu colega de turno","Talk to Ivo from your shift"],
 REGISTRY:["Pesquise Lyra no registro civil","Look up Lyra in the civil registry"],
 SHOP:["Leve o cache à assistência técnica","Take the cache to the repair shop"],
 RETURN_HOME:["19:30   /   Volte para casa","19:30   /   Return home"],
 DINNER:["Jante com Maya","Join Maya for dinner"]}
const DIALOG={
 TRACE:["VEKTOR   /   8841","Uma sessão nas últimas 72 h. Só a sua.","Queda às 08:17:06. O cache local ficou aberto.","One session in 72 hours. Yours.","Link lost at 08:17:06. Local cache still open.","Copiar cache","Copy cache"],
 WITNESS:["IVO   /   VEKTOR","Eu ouvi você dizer “Lyra” antes da queda.","Tenta o registro civil. A Vektor só guarda IDs.","I heard you say “Lyra” before the link dropped.","Try the civil registry. Vektor only keeps IDs.","Procurar Lyra","Find Lyra"],
 EMPTY:["DISTRITO 07   /   ID NULL","Nenhum registro de Lyra com esse sinal neural.","Há três arquivos de voz no cache da cadeira.","No Lyra on file matching this neural signature.","The chair cache contains three voice files.","Ver assistência","Find repair shop"],
 FILES:["FIX 24   /   CACHE","O link caiu às 08:17:06. A gravação termina aí.","Qual trecho de três segundos vamos restaurar?","The link dropped at 08:17:06. Recording ends there.","Which three seconds should we restore?"],
 WRONG:["FIX 24   /   CRC","Só ruído do ventilador. O cache está intacto.","Subtraia três segundos do horário da queda.","Just fan noise. The cache is intact.","Subtract three seconds from the disconnect time.","Tentar de novo","Try again"],
 PLAYBACK:["LYRA   /   8841.WAV     •     00:03","“Você consegue me ver?”","Voz recuperada da memória local da cadeira.","“Can you see me?”","Voice recovered from the chair's local memory."],
 TALK:["MAYA   /   19:42","Esquentei seu prato duas vezes. Você nem tocou.","O que aconteceu no trabalho hoje?","I've warmed your plate twice. You haven't touched it.","What happened at work today?"]}
const BUTTONS={
 FILES:[["08:17:00","08:17:00"],["08:17:03","08:17:03"],["08:17:06","08:17:06"]],
 PLAYBACK:[["Ouvir de novo","Replay"],["Voltar para casa","Head home"]],
 TALK:[["Contar e tocar áudio","Tell her and play it"],["Pedir um tempo","Ask for time"],["Mentir sobre o turno","Lie about work"]]}
const RESPONSES=[
 ["Eu ouvi. Ela fez uma pergunta e esperou por você.","Amanhã vejo se a clínica conhece esse sinal.","I heard her. She asked a question and waited for you.","Tomorrow I'll ask the clinic about that signal."],
 ["Tudo bem. Não precisa me contar agora.","Só me avisa que chegou inteiro da próxima vez.","Okay. You don't have to tell me just yet.","Just let me know you're safe next time."],
 ["Turno normal? A Vektor me ligou às oito e vinte.","Sou seu contato de emergência. Você esqueceu?","Routine shift? Vektor called me at eight twenty.","I'm your emergency contact. Did you forget?"]]
const FUTURE=[
 ["Maya anotou o sinal no verso de uma receita.","Vocês vão investigar juntos.","Maya wrote the signal on a prescription slip.","You'll investigate together."],
 ["Maya deixou uma xícara ao seu lado.","Ela espera que você retome a conversa.","Maya left a cup beside you.","She's waiting for you to open up."],
 ["Maya levou o prato dela para o quarto.","Por enquanto, você vai investigar sozinho.","Maya took her plate to the bedroom.","For now, you'll investigate alone."]]
var answer=-1
var trust=0
var tension=0
var ally=false
var pending=false
var voice=AudioStreamPlayer.new()
var actors={}
var dinner
var evidence=false
func setup(w,k,office,home):
 w.mixer.add_child(voice)
 for id in MARKERS:
  var n=k.citizen(w,2 if id==COWORKER else 0) if id in [COWORKER,SHOP] else k.metropolis.prop(w,"terminal",Vector3.ZERO)
  n.position=w.xyz(TARGETS[id])
  n.rotation.y=PI if id in [COWORKER,SHOP] else 0.
  actors[id]=n
 k.metropolis.prop(office,"panel",Vector3(3.66,1.1,2),-PI*.5)
 for x in [.32,1.77]:
  k.part(x,1.06,-.86,.51,.045,.51,Color("eee5c8"),1)
  k.part(x,1.12,-.86,.36,.11,.36,Color("c89747"),1)
  for i in 4:k.part(x-.1+i*.063,1.18,-.89+.05*sin(i),.071,.04,.13,Color("819448"),3)
 dinner=k.finish(home,"dinner")
func status(en):
 if answer<0:return ""
 var bond=["TRUST","CONFIANÇA"][int(!en)]
 var stress=["TENSION","TENSÃO"][int(!en)]
 return "MAYA   /   %s %+d    •    %s %d"%[bond,trust,stress,tension]
func reset(data={}):
 answer=data.get("answer",-1)
 trust=data.get("trust",0)
 tension=data.get("tension",0)
 ally=data.get("ally",false)
 evidence=data.get("evidence",false)
 pending=data.get("pending",false)
func snapshot():
 return {answer=answer,trust=trust,tension=tension,ally=ally,evidence=evidence,pending=pending}
func play(w):
 if w.mixer.mode==2:return
 voice.stream=preload("res://audio/lyra_en.wav") if w.lang.english else preload("res://audio/lyra_pt.wav")
 voice.play()
func sync(w,step):
 dinner.visible=step>=DINNER and step<DONE
 voice.stop()
 voice.stream_paused=false
 for id in actors:actors[id].visible=step==id or (id==SHOP and step in [FILES,WRONG,PLAYBACK]) or (id==COWORKER and step==WITNESS) or (id==REGISTRY and step==EMPTY)
 if step==PLAYBACK or (step==REACTION and ally):play(w)
func line(step,en):
 if step==REACTION:return ["MAYA"]+RESPONSES[answer]+["Continuar","Continue"]
 if step==AFTER:return [status(en)]+FUTURE[answer]+["Concluir capítulo","Finish chapter"]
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
  RETURN_HOME:s.pos=Vector2(3,2)
  DINNER:s.pos=Vector2(.64,.1)
  TALK:
   answer=i
   trust+=[2,0,-2][i]
   tension+=[0,1,2][i]
   ally=i==0
  AFTER:
   w.dungeon.arrival=TARGETS[RETURN_HOME]
   w.spawn()
 s.go(w,next)
