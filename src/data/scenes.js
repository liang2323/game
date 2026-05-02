// 各城市的详细场景数据
export const cityScenes = {
    // 七玄门
    qixuanmen: {
        '大厅': {
            description: '七玄门的主殿，门派弟子聚集之地',
            actions: ['接取任务', '查看门派信息', '拜见掌门'],
            npcs: ['掌门', '长老', '执事弟子']
        },
        '演武堂': {
            description: '弟子们切磋武艺的地方',
            actions: ['切磋', '练习武学', '挑战师兄'],
            npcs: ['教习', '弟子']
        },
        '炼丹房': {
            description: '炼制丹药的场所',
            actions: ['炼丹', '购买药材', '学习丹道'],
            npcs: ['炼丹师']
        },
        '炼器房': {
            description: '打造兵器和防具的地方',
            actions: ['打造装备', '购买材料', '学习炼器'],
            npcs: ['炼器师']
        },
        '藏经阁': {
            description: '收藏门派武学典籍',
            actions: ['学习功法', '查阅典籍', '兑换秘籍'],
            npcs: ['藏书长老']
        },
        '寝室': {
            description: '弟子休息的地方',
            actions: ['休息', '修炼', '整理物品'],
            npcs: []
        }
    },

    // 扬州城
    yangzhou: {
        '广场': { description: '扬州城的中心广场' },
        '市集': {
            description: '热闹的集市，各种商品琳琅满目',
            actions: ['购买物品', '出售物品', '打听消息'],
            npcs: ['商贩', '路人', '乞丐']
        },
        '客栈': {
            description: '来往客商歇脚之地',
            actions: ['住宿', '打探消息', '接受委托'],
            npcs: ['掌柜', '小二', '江湖人士']
        },
        '药铺': {
            description: '售卖药材和丹药',
            actions: ['购买药材', '购买丹药', '出售草药'],
            npcs: ['药商']
        },
        '武器店': {
            description: '打造和售卖兵器',
            actions: ['购买武器', '打造武器', '修理武器'],
            npcs: ['铁匠']
        },
        '防具店': {
            description: '售卖护甲和头盔',
            actions: ['购买防具', '打造防具', '修理防具'],
            npcs: ['防具商']
        }
    },

    // 京城
    jingcheng: {
        '广场': { description: '京城的中心广场' },
        '皇宫': {
            description: '皇帝居住和处理朝政的地方',
            actions: ['觐见皇帝', '接受皇命', '领取俸禄'],
            npcs: ['皇帝', '太监', '侍卫']
        },
        '衙门': {
            description: '处理公务和案件',
            actions: ['接取官差', '举报罪犯', '领取赏金'],
            npcs: ['县令', '捕快']
        },
        '书院': {
            description: '读书人学习之地',
            actions: ['读书', '请教', '参加科举'],
            npcs: ['夫子', '学子']
        },
        '酒楼': {
            description: '达官贵人聚会之地',
            actions: ['饮酒', '打听消息', '结交权贵'],
            npcs: ['掌柜', '达官', '侠客']
        },
        '当铺': {
            description: '典当物品换取银两',
            actions: ['典当物品', '赎回物品', '估价'],
            npcs: ['朝奉']
        }
    },

    // 苏州
    suzhou: {
        '广场': { description: '苏州的中心广场' },
        '园林': {
            description: '江南园林，景色优美',
            actions: ['游览', '吟诗作对', '寻找灵感'],
            npcs: ['文人', '画师']
        },
        '丝绸坊': {
            description: '售卖丝绸和布料',
            actions: ['购买丝绸', '出售蚕丝', '定制衣物'],
            npcs: ['丝绸商']
        },
        '茶馆': {
            description: '品茶听书之地',
            actions: ['品茶', '听说书', '打听消息'],
            npcs: ['说书人', '茶客']
        },
        '码头': {
            description: '船只停靠和货物装卸',
            actions: ['乘船', '托运货物', '寻找水手'],
            npcs: ['船夫', '商人']
        },
        '绣庄': {
            description: '苏绣工艺品店',
            actions: ['购买绣品', '学习刺绣', '出售绣品'],
            npcs: ['绣娘']
        }
    },

    // 玉门关
    ximen: {
        '广场': { description: '玉门关的中心' },
        '关隘': {
            description: '边关要塞，守卫森严',
            actions: ['通关', '接受盘查', '领取关文'],
            npcs: ['守将', '士兵']
        },
        '军营': {
            description: '驻军营地',
            actions: ['参军', '接受军令', '领取军饷'],
            npcs: ['将军', '士兵']
        },
        '商队': {
            description: '往来西域的商队',
            actions: ['加入商队', '购买西域货', '出售货物'],
            npcs: ['商队首领', '驼夫']
        },
        '酒肆': {
            description: '边关酒肆，江湖人士聚集',
            actions: ['饮酒', '打听西域消息', '接受委托'],
            npcs: ['掌柜', '江湖人']
        },
        '马厩': {
            description: '售卖和饲养马匹',
            actions: ['购买马匹', '饲养马匹', '出售马匹'],
            npcs: ['马贩']
        }
    },

    // 南海群岛
    nanhai: {
        '广场': { description: '南海群岛的中心' },
        '渔村': {
            description: '海边小渔村',
            actions: ['购买海鲜', '出海捕鱼', '打听传闻'],
            npcs: ['渔民', '村长']
        },
        '港口': {
            description: '南海港口',
            actions: ['乘船出海', '购买船票', '雇佣水手'],
            npcs: ['船长', '水手']
        },
        '仙洞': {
            description: '传说中的仙人洞府',
            actions: ['探索', '寻找仙缘', '修炼'],
            npcs: ['隐士']
        },
        '珊瑚礁': {
            description: '海底珊瑚礁群',
            actions: ['潜水', '采集珊瑚', '寻找珍宝'],
            npcs: []
        },
        '灯塔': {
            description: '指引船只的灯塔',
            actions: ['登高望远', '观察海况', '寻找线索'],
            npcs: ['守塔人']
        }
    }
}