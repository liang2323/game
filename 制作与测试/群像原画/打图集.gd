extends SceneTree
# Keep only the connected figure inside each cell. Extra edge samples preserve antialiasing.
func isolate(img:Image, beast:bool)->Image:
	var w=img.get_width()
	var h=img.get_height()
	var data=img.get_data()
	var seen=PackedByteArray()
	seen.resize(w*h)
	var start=w*h/2
	var best=INF
	for y in h:
		for x in w:
			var idx=y*w+x
			var a=data[4*idx+3]
			if beast:
				var v=mini(data[4*idx],mini(data[4*idx+1],data[4*idx+2]))
				a=int(255.*(1.-smoothstep(222.,241.,v)) if a<242 else 255.)
				data[4*idx+3]=a
			if a>156:
				var score=absf(x-w*.5)+absf(y-h*.53)
				if score<best:
					best=score
					start=idx
	var todo=PackedInt32Array([start])
	seen[start]=1
	var stride=[-w,w,1,-1,w+1,w-1,-w-1,1-w]
	var head=0
	while head<todo.size():
		var idx=todo[head]
		head+=1
		for step in stride:
			var k=idx+step
			if k<0 or k>=w*h or seen[k] or absi(k%w-idx%w)>1:continue
			seen[k]=1
			if data[k*4+3]>102:todo.append(k)
	for k in w*h:
		if not seen[k]:data[k*4+3]=0
	var a=Image.create_from_data(w,h,false,Image.FORMAT_RGBA8,data)
	return a.get_region(a.get_used_rect())

func _initialize():
	var base=OS.get_environment("GAMEBASE")
	var cuts=[
	[[310,610,990],[305,585,1024],[305,596,1028],[300,586,1031]],
	[[300,603,986],[302,594,1002],[300,585,994],[300,580,1002]],
	[[280,568,998],[300,580,1013],[303,598,998],[300,571,982]],
	[[300,599,977],[308,575,989],[300,565,979],[310,559,991]],
	[[300,591,1010],[300,589,1005],[304,581,1008],[300,587,969]],
	[[332,722],[322,718],[341,721],[335,707]],
	[[302,584,974],[275,555,970],[263,551,974],[277,551,964]]]
	var dims=[]
	for n in 7:
		var src=Image.load_from_file(base+"/制作与测试/群像原画/sheet%d.png"%(7 if n==0 else n))
		src.convert(Image.FORMAT_RGBA8)
		var beast=n==5
		var cols=3 if beast else 4
		var sheet=Image.create(448*cols,336*4,false,Image.FORMAT_RGBA8)
		var ys=[0,314,625,936,1254] if not beast else [0,380,773,1098,1448]
		if n==4:ys[3]=926
		if n==6:ys[2]=618;ys[3]=932
		var sizes=[]
		for row in 4:
			var xs=[0]+cuts[n][row]+[src.get_width()]
			for col in cols:
				var img=isolate(src.get_region(Rect2i(xs[col],ys[row],xs[col+1]-xs[col],ys[row+1]-ys[row])),beast)
				var size=img.get_size()
				if size.x<110 or size.y<90 or size.x>444 or size.y>332:
					print("BAD ",n," ",row," ",col,size)
					quit(1)
					return
				sheet.blit_rect(img,Rect2i(Vector2i.ZERO,size),Vector2i(col*448+2,row*336+2))
				sizes.append([size.x,size.y])
		dims.append(sizes)
		sheet.fix_alpha_edges()
		sheet.save_png(base+"/Godot源码/art/duel%d.png"%n)
	var file=FileAccess.open(base+"/Godot源码/duel_cells.gd",FileAccess.WRITE)
	file.store_string("extends RefCounted\nconst DIMS="+JSON.stringify(dims)+"\n")
	file.close()
	print("ATLAS_OK")
	quit()

