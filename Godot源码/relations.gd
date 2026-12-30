extends RefCounted
# 乡里与委托数据（剧情 / 对话树 / 好感 / 委托）
# 节点：s=说话人（NPC id / hero / narr）  e=表情差分键（留空用主立绘）  t=台词  fx=进入即生效  next=下一节点  choices=[{t,req,fx,next}]

const NPCS = [
	{"id":"laofeng","name":"老冯","role":"茶肆掌柜","place":"云汀渡 · 茶肆","likes":"酒、花生米","init":15,"bg":["village",-1,0.5],"meet":"f_meet","again":"f_hub",
	 "bio":"冯四海，人称老冯，五十出头，算盘打得比嘴还快。在这渡口听了二十年墙根，谁家欠他几文茶钱，他能记到第二年开春。嘴上没一句软话，心却比茶壶还烫。"},
	{"id":"chenmochi","name":"陈墨池","role":"听雨楼 · 剑堂长老","place":"云汀渡 · 听雨楼","likes":"好灯芯、旧剑谱","init":5,"bg":["scenes",2,0.52],"meet":"c_meet","again":"c_hub",
	 "bio":"陈墨池，听雨楼剑堂长老。清瘦，寡言，一天到晚剪灯芯。楼中弟子背地里叫他「陈三剪」，可没人敢当着他的面偷懒。"},
	{"id":"shenqinghe","name":"沈青禾","role":"听雨楼 · 长老亲传","place":"云汀渡 · 听雨楼","likes":"金疮药、野菊花","init":15,"bg":["scenes",2,0.46],"meet":"s_meet","again":"s_hub",
	 "bio":"沈青禾，陈墨池座下唯一亲传。嘴上爱笑，手上利落；晒药抄书样样在行，谁要仗势欺人，她能追着骂三条街。"},
	{"id":"guchangfeng","name":"顾长风","role":"听雨楼 · 大长老亲传","place":"云汀渡 · 听雨楼","likes":"好剑、烈酒","init":5,"bg":["scenes",2,0.46],"meet":"g_meet","again":"g_hub",
	 "bio":"顾长风，大长老顾松岚的亲传弟子。剑练了十年，架子比剑还端得高；嘴毒，护短，半夜翻墙替人出头的事也干过。"},
	{"id":"liusanniang","name":"柳三娘","role":"听雨楼 · 掌法长老","place":"云汀渡 · 听雨楼","likes":"酱牛肉、好酒","init":10,"bg":["scenes",2,0.46],"meet":"w_meet","again":"w_hub",
	 "bio":"柳三娘，听雨楼掌法长老。四十来岁，笑声比石锁落地还响。年轻时在汴京码头打过把式，一身横练的筋骨。"},
	{"id":"xiaoliu","name":"小六","role":"听雨楼 · 杂役弟子","place":"云汀渡 · 渡口","likes":"红薯干、炒豆子","init":10,"bg":["village",-1,0.5],"meet":"l_meet","again":"l_hub",
	 "bio":"小六，十五六岁，听雨楼杂役弟子。扫地、挑水、跑腿全包，嘴碎但记性好，楼里楼外的闲话没有他不知道的。"},
	{"id":"zhouxiaozhou","name":"周小舟","role":"渡口船工 · 同行","place":"云汀渡 · 渡口","likes":"腌鱼、干粮","init":25,"bg":["scenes",1,0.46],"meet":"z_meet","again":"z_hub",
	 "bio":"周小舟，云汀渡的年轻船工。补网、拉纤、看水色样样在行。沉船那夜他在桥下，看见了别人没看见的东西。"},
	{"id":"aniu","name":"阿牛","role":"渡口脚夫","place":"云汀渡 · 渡口","likes":"热汤面、实在话","init":5,"bg":["village",-1,0.5],"meet":"n_meet","again":"n_hub",
	 "bio":"阿牛，云汀渡码头的脚夫，二十出头，力气大心眼实。老娘卧病在床，工钱又被船老大扣着；沉船那夜他被人叫去抬了袋子，为护住一同扛包的弟兄，不敢轻易开口。"},
]

