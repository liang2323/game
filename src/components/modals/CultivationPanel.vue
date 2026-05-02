<template>
  <div class="room-container">
    <!-- 标题栏 + 关闭按钮 -->
    <div class="room-header">
      <h2 class="room-title">🧘 打坐室</h2>
      <button class="close-btn" @click="$emit('close')">×</button>
    </div>

    <p class="room-desc">打坐修炼，提升内力和悟性。</p>

    <!-- 当前状态 -->
    <div class="status-panel">
      <div class="stat-item"><span>💧 内力</span><span>{{ store.player.mp }}/{{ store.player.maxMp }}</span></div>
      <div class="stat-item"><span>⚡ 精力</span><span>{{ store.player.energy }}/{{ store.player.maxEnergy }}</span></div>
      <div class="stat-item"><span>📅 天数</span><span>{{ store.player.day }}</span></div>
    </div>

    <!-- 修炼选项 -->
    <div class="options-grid">
      <div class="option-card" @click="cultivate('recover')">
        <h3>💧 恢复内力</h3>
        <p>打坐一天，恢复大量内力和精力</p>
        <div class="effect">内力 +30% | 精力 +15</div>
        <button class="action-btn">开始打坐 (1 天)</button>
      </div>

      <div class="option-card" @click="cultivate('improve_wisdom')">
        <h3>📚 提升悟性</h3>
        <p>打坐三天，小幅度提升悟性</p>
        <div class="effect">悟性 +1~2 (有上限)</div>
        <button class="action-btn">开始打坐 (3 天)</button>
      </div>

      <div class="option-card" @click="cultivate('meditate')">
        <h3>🧘 深度冥想</h3>
        <p>打坐七天，全面提升</p>
        <div class="effect">内力全满 | 悟性 +2~3 | 精力 +30</div>
        <button class="action-btn">开始冥想 (7 天)</button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { useGameStore } from '@/stores/gameStore'

const emit = defineEmits(['close'])
const store = useGameStore()

const cultivate = (type) => {
  if (type === 'recover') {
    const mpGain = Math.floor(store.player.maxMp * 0.3) + 10
    store.player.mp = Math.min(store.player.maxMp, store.player.mp + mpGain)
    store.player.energy = Math.min(store.player.maxEnergy, store.player.energy + 15)
    store.player.day++
    store.addLog(`打坐一天，内力恢复${mpGain}，精力 +15`, 'gain')
  } else if (type === 'improve_wisdom') {
    if (store.player.energy < 30) return store.addLog('精力不足！', 'combat')
    const gain = Math.floor(Math.random() * 2) + 1
    const cap = store.player.caps?.wisdom || 100
    if (store.player.wisdom < cap) {
      store.player.wisdom = Math.min(cap, store.player.wisdom + gain)
      store.addLog(`打坐三天，悟性提升${gain}点`, 'gain')
    } else {
      store.addLog('悟性已达上限', 'info')
    }
    store.player.day += 3
    store.player.energy -= 30
  } else if (type === 'meditate') {
    if (store.player.energy < 70) return store.addLog('精力不足！', 'combat')
    store.player.mp = store.player.maxMp
    const gain = Math.floor(Math.random() * 2) + 2
    const cap = store.player.caps?.wisdom || 100
    if (store.player.wisdom < cap) store.player.wisdom = Math.min(cap, store.player.wisdom + gain)
    store.player.energy = Math.min(store.player.maxEnergy, store.player.energy + 30)
    store.addLog(`深度冥想七天，内力全满，悟性 +${gain}`, 'gain')
    store.player.day += 7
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
.status-panel { display: flex; gap: 20px; background: rgba(0,0,0,0.3); padding: 15px; border-radius: 8px; margin-bottom: 20px; }
.stat-item { display: flex; flex-direction: column; align-items: center; gap: 5px; }
.stat-item span:first-child { color: #888; font-size: 0.9rem; }
.stat-item span:last-child { color: #22d3ee; font-weight: bold; }
.options-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 15px; }
.option-card { background: #1a1a2e; border: 2px solid #444; padding: 15px; border-radius: 10px; cursor: pointer; transition: 0.3s; }
.option-card:hover { border-color: #22d3ee; transform: translateY(-3px); }
.option-card h3 { color: #22d3ee; margin-bottom: 5px; }
.option-card p { color: #888; font-size: 0.9rem; margin-bottom: 10px; }
.effect { background: rgba(0,0,0,0.3); padding: 8px; border-radius: 4px; color: #22c55e; font-size: 0.9rem; margin-bottom: 10px; }
.action-btn { width: 100%; padding: 8px; background: #0891b2; border: none; border-radius: 6px; color: #fff; cursor: pointer; }
</style>