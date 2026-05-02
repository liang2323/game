export const disciples = [
    {
        id: 'outer_1',
        name: '外门弟子甲',
        level: 2,
        stats: { hp: 120, attack: 12, defense: 5 },
        expReward: 15,
        moneyReward: 5
    },
    {
        id: 'inner_1',
        name: '内门弟子丙',
        level: 5,
        stats: { hp: 200, attack: 22, defense: 10 },
        expReward: 50,
        moneyReward: 15
    }
]

export const martialArts = [
    {
        id: 'fist_basic',
        name: '长拳',
        type: 'fist',
        maxLevel: 10,
        expRequired: [0, 100, 300, 600, 1000, 1500, 2200, 3100, 4200, 5500]
    },
    {
        id: 'sword_basic',
        name: '基础剑法',
        type: 'sword',
        maxLevel: 10,
        expRequired: [0, 150, 400, 800, 1300, 2000, 2900, 4000, 5400, 7200]
    }
]