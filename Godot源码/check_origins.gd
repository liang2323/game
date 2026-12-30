extends RefCounted
func run(g):
	for i in 4:
		for n in 2:
			g.go("title")
			g.profile.saves[1]={}
			g.profile.bank=9
			g.new_life(1)
			g.answer(0);g.answer(0);g.answer(0)
			g.pick(0,i)
			g.choose_era();g.pick_era(1);g.check_enter()
			if g.screen!="arrival" or g.s.origin!=i: return fail(g,"start")
			if n==0:
				g.quit_to_title()
				g.resume(1,false)
				if g.screen!="arrival":return fail(g,"early save")
			g.tw=100.
			await g.snap(str(i)+"_"+str(n)+"_"+g.T.ORIGINS[i][0])
			g.test_click(471,787+n*68)
			if g.s.get("first_act",-1)!=n or g.s.stage!=0:return fail(g,"click")
			if n==0 and (g.screen!="sd" or g.site!="dock"):return fail(g,"dock")
			if n==1 and (g.screen!="story" or g.site!=g.FirstDay.NEXT[i]):return fail(g,"town")
			if g.s.coin!=[[60,72],[60,60],[60,60],[115,148]][i][n]:return fail(g,"coins")
			if i==1 and (g.s.items[0]!=2+n or g.s.items[1]!=2+n):return fail(g,"med")
			if i==2 and g.s.fame!=n:return fail(g,"fame")
			if n==0 and i>0:
				var id=g.FirstDay.CONTACTS[i]
				if g.aff0(id)<=g.REL.npc(id).init:return fail(g,"friend")
			var money=g.s.coin
			g.FirstDay.choose(g,1)
			if money!=g.s.coin:return fail(g,"double")
			g.quit_to_title();g.resume(1,false)
			if g.screen!="world" or g.s.first_act!=n or g.s.coin!=money:return fail(g,"resume")
			g.at_place(["tea","hall","dock","dock"][i])
			g.meet_local(g.FirstDay.CONTACTS[i])
			await g.snap(str(i)+"_"+str(n)+"_问候")
			g.local_act("chat")
			if g.screen!="chat":return fail(g,"chat")
			await g.snap(str(i)+"_"+str(n)+"_细谈")
			g.test_click(1111,57)
			if g.screen=="chat":return fail(g,"leave")
	print("ORIGINS_OK 4 origins x 2 decisions, saves, greetings")
	g.get_tree().quit()
func fail(g,msg):
	push_error("ORIGINS_FAIL "+msg+" "+g.screen+" "+str(g.s.origin))
	g.get_tree().quit(1)
