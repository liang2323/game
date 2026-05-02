import { defineStore } from 'pinia'

export const useGameStore = defineStore('game', {
    state: () => ({
        player: {
            name: '张三',
            day: 1,
            level: 1,
            exp: 0,
            realm: '外劲',
            hp: 100, maxHp: 100,
            mp: 0, maxMp: 0,
            energy: 100, maxEnergy: 100,
            money: 50,
            strength: 10,
            constitution: 10,
            agility: 8,
            wisdom: 10,
            combatStats: { attack: 10, defense: 5, hit: 75, dodge: 10 },
            skills: [
                { id: 'fist_basic', name: '长拳', level: 1, exp: 0 },
                { id: 'sword_basic', name: '基础剑法', level: 1, exp: 0 }
            ],
            inventory: [],
            equipment: { weapon: null, armor: null, helmet: null },
            caps: { maxHp: 1000, maxMp: 500, wisdom: 100 }
        },
        logs: [{ text: '欢迎来到七玄门。', type: 'normal' }],
        tasks: {
            daily: [
                { id: 1, name: '采集草药', desc: '采集5株灵草', progress: 0, max: 5, reward: '10银两', completed: false },
                { id: 2, name: '修炼内功', desc: '打坐修炼1个时辰', progress: 0, max: 1, reward: '5修为', completed: false }
            ],
            main: [
                { id: 101, name: '入门试炼', desc: '通过七玄门入门考核', progress: 1, max: 1, reward: '入门弟子身份', completed: true },
                { id: 102, name: '初探江湖', desc: '前往扬州城打听消息', progress: 0, max: 1, reward: '解锁扬州城', completed: false }
            ],
            side: [
                { id: 201, name: '铁匠的请求', desc: '帮助铁匠收集10块铁矿石', progress: 0, max: 10, reward: '铁剑×1', completed: false }
            ]
        },
        currentTaskTab: 'daily',
        currentLocation: 'qixuanmen',
        currentScene: '大厅',
        modals: {
            profile: false,
            inventory: false,
            map: false,
            alchemy: false,
            forge: false,
            cultivation: false,
            training: false,
            bedroom: false,
            scene: false
        },
        inCombat: false
    }),

    actions: {
        switchTaskTab(tab) {
            this.currentTaskTab = tab
        },

        completeTask(category, taskId) {
            const task = this.tasks[category].find(t => t.id === taskId)
            if (task && task.completed) {
                this.addLog(`领取任务"${task.name}"奖励：${task.reward}`, 'gain')
                task.completed = false
                task.progress = 0
            }
        },

        addLog(msg, type = 'normal') {
            this.logs.push({ text: msg, type })
            if (this.logs.length > 50) this.logs.shift()
        },

        openModal(name) {
            this.modals[name] = true
        },

        closeModal(name) {
            this.modals[name] = false
        },

        nextDay() {
            this.player.day++
            this.player.energy = Math.min(this.player.maxEnergy, this.player.energy + 20)
            this.addLog(`第 ${this.player.day} 天开始了。`, 'info')
        },

        rest() {
            this.player.hp = this.player.maxHp
            this.player.mp = this.player.maxMp
            this.player.energy = this.player.maxEnergy
            this.player.day++
            this.addLog('休息了一天，状态全满。', 'gain')
        },

        changeLocation(locationId) {
            this.currentLocation = locationId
            this.addLog(`你来到了${this.getLocationName(locationId)}`, 'info')
        },

        changeScene(sceneName) {
            this.currentScene = sceneName
            this.addLog(`你进入了${sceneName}`, 'info')
        },

        getLocationName(locationId) {
            const names = {
                qixuanmen: '七玄门',
                yangzhou: '扬州城',
                jingcheng: '京城',
                suzhou: '苏州',
                ximen: '玉门关',
                nanhai: '南海群岛'
            }
            return names[locationId] || locationId
        },

        addItem(item) {
            const existing = this.player.inventory.find(i => i.id === item.id)
            if (existing) {
                existing.quantity += item.quantity || 1
            } else {
                this.player.inventory.push({ ...item, quantity: item.quantity || 1 })
            }
        },

        removeItem(id, qty = 1) {
            const idx = this.player.inventory.findIndex(i => i.id === id)
            if (idx !== -1) {
                if (this.player.inventory[idx].quantity > qty) {
                    this.player.inventory[idx].quantity -= qty
                } else {
                    this.player.inventory.splice(idx, 1)
                }
            }
        },

        equipItem(item) {
            const slot = item.type
            if (this.player.equipment[slot]) {
                this.unequipItem(slot)
            }
            this.player.equipment[slot] = item
            this.recalculateStats()
            this.addLog(`装备了${item.name}`, 'gain')
        },

        unequipItem(slot) {
            if (this.player.equipment[slot]) {
                this.player.equipment[slot] = null
                this.recalculateStats()
            }
        },

        recalculateStats() {
            const base = this.player.combatStats
            base.attack = Math.floor(this.player.strength * 1.5)
            base.defense = Math.floor(this.player.constitution * 1.2)
            base.hit = 75 + Math.floor(this.player.wisdom * 0.5)
            base.dodge = Math.floor(this.player.agility * 1.5)

            Object.values(this.player.equipment).forEach(item => {
                if (item && item.stats) {
                    Object.entries(item.stats).forEach(([stat, value]) => {
                        if (stat in base) {
                            base[stat] += value
                        } else if (stat === 'hp') {
                            this.player.maxHp += value
                        } else if (stat === 'mp') {
                            this.player.maxMp += value
                        }
                    })
                }
            })
        }
    }
})