const NODES = {
	# ---------------- 老冯 ----------------
	"f_meet":{"s":"laofeng","t":"哟，生面孔。喝茶可以，赊账免谈——这月第三个赊账的，昨儿把我半坛酸梅汤都顺走了。","fx":{"flag":"met_feng"},
		"choices":[
			{"t":"那半坛酸梅汤算我的。这十文先拿着。","req":{"coin":10},"fx":{"coin":-10,"aff":{"laofeng":6}},"next":"f_tea_paid"},
			{"t":"赊账的那位是什么人？","next":"f_aniu"},
			{"t":"掌柜的，镇上最近有什么新鲜事？","next":"f_town"},
			{"t":"没钱喝什么茶，走了。","fx":{"aff":{"laofeng":-2}},"next":"f_cold"}]},
	"f_tea_paid":{"s":"laofeng","t":"（一愣，随即乐了）嘿，你这人有点意思。十文钱不多，可这年头肯替生人掏钱的少。行，这份情老冯记下了——往后要问事、要买药，尽管来。","next":"f_hub"},
	"f_aniu":{"s":"laofeng","e":"e1","t":"阿牛？码头扛包的，人老实得像块磨刀石。前儿夜里江心沉了赈粮船，他一早跑上跑下，工钱没影，倒先把自己灌醉了。你要找他，问小六——那小子整天跟船帮屁股后头转。","next":"f_hub"},
	"f_town":{"s":"laofeng","t":"新鲜事？就三桩：听雨楼收徒、江心沉了粮船、城门那杆枪。哦，还有我三弟在镇东新开了间茶棚，别去，难喝。","choices":[
			{"t":"听雨楼怎么拜师？","next":"f_tingyu"},
			{"t":"沉船是怎么回事？","next":"f_chenchuan"},
			{"t":"说回赊账的事。","next":"f_aniu"},
			{"t":"知道了。","next":"f_hub"}]},
	"f_tingyu":{"s":"laofeng","t":"听雨楼的谢掌门，我年轻时见过一回。没见他出过剑，倒见他扶一个挑担的老汉上楼。如今管弟子的是陈墨池陈长老——面冷，心不冷。想学剑，先在他跟前把腰弯下来。","next":"f_hub"},
	"f_chenchuan":{"s":"laofeng","e":"e1","t":"（他把抹布攥紧了）那夜雨大得跟泼水似的。我听见船板撞岸的响动，可一睁眼，全镇的狗一声都不叫。这话街上别乱说。渡口有耳朵。","fx":{"flag":"knows_ship"},"next":"f_hub"},
	"f_cold":{"s":"laofeng","e":"e1","t":"哼，没钱的多了，你算老几。要喝水，井在街角。","next":""},
	"f_hub":{"s":"laofeng","t":"（抹布一甩）客官，茶要热的，话嘛，得挑着听。还想问什么？","choices":[
			{"t":"酸梅汤的事，我帮你想想办法。","next":"f_debt2"},
			{"t":"镇上的门路。","next":"f_town"},
			{"t":"告辞。","next":"f_bye"}]},
	"f_debt2":{"s":"laofeng","t":"那敢情好。替我捎句话给阿牛，欠的汤钱不急——他要是肯回码头拉纤，这笔账老冯不要了。劝得成，你当面来找我领谢礼。","fx":{"flag":"laofeng_quest"},"next":"f_hub"},
	"f_bye":{"s":"laofeng","t":"慢走啊。茶钱下次一起算——啊不对，你又没喝。","next":""},

	# ---------------- 小六 ----------------
	"l_meet":{"s":"xiaoliu","t":"（抱着一摞碗筷差点撞到你）让让让让——哎哟！对不住！你是新来的吧？我在听雨楼当杂役弟子，我叫小六，扫地、挑水、跑腿、挨骂，全归我。","fx":{"flag":"met_xiaoliu"},
		"choices":[
			{"t":"杂役弟子……什么时候能学武？","next":"l_rank"},
			{"t":"码头那个醉汉阿牛，你认得吗？","next":"l_aniu"},
			{"t":"有什么要我帮忙的？","next":"l_help"},
			{"t":"改天再聊。","next":"l_bye"}]},
	"l_rank":{"s":"xiaoliu","t":"学武？先得把杂役熬成记名，再外门、内门……照我这劲头，大概明年秋天吧。（他自己先乐了）不过沈师姐说，扫地也是练功。我扫了半年地，现在扎马步能蹲一炷香！","next":"l_hub"},
	"l_aniu":{"s":"xiaoliu","t":"阿牛哥啊？认得！他哪是赖账的人——沉船那夜他帮着抬人，脚让缆绳勒了道口子，工钱又被船老大扣着，心里憋屈才去灌酒。你要劝他，就说：冯掌柜的酸梅汤是留给仗义人喝的，不是给醉鬼的。","choices":[
			{"t":"这话我带给他。酸梅汤的事我会跟冯掌柜说通。","fx":{"aff":{"xiaoliu":4},"stat":{"wit":1}},"next":"l_aniu2"},
			{"t":"我再想想。","next":"l_hub"}]},
	"l_aniu2":{"s":"xiaoliu","t":"（重重拍了下大腿）对！就是这个理！你见着阿牛哥，把这话当面说给他听——他要是肯站起来回码头，我请你吃我娘晒的红薯干！","fx":{"flag":"aniu_hint"},"next":"l_hub"},
	"l_help":{"s":"xiaoliu","t":"还真有一桩。冯掌柜今早托我给他带个话：酸梅汤的事他不追究了，就盼阿牛早点回码头。可我这一天三趟水还没挑完……","choices":[
			{"t":"我去替你说一声。","fx":{"aff":{"xiaoliu":4}},"next":"l_help2"},
			{"t":"我先忙别的。","next":"l_hub"}]},
	"l_help2":{"s":"xiaoliu","t":"那敢情好！你到茶肆见着冯掌柜，就说小六把话带到了。他这人嘴碎心软，你别怕他！","next":"l_hub"},
	"l_hub":{"s":"xiaoliu","t":"（把碗筷往门槛上一搁）听雨楼里的事我都知道点儿——你想听谁的？","choices":[
			{"t":"听说沈师姐是长老亲传？","next":"l_shen"},
			{"t":"那位顾长风师兄好相处吗？","next":"l_gu"},
			{"t":"陈长老是个怎样的人？","next":"l_chen"},
			{"t":"阿牛的事，再说仔细些。","next":"l_aniu"},
			{"t":"改天再聊。","next":"l_bye"}]},
	"l_shen":{"s":"xiaoliu","t":"沈师姐人最好。上回我打碎了她一盆兰草，她一句重话都没说，还教我认了半个月的草药。不过她也有脾气——谁仗势欺人，她能追着人骂三条街。","next":"l_hub"},
	"l_gu":{"s":"xiaoliu","t":"顾师兄？（压低嗓门，左右看看）他眼睛长在头顶上。……上个月有人骂我是扫地的，他顺手把人嘴给堵了。别告诉他是我说的。","next":"l_hub"},
	"l_chen":{"s":"xiaoliu","t":"陈长老啊——不骂人，可你往他跟前一站，自己就先心虚了。他剪灯芯能剪一炷香，一句话不说。沈师姐说，他年轻时候是个话痨。","next":"l_hub"},
	"l_bye":{"s":"xiaoliu","t":"好嘞，你忙！我这两只碗还没洗完呢——","next":""},

	# ---------------- 陈墨池 ----------------
	"c_meet":{"s":"chenmochi","t":"（眼皮不抬，手里剪着灯芯）又来一个提剑的？（他吹了吹灯芯）手，伸出来。","fx":{"flag":"met_chenmochi"},
		"choices":[
			{"t":"（老实伸手）握过锄头，也挑过柴。","fx":{"aff":{"chenmochi":4}},"next":"c_hand"},
			{"t":"（抱拳）前辈考校，晚辈不敢吹嘘。","fx":{"aff":{"chenmochi":1}},"next":"c_modest"},
			{"t":"（把桌角一只茶壶稳稳提起，放回原处）前辈要考什么，划下道来便是。","req":{"attr":{"str":12}},"fx":{"aff":{"chenmochi":5}},"next":"c_hard"}]},
	"c_hand":{"s":"chenmochi","t":"手上有茧，心里没火。（把剪子放下）学剑先学站。去把「太祖长拳」练熟，再来同我谈剑。","next":"c_hub"},
	"c_modest":{"s":"chenmochi","t":"嗯。嘴倒是乖。（瞥你一眼）可剑不认嘴。","next":"c_hub"},
	"c_hard":{"s":"chenmochi","e":"e1","t":"（他终于抬眼，把你上下打量一遍）有点骨头。听雨楼的规矩：杂役、记名、外门、内门、亲传，一级级往上走。想让我多看你一眼，先做两件事——去石坪赢一场，再把日课做满。","next":"c_hub"},
	"c_hub":{"s":"chenmochi","t":"（灯芯剪下一截，落进铜盘）还有事？","choices":[
			{"t":"听雨楼的规矩，怎么个说法？","next":"c_rule"},
			{"t":"我想请教剑理。","next":"c_sword"},
			{"t":"我想去石坪闯一闯。","next":"c_spar"},
			{"t":"先生为何总在剪灯芯？","next":"c_lamp"},
			{"t":"晚辈告退。","next":"c_bye"}]},
	"c_rule":{"s":"chenmochi","t":"杂役扫地，记名跑腿，外门练拳，内门读经，亲传才准摸剑谱。每季考校一次，考不过的，退回原阶。","next":"c_hub"},
	"c_sword":{"s":"chenmochi","t":"剑不是这么用的。（并起两指虚虚一划）你看的是剑尖，我看的是对方的肩。回去站桩——什么时候脚底生了根，再来听这一句。","next":"c_hub"},
	"c_spar":{"s":"chenmochi","t":"去。石坪上赢一场，再来同我说话。输了就再练。","next":"c_hub"},
	"c_lamp":{"s":"chenmochi","t":"灯芯烧焦了要剪，人的火气也一样。（把铜剪递给你看）一天剪三回，心就静三回。","next":"c_hub"},
	"c_bye":{"s":"chenmochi","t":"去吧。门带上。","next":""},

	# ---------------- 沈青禾 ----------------
	"s_meet":{"s":"shenqinghe","t":"（抱着一摞晒好的药草从廊下走来，看见你先笑了）新面孔？是来拜师的，还是走错门的？","fx":{"flag":"met_shenqinghe"},
		"choices":[
			{"t":"来拜师的，想进听雨楼。","fx":{"aff":{"shenqinghe":4}},"next":"s_join"},
			{"t":"只是路过，看看。","next":"s_pass"},
			{"t":"师姐手上这些是药材？","next":"s_herb"}]},
	"s_join":{"s":"shenqinghe","t":"那敢情好，楼里正缺肯下苦功的人。（把药草往石阶上一放）不过我先提醒你：陈长老考人，不看你说了什么，看你的手。","next":"s_hub"},
	"s_pass":{"s":"shenqinghe","t":"看吧看吧，不收钱。（笑着侧身让开路）看完了要是想留下，去东厢找陈长老。","next":"s_hub"},
	"s_herb":{"s":"shenqinghe","t":"认得几味。这是止血的金疮草，那是安神的野菊花。后山采药的地方不多，溪畔那片坡地常有人去。哎——你身上带伤药了吗？","choices":[
			{"t":"带了。","next":"s_hub"},
			{"t":"没带。","next":"s_nomed"}]},
	"s_nomed":{"s":"shenqinghe","t":"那可得小心。这样吧，楼里正缺一批止血散——你若有金疮药，匀我一包，我替你在库房记一笔。","next":"s_hub"},
	"s_hub":{"s":"shenqinghe","t":"（把袖子挽了挽）说吧，想聊什么？","choices":[
			{"t":"师姐是长老亲传？","next":"s_rank"},
			{"t":"楼里最近可有什么差事？","next":"s_quest"},
			{"t":"顾师兄好像不好相与。","next":"s_gu"},
			{"t":"不打扰师姐了。","next":"s_bye"}]},
	"s_rank":{"s":"shenqinghe","t":"陈长老座下亲传，就我一个。听着风光，其实就是替他抄书、晒药、挨骂。他骂人不带脏字，比骂还难受。","next":"s_hub"},
	"s_quest":{"s":"shenqinghe","t":"差事有两桩：一是去石坪赢一场切磋，二是替我凑一包金疮药做止血散。做完回来找我或陈长老，我让库房记你一笔贡献。","next":"s_hub"},
	"s_gu":{"s":"shenqinghe","t":"长风师兄？他嘴是毒了点。上回外门有人被镇上的泼皮欺负，是他半夜翻墙出去，把人家的摊子给掀了。第二天还装没事人。","next":"s_hub"},
	"s_bye":{"s":"shenqinghe","t":"去吧去吧，地上滑，当心些。","next":""},

	# ---------------- 顾长风 ----------------
	"g_meet":{"s":"guchangfeng","t":"（抱着剑靠在门柱上，上下打量你）生人。谁放进来的？","fx":{"flag":"met_guchangfeng"},
		"choices":[
			{"t":"来拜师。师兄好。","fx":{"aff":{"guchangfeng":2}},"next":"g_polite"},
			{"t":"这听雨楼又不是衙门，进来还得你点头？","fx":{"aff":{"guchangfeng":-2}},"next":"g_snappy"},
			{"t":"我是来找人比划的。","req":{"attr":{"str":10}},"fx":{"aff":{"guchangfeng":5}},"next":"g_spar"}]},
	"g_polite":{"s":"guchangfeng","t":"哦。（把剑换了个手抱）听雨楼的剑不是给一时兴起的人练的。三个月学不会握剑，就别在这儿丢人。","next":"g_hub"},
	"g_snappy":{"s":"guchangfeng","t":"（直起身，眯了眯眼）嘴挺利。嘴上利索的人，多半手上不利索。","next":"g_hub"},
	"g_spar":{"s":"guchangfeng","t":"（终于正眼看你，嘴角挑了挑）有点意思。石坪上见。赢了，我请你喝茶；输了，给我扫一个月院子。","next":"g_hub"},
	"g_hub":{"s":"guchangfeng","t":"（拿剑鞘敲了敲门框）还有什么话？","choices":[
			{"t":"师兄也是大长老的亲传？","next":"g_rank"},
			{"t":"师兄的剑，练了多久？","next":"g_sword"},
			{"t":"改日再领教师兄高招。","next":"g_bye"}]},
	"g_rank":{"s":"guchangfeng","t":"大长老只收了我一个亲传。（下巴微抬）不是谁都能站在他老人家身后的。","next":"g_hub"},
	"g_sword":{"s":"guchangfeng","t":"十年。从六岁握着木剑起。……不过陈长老说，我还没学会「收」。","next":"g_hub"},
	"g_bye":{"s":"guchangfeng","t":"嗯。走路看着点，别踩了院里的药圃。","next":""},

	# ---------------- 柳三娘 ----------------
	"w_meet":{"s":"liusanniang","t":"（一掌拍在石锁上，石锁纹丝不动，她回头一笑）小娃娃，站那么远做什么？怕我吃了你？","fx":{"flag":"met_liusanniang"},
		"choices":[
			{"t":"前辈好掌力。","next":"w_palm"},
			{"t":"晚辈是来求教的。","fx":{"aff":{"liusanniang":3}},"next":"w_teach"},
			{"t":"打扰了，这就走。","next":"w_bye"}]},
	"w_palm":{"s":"liusanniang","t":"这算什么，当年我在汴京码头，一掌劈开过两麻袋黄豆。（笑得眼角起了纹）手上有把式的，走到哪儿都饿不着。","next":"w_hub"},
	"w_teach":{"s":"liusanniang","t":"求教？先蹲个马步我瞧瞧。（绕着你走了一圈）嗯——下盘还稳，就是气浮。每天早起扎一炷香，比多吃两副药管用。","choices":[
			{"t":"谨记前辈教诲。","fx":{"stat":{"root":1}},"next":"w_teach2"},
			{"t":"多谢前辈，先记下了。","next":"w_hub"}]},
	"w_teach2":{"s":"liusanniang","t":"嗯。根骨这东西，三分天定，七分站出来的。（摆摆手）去去去，别耽误我举石锁。","next":"w_hub"},
	"w_hub":{"s":"liusanniang","t":"（把石锁往地上一放，咚的一声）还有事？","choices":[
			{"t":"前辈跟阿牛熟吗？","next":"w_aniu"},
			{"t":"想再讨教两句桩功。","next":"w_teach"},
			{"t":"晚辈告辞。","next":"w_bye"}]},
	"w_aniu":{"s":"liusanniang","t":"阿牛？那孩子脚上的伤，还是上回我给他上的药。他娘卧病在床，工钱又被扣着，换谁不窝火。你要真帮他把这口气顺过来，回头到我这儿来，我教你一手「卸力」的巧劲。","next":"w_hub"},
	"w_bye":{"s":"liusanniang","t":"去吧。走路带风，别弓腰。","next":""},

	# ---------------- 周小舟 ----------------
	"z_meet":{"s":"zhouxiaozhou","t":"（正蹲在渡口补网，抬头看见你，拍了拍手上的鳞片）是你啊。镇上转了一圈，觉得这渡口怎么样？","fx":{"flag":"met_zhouxiaozhou"},
		"choices":[
			{"t":"景好，水也静。","next":"z_scene"},
			{"t":"听说你那天晚上在桥下拉纤？","fx":{"aff":{"zhouxiaozhou":4}},"next":"z_ship"},
			{"t":"你为什么肯帮我？","next":"z_why"}]},
	"z_scene":{"s":"zhouxiaozhou","t":"静？（哈了一声，往江心努嘴）那夜就在那片水底下，沉了一整船的赈粮。你要是有空，留个心眼。","next":"z_hub"},
	"z_ship":{"s":"zhouxiaozhou","t":"（手上的活停了）你连这个都听说了。那夜我确实在桥下拉纤——拉的是条不该在那儿的船。你想查，我陪你。","next":"z_hub"},
	"z_why":{"s":"zhouxiaozhou","t":"这镇子不大，谁家有难，大家都是看在眼里的。（低头把网结打好）你肯问一句，我肯多说一句。就这样。","next":"z_hub"},
	"z_hub":{"s":"zhouxiaozhou","t":"（把补好的网往肩上一搭）要问什么就问。","choices":[
			{"t":"说说沉船那夜的事。","next":"z_ship2"},
			{"t":"一起走一程？","next":"z_join"},
			{"t":"改天再聊。","next":"z_bye"}]},
	"z_ship2":{"s":"zhouxiaozhou","t":"雨大，浪不急。船是被两舷的缆绳拽进去的——不是风刮的。我在桥下看得真真的。这话别对江六说。","next":"z_hub"},
	"z_join":{"s":"zhouxiaozhou","t":"行啊。你往哪儿去，我就往哪儿去。（笑了笑）不过先说好，遇上打架，我先替你看侧翼，不抢你的头功。","next":"z_hub"},
	"z_bye":{"s":"zhouxiaozhou","t":"慢走。渡口风大，记着添件衣服。","next":""},

	# ---------------- 阿牛 ----------------
	"n_meet":{"s":"aniu","t":"（阿牛缩在渡口货箱边上，裤脚还沾着泥）……你是来讨工钱的？我没有。要骂就骂吧。","fx":{"flag":"met_aniu"},
		"choices":[
			{"t":"冯掌柜的酸梅汤，是留给仗义人喝的，不是留给醉鬼的。","req":{"flag":"aniu_hint"},"fx":{"flag":"drunk_persuaded","aff":{"aniu":15}},"next":"n_convince"},
			{"t":"出什么事了？","next":"n_what"},
			{"t":"冯掌柜说你赊了三壶酒、半坛酸梅汤。","next":"n_debt"},
			{"t":"改天再聊。","next":""}]},
	"n_what":{"s":"aniu","t":"那夜沉船，我帮着抬人……工钱没了，巡河的还说我偷粮。我不敢多说，说了谁信一个扛包的？","choices":[
			{"t":"我信。把你知道的告诉我。","fx":{"aff":{"aniu":4}},"next":"n_hub"},
			{"t":"（先不逼他）","next":""}]},
	"n_debt":{"s":"aniu","t":"我没赖账！……只是这月我娘病着，工钱又被扣了，心里堵得慌，才去灌了两口。（他低下头）冯掌柜的酸梅汤，我是赊的。","choices":[
			{"t":"（先去小六那儿问问，阿牛到底在愁什么）","next":""}]},
	"n_convince":{"s":"aniu","t":"（他愣了半晌，眼圈有点红）……这话是冯掌柜让你带来的？还是小六那小子多嘴？……（把裤脚的泥一拍，站起来）行，我明天就回码头。这一趟，谢了。","next":"n_convince2"},
	"n_convince2":{"s":"aniu","t":"对了，那夜巡河司还带走了一个人，说是『押去泗州问话』。我总觉得，沉船的事没完。","next":""},
	"n_hub":{"s":"aniu","t":"（他搓着手，腰杆比刚才直了些）……你还想问啥？","choices":[
			{"t":"那夜你在桥下看见了什么？","next":"n_saw"},
			{"t":"苦水先咽回去，改日再聊。","next":""}]},
	"n_saw":{"s":"aniu","t":"雨大。我只看见一条小船靠过来，船帮上刷着两道白漆。他们让我抬袋子，说抬完给钱。后来……后来河滩上就多了个人。","choices":[
			{"t":"两道白漆……我记下了。","fx":{"aff":{"aniu":4}},"next":""}]},
}

