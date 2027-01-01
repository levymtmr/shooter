extends RefCounted
var active=false
var cursor=0
var device=-1
var trigger_down=false
var sticks=[Vector2.ZERO,Vector2.ZERO]

func connection_changed(w,id,connected):
 if !connected and device==id:
  active=false
  device=-1
  sticks.fill(Vector2.ZERO)
  w.axis.fill(Vector2.ZERO)
  if w.state=="play" and w.ending=="":w.screen("pause")

func tap(w,point):
 var event=InputEventScreenTouch.new()
 event.pressed=true
 event.position=point
 event.index=99
 w._input(event)

var toss_down=false
func handle(w,e):
 if e is InputEventScreenTouch and e.pressed and e.index!=99:
  if active:w.axis.fill(Vector2.ZERO)
  sticks.fill(Vector2.ZERO)
  active=false
  return false
 if e is InputEventJoypadMotion:
  if e.axis==JOY_AXIS_TRIGGER_LEFT:
   var pressed=e.axis_value>.55
   if pressed and !toss_down and w.state=="bag" and !w.gear.pack.tree:w.gear.pack.toss(w)
   toss_down=pressed
   return true
  if e.axis==JOY_AXIS_TRIGGER_RIGHT:
   var down=e.axis_value>.55
   if down and !trigger_down and w.state=="bag" and !w.gear.pack.tree:w.gear.pack.try_item(w)
   trigger_down=down
   return true
  if e.axis>JOY_AXIS_RIGHT_Y:return true
  var i=int(e.axis/2)
  sticks[i][e.axis%2]=e.axis_value
  var v=sticks[i]
  if v.length()>.21:
   active=true
   device=e.device
  if active and w.state=="play":
   w.axis[i]=w.to_world(v.normalized()*clampf((v.length()-.2)/.8,0.,1.))
  return true
 if !(e is InputEventJoypadButton):return false
 if !e.pressed:return true
 active=true
 device=e.device
 var button=e.button_index
 var mid=w.size*.5
 var g=w.gear
 if w.state=="map":
  if button in [JOY_BUTTON_B,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_START]:w.screen("play")
  return true
 if w.state=="play":
  match button:
   JOY_BUTTON_DPAD_RIGHT:w.screen("map")
   JOY_BUTTON_START:w.screen("pause")
   JOY_BUTTON_BACK,JOY_BUTTON_DPAD_UP:tap(w,g.bag(w).get_center())
   JOY_BUTTON_A:
    if w.loot.cleared or !g.nearby.is_empty() or (w.dungeon.index<0 and w.dungeon.gate(w.actors[0].p)>=0):tap(w,g.shop(w).get_center())
   JOY_BUTTON_B:w.action(1)
   JOY_BUTTON_X:w.action(4)
   JOY_BUTTON_Y:w.action(0)
   JOY_BUTTON_LEFT_SHOULDER:w.action(2)
   JOY_BUTTON_RIGHT_SHOULDER:w.action(3)
   JOY_BUTTON_DPAD_DOWN:w.action(5)
  return true
 if w.state=="bag":
  g.pack.pad(w,button)
  return true
 if w.state=="shop":
  match button:
   JOY_BUTTON_B,JOY_BUTTON_BACK,JOY_BUTTON_START:w.screen("play")
   JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER:
    tap(w,g.category(mid,posmod(g.tab+(1 if button==JOY_BUTTON_RIGHT_SHOULDER else -1),3)).get_center())
    cursor=0
   JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT:
    g.change_page(1 if button==JOY_BUTTON_DPAD_RIGHT else -1)
    cursor=0
   JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN:
    cursor=posmod(cursor+(1 if button==JOY_BUTTON_DPAD_DOWN else -1),2 if g.page>=2 else 3)
    g.pending=-1
    g.notice=""
   JOY_BUTTON_Y:w.fitting.compare(g,cursor)
   JOY_BUTTON_A:g.select(w,g.item_at(cursor))
   JOY_BUTTON_X:g.sell(w,g.item_at(cursor))
  return true
 match button:
  JOY_BUTTON_DPAD_LEFT:cursor=posmod(cursor-1,w.options().size())
  JOY_BUTTON_DPAD_RIGHT:cursor=(cursor+1)%w.options().size()
  JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_UP:
   if w.options().size()>3:cursor=posmod(cursor+(2 if button==JOY_BUTTON_DPAD_DOWN else -2),8)
  JOY_BUTTON_A:tap(w,w.tile(cursor).get_center())
  JOY_BUTTON_B,JOY_BUTTON_START:
   if w.state=="pause":w.screen("play")
  JOY_BUTTON_LEFT_SHOULDER:
   if w.state in ["menu","pause"]:tap(w,w.save_card((w.slot.selected+1)%3).get_center())
  JOY_BUTTON_RIGHT_SHOULDER:tap(w,w.language_rect().get_center())
  JOY_BUTTON_Y:tap(w,w.audio_rect().get_center())
  JOY_BUTTON_X:
   if w.state in ["pause","upgrade"] and w.dungeon.index>=0:tap(w,w.city_exit().get_center())
 return true

func paint(w):
 if !active:return
 var mid=w.size*.5
 if w.state=="play":
  w.label(Vector2(mid.x,w.size.y-119),"A interagir   B dash   X recarga   Y alta   LB/RB poderes   ↓ granada   ↑ mochila   → mapa",16)
 elif w.state not in ["bag","shop"]:
  w.hud.draw_rect(w.tile(cursor).grow(4),w.Y,false,3.)
  var hint="← → escolher    A confirmar    Y áudio"
  if w.state!="upgrade":hint+="    RB idioma"
  if w.state in ["pause","upgrade"] and w.dungeon.index>=0:hint+="    X voltar à cidade"
  w.label(mid+Vector2(0,265),hint,17)
