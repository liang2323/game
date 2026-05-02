// 地图节点数据
export const mapNodes = [
    {
        id: 'qixuanmen',
        name: '七玄门',
        x: 600,
        y: 400,
        unlocked: true,
        icon: '🏯',
        description: '岚州第一帮派，分为内外两门',
        scenes: ['大厅', '演武堂', '炼丹房', '炼器房', '藏经阁', '寝室']
    },
    {
        id: 'yangzhou',
        name: '扬州城',
        x: 350,
        y: 250,
        unlocked: true,  // ✅ 已解锁
        icon: '🏙️',
        description: '繁华的商业城市，有很多商铺',
        scenes: ['市集', '客栈', '药铺', '武器店', '防具店']
    },
    {
        id: 'jingcheng',
        name: '京城',
        x: 750,
        y: 200,
        unlocked: true,  // ✅ 已解锁
        icon: '🏛️',
        description: '大周王朝的都城，权力和财富的中心',
        scenes: ['皇宫', '衙门', '书院', '酒楼', '当铺']
    },
    {
        id: 'suzhou',
        name: '苏州',
        x: 800,
        y: 450,
        unlocked: true,  // ✅ 已解锁
        icon: '🌸',
        description: '江南水乡，风景秀丽',
        scenes: ['园林', '丝绸坊', '茶馆', '码头', '绣庄']
    },
    {
        id: 'ximen',
        name: '玉门关',
        x: 250,
        y: 400,
        unlocked: true,  // ✅ 已解锁
        icon: '🚪',
        description: '西域门户，边关要塞',
        scenes: ['关隘', '军营', '商队', '酒肆', '马厩']
    },
    {
        id: 'nanhai',
        name: '南海群岛',
        x: 600,
        y: 650,
        unlocked: true,  // ✅ 已解锁
        icon: '🏝️',
        description: '海外仙岛，传说中有仙人居住',
        scenes: ['渔村', '港口', '仙洞', '珊瑚礁', '灯塔']
    }
]

// 地图连线
export const mapConnections = [
    { from: 'qixuanmen', to: 'yangzhou' },
    { from: 'qixuanmen', to: 'jingcheng' },
    { from: 'qixuanmen', to: 'suzhou' },
    { from: 'qixuanmen', to: 'ximen' },
    { from: 'qixuanmen', to: 'nanhai' },
    { from: 'yangzhou', to: 'jingcheng' },
    { from: 'yangzhou', to: 'suzhou' },
    { from: 'suzhou', to: 'nanhai' }
]