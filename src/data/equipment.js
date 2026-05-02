export const equipmentRecipes = [
    {
        id: 'iron_sword',
        name: '铁剑',
        type: 'weapon',
        stats: { attack: 10 },
        materials: { '铁矿石': 5, '木炭': 3 },
        time: 2,
        successRate: 0.9,
        level: 1
    },
    {
        id: 'steel_blade',
        name: '钢刀',
        type: 'weapon',
        stats: { attack: 18, hit: 2 },
        materials: { '精铁': 8, '银线草': 2, '木炭': 5 },
        time: 3,
        successRate: 0.8,
        level: 3
    },
    {
        id: 'cloth_armor',
        name: '布衣',
        type: 'armor',
        stats: { defense: 5 },
        materials: { '布料': 5, '线': 2 },
        time: 2,
        successRate: 0.9,
        level: 1
    },
    {
        id: 'iron_helmet',
        name: '铁盔',
        type: 'helmet',
        stats: { defense: 8, hit: 1 },
        materials: { '铁矿石': 6, '精铁': 2, '木炭': 4 },
        time: 3,
        successRate: 0.75,
        level: 4
    }
]

export const forgeMaterials = [
    { id: '铁矿石', name: '铁矿石', price: 15 },
    { id: '木炭', name: '木炭', price: 5 },
    { id: '精铁', name: '精铁', price: 50 },
    { id: '银线草', name: '银线草', price: 30 },
    { id: '布料', name: '布料', price: 10 },
    { id: '线', name: '线', price: 3 }
]