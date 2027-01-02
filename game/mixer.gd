extends Node

const NAMES=["score","rain","shot","reload","dash","blast","cash","scatter","auto","precision","launch"]
var clips={}
var voices=[]
var cursor=0
var music=AudioStreamPlayer.new()
var rain=AudioStreamPlayer.new()
var mode=0
var cooldown=0.

func _ready():
	for name in NAMES:
		var path="res://audio/"+name+".ogg"
		if ResourceLoader.exists(path):clips[name]=load(path)
	for i in 10:
		var voice=AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)
	for key in ["score","rain"]:
		var player=music if key=="score" else rain
		add_child(player)
		if clips.has(key):
			player.stream=clips[key]
			player.stream.loop=true
			player.volume_db=-15 if key=="score" else -22
			player.play()

func _process(dt):
	cooldown=maxf(0.,cooldown-dt)
	var target=-14. if get_parent().state=="play" else -19.
	music.volume_db=move_toward(music.volume_db,target,dt*12.)

func set_mode(value):
	mode=value
	music.stream_paused=mode!=0
	rain.stream_paused=mode==2
	if mode==2:
		for v in voices:v.stop()

func cue(key,db=-12.,pitch=1.):
	if mode==2 or !clips.has(key):return
	var v=voices[cursor]
	cursor=(cursor+1)%voices.size()
	if v.stream!=clips[key]:v.stream=clips[key]
	v.volume_db=db
	v.pitch_scale=pitch
	v.play()

func enemy(distance):
	if cooldown>0 or distance>13:return
	cooldown=.14
	cue("shot",-17.-distance*.7,.72)
