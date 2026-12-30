extends RefCounted
const HEADS=preload("res://art/portraits.png")
static func role(index:int, hero:int)->int:
	return int({0:hero,1:hero,2:2,3:5,4:7,5:6,6:8,7:3,8:4}.get(index,-1))
static func paint(canvas:CanvasItem,slot:int,rect:Rect2,era:=1):
	var a=rect.position
	var b=rect.end
	var top=Color("183139")
	var bottom=Color("80644e")
	canvas.draw_polygon(PackedVector2Array([a,Vector2(b.x,a.y),b,Vector2(a.x,b.y)]),PackedColorArray([top,top,bottom,bottom]))
	var cell=HEADS.get_size()/Vector2(9,3)
	canvas.draw_texture_rect_region(HEADS,rect,Rect2(Vector2(slot,era)*cell,cell))
	canvas.draw_rect(rect,Color("b99c6d"),false,1.0)