const QUESTS = [
	{"id":"q_paotui","name":"跑腿传话","giver":"xiaoliu","desc":"小六今早答应替老冯带句话，可一天的挑水还没完。他托你顺路去茶肆一趟，见着冯掌柜把话带到。","goal":"到茶肆给老冯捎口信，再回渡口找小六交差","reward":"钱文 +8　·　小六好感 +8　·　师门贡献 +2","cond":{"flag":"word_delivered"},"fx":{"coin":8,"aff":{"xiaoliu":8},"contrib":2}},
	{"id":"q_tangshui","name":"一碗酸梅汤","giver":"laofeng","desc":"码头脚夫阿牛赊了老冯三壶酒、半坛酸梅汤，一连七天躲着不见人。老冯不是心疼那几个钱，是怕这小子钻了牛角尖。","goal":"劝阿牛回码头：去渡口找小六问出阿牛的心事。若阿牛被押，去巡检司或泗州牢房探视","reward":"钱文 +20　·　老冯好感 +10　·　师门贡献 +3","cond":{"flag":"drunk_persuaded"},"fx":{"coin":20,"aff":{"laofeng":10},"contrib":3}},
	{"id":"q_yao","name":"止血散","giver":"shenqinghe","desc":"后山采药的人多，跌打损伤也多。沈青禾想把楼里的止血散备齐，还差一包金疮药。","goal":"带 1 包金疮药交给沈青禾（茶肆可买）","reward":"钱文 +15　·　沈青禾好感 +10　·　养气散 ×1　·　师门贡献 +4","cond":{"item":0},"need_item":0,"fx":{"coin":15,"aff":{"shenqinghe":10},"item":{"1":1},"contrib":4}},
	{"id":"q_shijian","name":"石坪试剑","giver":"chenmochi","desc":"陈长老说，剑不认嘴。想让他多看你一眼，先去石坪赢下一场切磋。先在听雨楼拜师，再点「到石坪切磋」。","goal":"在听雨楼石坪的切磋中赢下一场","reward":"悟性 +1　·　陈墨池好感 +10　·　师门贡献 +15","cond":{"flag":"spar_won"},"fx":{"aff":{"chenmochi":10},"contrib":15,"stat":{"wit":1}}},
]

const FLAG_HINTS = {"met_feng":"见过冯掌柜","drunk_persuaded":"劝通阿牛","spar_won":"石坪赢过一场"}

static func index_of(id: String) -> int:
	for i in NPCS.size():
		if NPCS[i].id == id: return i
	return 0

static func npc(id: String) -> Dictionary:
	return NPCS[index_of(id)]

static func name_of(id: String) -> String:
	return NPCS[index_of(id)].name

static func first_node(id: String, state: Dictionary) -> String:
	var n: Dictionary = NPCS[index_of(id)]
	var fl: String = str(NODES[str(n.meet)].get("fx", {}).get("flag", "met_" + id))
	if int(state.get("lf_" + fl, 0)) == 1:
		return str(n.again)
	return str(n.meet)

static func quest(id: String) -> Dictionary:
	for q in QUESTS:
		if q.id == id: return q
	return QUESTS[0]