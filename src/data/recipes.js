export const alchemyRecipes = [
    {
        id: 'hp_small',
        name: '小还丹',
        type: 'heal',
        effect: { hp: 50 },
        materials: { '灵草': 2, '清水': 1 },
        time: 1,
        successRate: 0.9,
        description: '恢复 50 点气血'
    },
    {
        id: 'hp_medium',
        name: '大还丹',
        type: 'heal',
        effect: { hp: 120 },
        materials: { '灵草': 5, '灵芝': 2, '清水': 3 },
        time: 2,
        successRate: 0.8,
        description: '恢复 120 点气血'
    },
    {
        id: 'mp_small',
        name: '聚气丹',
        type: 'recover',
        effect: { mp: 30 },
        materials: { '灵草': 3, '灵石碎片': 1 },
        time: 1,
        successRate: 0.85,
        description: '恢复 30 点内力'
    },
    {
        id: 'hp_up',
        name: '气血丹',
        type: 'permanent',
        effect: { maxHp: 10 },
        materials: { '百年人参': 1, '灵芝': 2, '妖兽血': 1 },
        time: 3,
        successRate: 0.7,
        description: '永久提升 10 点气血上限'
    },
    {
        id: 'mp_up',
        name: '内力丹',
        type: 'permanent',
        effect: { maxMp: 8 },
        materials: { '聚灵草': 1, '灵石': 2 },
        time: 3,
        successRate: 0.65,
        description: '永久提升 8 点内力上限'
    }
]

export const materialsList = [
    { id: '灵草', name: '灵草', price: 10 },
    { id: '清水', name: '清水', price: 1 },
    { id: '灵芝', name: '灵芝', price: 30 },
    { id: '百年人参', name: '百年人参', price: 200 },
    { id: '妖兽血', name: '妖兽血', price: 50 },
    { id: '聚灵草', name: '聚灵草', price: 150 },
    { id: '灵石', name: '灵石', price: 100 },
    { id: '灵石碎片', name: '灵石碎片', price: 50 }
]