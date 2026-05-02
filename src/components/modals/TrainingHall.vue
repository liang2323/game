<template>
  <div class="room-container">
    <!-- 标题栏 + 关闭按钮 -->
    <div class="room-header">
      <h2 class="room-title">⚔️ 演武堂</h2>
      <button class="close-btn" @click="$emit('close')">×</button>
    </div>

    <!-- 模式选择 -->
    <div class="tabs">
      <button :class="{ active: mode === 'spar' }" @click="mode = 'spar'">🤼 弟子切磋</button>
      <button :class="{ active: mode === 'practice' }" @click="mode = 'practice'">🥋 自己习武</button>
    </div>

    <!-- 切磋模式 -->
    <div v-if="mode === 'spar'" class="list">
      <div v-for="d in disciples" :key="d.id" class="card">
        <div class="info">
          <span class="name">{{ d.name }}</span>
          <span class="level">LV.{{ d.level }}</span>
        </div>
        <div class="stats">❤️ {{ d.stats.hp }} ⚔️ {{ d.stats.attack }}</div>
        <div class="reward">🏆 {{ d.expReward }}修为 💰 {{ d.moneyReward }}银两</div>
        <button class="btn challenge" @click="challenge(d)">挑战 (消耗 10 精力)</button>
      </div>
    </div>

    <!-- 习武模式 -->
    <div v-else class="list">
      <div v-for="skill in store.player.skills" :key="skill.id" class="card">
        <div class="info">
          <span class="name">{{ skill.name }}</span>
          <span class="level">Lv.{{ skill.level }}</span>
        </div>
        <div class="progress">
          <div class="bar" :style="{ width: getProgress(skill) + '%' }"></div>
        </div>
        <div class="exp-text">{{ skill.exp }} / {{ getNextExp(skill) }} 经验</div>
        <button class="btn practice" @click="practice(skill)">练习 (消耗 15 精力)</button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useGameStore } from '@/stores/gameStore'
import { disciples, martialArts } from '@/data/disciples'

const emit = defineEmits(['close'])
const store = useGameStore()
const mode = ref('spar')

const getProgress = (skill) => {
  const art = martialArts.find(m => m.id === skill.id)
  if (!art) return 0
  const req = art.expRequired[skill.level] || 99999
  return Math.min(100, (skill.exp / req) * 100)
}

const getNextExp = (skill) => {
  const art = martialArts.find(m => m.id === skill.id)
  if (!art) return 0
  return art.expRequired[skill.level] || 99999
}

const challenge = (d) => {
  if (store.player.energy < 10) return store.addLog('精力不足！', 'combat')
  store.player.energy -= 10
  store.player.day++

  const win = Math.random() < (store.player.combatStats.attack / (d.stats.attack * 1.5))
  if (win) {
    store.player.exp += d.expReward
    store.player.money += d.moneyReward
    store.addLog(`击败${d.name}！修为 +${d.expReward}`, 'gain')
  } else {
    store.player.hp = Math.max(1, store.player.hp - d.stats.attack)
    store.addLog(`输给${d.name}，气血 -${d.stats.attack}`, 'combat')
  }
}

const practice = (skill) => {
  if (store.player.energy < 15) return store.addLog('精力不足！', 'combat')
  store.player.energy -= 15
  store.player.day++

  const gain = 20 + store.player.wisdom
  skill.exp += gain

  const art = martialArts.find(m => m.id === skill.id)
  const req = art.expRequired[skill.level] || 99999
  if (skill.exp >= req && skill.level < art.maxLevel) {
    skill.level++
    skill.exp = 0
    store.addLog(`${skill.name} 升级到 Lv.${skill.level}！`, 'gain')
  } else {
    store.addLog(`练习${skill.name}，经验 +${gain}`, 'gain')
  }
}
</script>

<style scoped>
.room-container { padding: 20px; color: #e5e5e5; }
.room-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 15px; border-bottom: 1px solid #333; padding-bottom: 10px; }
.room-title { font-size: 1.8rem; color: #fbbf24; margin: 0; }
.close-btn { background: none; border: none; color: #888; font-size: 28px; cursor: pointer; transition: 0.2s; }
.close-btn:hover { color: #d4af37; }
.tabs { display: flex; gap: 10px; margin-bottom: 20px; }
.tabs button { flex: 1; padding: 10px; background: #222; border: 2px solid #444; color: #888; cursor: pointer; border-radius: 6px; }
.tabs button.active { background: #7c3aed; border-color: #a78bfa; color: #fff; }
.list { display: grid; gap: 10px; }
.card { background: #1a1a2e; padding: 15px; border-radius: 8px; border: 1px solid #333; }
.info { display: flex; justify-content: space-between; margin-bottom: 8px; }
.name { font-weight: bold; color: #f97316; }
.level { color: #888; }
.stats { color: #aaa; font-size: 0.9rem; margin-bottom: 5px; }
.reward { color: #22c55e; font-size: 0.85rem; margin-bottom: 10px; }
.progress { height: 6px; background: #333; border-radius: 3px; margin-bottom: 5px; overflow: hidden; }
.bar { height: 100%; background: #8b5cf6; transition: width 0.3s; }
.exp-text { color: #888; font-size: 0.85rem; margin-bottom: 10px; text-align: center; }
.btn { width: 100%; padding: 8px; border: none; border-radius: 6px; color: #fff; cursor: pointer; }
.challenge { background: #dc2626; }
.practice { background: #7c3aed; }
</style>