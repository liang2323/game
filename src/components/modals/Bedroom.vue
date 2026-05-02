<template>
  <div class="room-container">
    <!-- 标题栏 + 关闭按钮 -->
    <div class="room-header">
      <h2 class="room-title">🛏️ 寝室</h2>
      <button class="close-btn" @click="$emit('close')">×</button>
    </div>

    <p class="room-desc">休息睡觉，恢复状态。</p>

    <!-- 当前状态 -->
    <div class="status-bar">
      <span>❤️ {{ store.player.hp }}/{{ store.player.maxHp }}</span>
      <span>💧 {{ store.player.mp }}/{{ store.player.maxMp }}</span>
      <span>⚡ {{ store.player.energy }}/{{ store.player.maxEnergy }}</span>
    </div>

    <!-- 床铺选择 -->
    <div class="beds-grid">
      <div class="bed-card" @click="sleep('normal')">
        <h3>🛏️ 普通床铺</h3>
        <p>免费恢复基础属性</p>
        <div class="effect">气血/内力/精力全满</div>
        <button class="btn">睡觉 (1 天)</button>
      </div>

      <div class="bed-card premium" @click="sleep('premium')">
        <h3>🛋️ 灵床</h3>
        <p>消耗 10 银两</p>
        <div class="effect">全满 + 气血/内力上限 +10</div>
        <button class="btn">睡灵床 (1 天)</button>
      </div>

      <div class="bed-card luxury" @click="sleep('luxury')">
        <h3>👑 豪华床</h3>
        <p>消耗 50 银两</p>
        <div class="effect">全满 + 上限 +20 + 修为 +5</div>
        <button class="btn">睡豪华床 (1 天)</button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { useGameStore } from '@/stores/gameStore'

const emit = defineEmits(['close'])
const store = useGameStore()

const sleep = (type) => {
  if (type === 'normal') {
    store.player.hp = store.player.maxHp
    store.player.mp = store.player.maxMp
    store.player.energy = store.player.maxEnergy
    store.player.day++
    store.addLog('睡了一觉，状态全满。', 'gain')
  } else if (type === 'premium') {
    if (store.player.money < 10) return store.addLog('银两不足！', 'combat')
    store.player.money -= 10
    store.player.hp = store.player.maxHp
    store.player.mp = store.player.maxMp
    store.player.energy = store.player.maxEnergy
    store.player.maxHp += 10
    store.player.maxMp += 10
    store.player.day++
    store.addLog('睡了灵床，上限提升，状态全满。', 'gain')
  } else if (type === 'luxury') {
    if (store.player.money < 50) return store.addLog('银两不足！', 'combat')
    store.player.money -= 50
    store.player.hp = store.player.maxHp
    store.player.mp = store.player.maxMp
    store.player.energy = store.player.maxEnergy
    store.player.maxHp += 20
    store.player.maxMp += 20
    store.player.exp += 5
    store.player.day++
    store.addLog('睡了豪华床，大幅提升！', 'gain')
  }
}
</script>

<style scoped>
.room-container { padding: 20px; color: #e5e5e5; }
.room-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 10px; border-bottom: 1px solid #333; padding-bottom: 10px; }
.room-title { font-size: 1.8rem; color: #fbbf24; margin: 0; }
.close-btn { background: none; border: none; color: #888; font-size: 28px; cursor: pointer; transition: 0.2s; }
.close-btn:hover { color: #d4af37; }
.room-desc { color: #888; margin-bottom: 20px; }
.status-bar { display: flex; gap: 20px; background: rgba(0,0,0,0.3); padding: 10px; border-radius: 6px; margin-bottom: 20px; justify-content: center; }
.status-bar span { color: #f87171; font-weight: bold; }
.beds-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 15px; }
.bed-card { background: #1a1a2e; padding: 15px; border-radius: 10px; border: 2px solid #444; cursor: pointer; text-align: center; transition: 0.3s; }
.bed-card:hover { transform: translateY(-3px); border-color: #fbbf24; }
.bed-card.premium:hover { border-color: #3b82f6; }
.bed-card h3 { margin-bottom: 5px; }
.bed-card p { color: #888; font-size: 0.9rem; margin-bottom: 10px; }
.effect { color: #22c55e; font-size: 0.9rem; margin-bottom: 10px; }
.btn { width: 100%; padding: 8px; background: #059669; border: none; border-radius: 6px; color: #fff; cursor: pointer; }
</style>