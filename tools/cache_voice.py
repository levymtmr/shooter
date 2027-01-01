"""Offline production of the two damaged speech files with libespeak-ng."""
import ctypes as c
import random, math, array, wave

lib=c.CDLL('libespeak-ng.so.1')
rate=lib.espeak_Initialize(2,0,None,0)
speech=[]
@c.CFUNCTYPE(c.c_int,c.POINTER(c.c_short),c.c_int,c.c_void_p)
def receive(buf,n,events):
    if buf:
        speech.extend(buf[:n])
    return 0
lib.espeak_SetSynthCallback(receive)
for lang,voice,line in [('pt','pt-br+f3','Você consegue me ver?'),('en','en-us+f3','Can you see me?')]:
    speech.clear()
    assert lib.espeak_SetVoiceByName(voice.encode())==0
    lib.espeak_SetParameter(1,132,0)
    data=line.encode()
    assert lib.espeak_Synth(data,len(data)+1,0,1,0,1,None,None)==0
    assert max(speech)>500
    print(lang,rate,len(speech)/rate)
    rng=random.Random(8841)
    gain=22400/max(map(abs,speech))
    samples=array.array('h')
    def read(j):
        return speech[j] if 0<=j<len(speech) else 0
    for i in range(3*rate):
        t=i/rate
        j=i-int(rate*.38)
        signal=(read(j)+.22*read(j-int(rate*.105))+.10*read(j-int(rate*.184)))*gain
        glitch=.12<t<.21 or 1.04<t<1.065 or 2.77<t<2.82
        noise=rng.uniform(-1,1)*(2300 if glitch else 290)
        value=(signal*(.26 if glitch else 1.)+noise)*min(1,t*15,(3-t)*8)
        samples.append(max(-32767,min(32767,int(value))))
    with wave.open('game/audio/lyra_'+lang+'.wav','wb') as f:
        f.setparams((1,2,rate,0,'NONE','NONE'))
        f.writeframes(samples.tobytes())
