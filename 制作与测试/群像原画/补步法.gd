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

func split_region(img:Image,rows:bool):
	var data=img.get_data()
	var w=img.get_width()
	var h=img.get_height()
	var extent=w if not rows else h
	var lines=[0]
	for i in range(1,4):
		var mid=roundi(i*extent/4.)
		var best=INF
		var pick=mid
		for x in range(mid-extent/14,mid+extent/14):
			var cost=absf(x-mid)*.016
			for y in (w if rows else h):
				var p=(x*w+y if rows else y*w+x)*4
				if data[p+3]>100:cost+=1.
			if cost<best:
				best=cost
				pick=x
		lines.append(pick)
	lines.append(extent)
	return lines

func _initialize():
	var base=OS.get_environment("GAMEBASE")
	var dims=[]
	for n in 7:
		if n==5:
			dims.append([])
			continue
		var src=Image.load_from_file(base+"/制作与测试/群像原画/steps%d.png"%n)
		src.convert(Image.FORMAT_RGBA8)
		var sheet=Image.create(448*4,336*4,false,Image.FORMAT_RGBA8)
		var ys=split_region(src,true)
		var sizes=[]
		for row in 4:
			var strip=src.get_region(Rect2i(0,ys[row],src.get_width(),ys[row+1]-ys[row]))
			var xs=split_region(strip,false)
			for col in 4:
				var img=isolate(strip.get_region(Rect2i(xs[col],0,xs[col+1]-xs[col],strip.get_height())),false)
				var size=img.get_size()
				if size.x<110 or size.y<110 or size.x>444 or size.y>332:
					print("BAD ",n," ",row," ",col,size)
					quit(1)
					return
				sheet.blit_rect(img,Rect2i(Vector2i.ZERO,size),Vector2i(col*448+2,row*336+2))
				sizes.append([size.x,size.y])
		dims.append(sizes)
		sheet.fix_alpha_edges()
		sheet.save_png(base+"/Godot源码/art/step%d.png"%n)
	var file=FileAccess.open(base+"/Godot源码/step_cells.gd",FileAccess.WRITE)
	file.store_string("extends RefCounted\nconst DIMS="+JSON.stringify(dims)+"\n")
	file.close()
	print("STEP_ATLAS_OK")
	quit()
