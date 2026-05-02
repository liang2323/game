<template>
  <div class="room-container">
    <!-- 标题栏 + 关闭按钮 -->
    <div class="room-header">
      <h2 class="room-title">🔥 炼丹房</h2>
      <button class="close-btn" @click="$emit('close')">×</button>
    </div>

    <p class="room-desc">使用草药炼制丹药，辅助修炼。</p>

    <!-- 分类标签 -->
    <div class="category-tabs">
      <button :class="['tab-btn', { active: currentCategory === 'all' }]" @click="currentCategory = 'all'">全部</button>
      <button :class="['tab-btn', { active: currentCategory === 'heal' }]" @click="currentCategory = 'heal'">恢复气血</button>
      <button :class="['tab-btn', { active: currentCategory === 'recover' }]" @click="currentCategory = 'recover'">恢复内力</button>
      <button :class="['tab-btn', { active: currentCategory === 'permanent' }]" @click="currentCategory = 'permanent'">永久提升</button>
    </div>

    <!-- 材料列表 -->
    <div class="materials-section">
      <h3>📦 你的材料</h3>
      <div class="materials-list">
        <div v-for="item in playerMaterials" :key="item.id" class="material-tag">
          <span>{{ item.name }}</span><span class="count">x{{ item.quantity }}</span>
        </div>
        <div v-if="playerMaterials.length === 0" class="no-data">暂无材料，去大地图采集或购买吧</div>
      </div>
    </div>

    <!-- 丹药列表 -->
    <div class="pills-section">
      <h3>🧪 可炼制丹药</h3>
      <div class="pills-grid">
        <div v-for="pill in filteredPills" :key="pill.id" class="pill-card" :class="{ 'can-craft': canCraft(pill) }">
          <div class="pill-header">
            <div class="pill-info">
              <span class="pill-icon">{{ getPillIcon(pill.type) }}</span>
              <div>
                <div class="pill-name">{{ pill.name }}</div>
                <div class="pill-effect">{{ pill.description }}</div>
              </div>
            </div>
            <div class="pill-success" :class="{ low: pill.successRate < 0.6 }">{{ (pill.successRate * 100).toFixed(0) }}%</div>
          </div>

          <div class="pill-materials">
            <div v-for="(count, matId) in pill.materials" :key="matId" class="material-requirement" :class="{ enough: hasMaterial(matId, count) }">
              <span>{{ getMaterialName(matId) }}</span><span>{{ count }}</span>
            </div>
          </div>

          <div class="pill-footer">
            <span class="pill-time">⏱️ {{ pill.time }}天</span>
            <button class="craft-btn" @click="craftPill(pill)" :disabled="!canCraft(pill)">炼制</button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import { useGameStore } from '@/stores/gameStore'
import { alchemyRecipes, materialsList } from '@/data/recipes'

const emit = defineEmits(['close'])
const store = useGameStore()
const currentCategory = ref('all')

const playerMaterials = computed(() => store.player.inventory.filter(item => materialsList.some(m => m.id === item.id)))

const filteredPills = computed(() => {
  if (currentCategory.value === 'all') return alchemyRecipes
  return alchemyRecipes.filter(pill => pill.type === currentCategory.value)
})

const hasMaterial = (materialId, required) => {
  const item = store.player.inventory.find(i => i.id === materialId)
  return item && item.quantity >= required
}

const getMaterialName = (id) => materialsList.find(m => m.id === id)?.name || id

const getPillIcon = (type) => ({ heal: '❤️', recover: '💧', permanent: '⭐' }[type] || '💊')

const canCraft = (pill) => Object.entries(pill.materials).every(([matId, count]) => hasMaterial(matId, count))

const craftPill = (pill) => {
  if (!canCraft(pill)) return store.addLog('材料不足！', 'combat')

  Object.entries(pill.materials).forEach(([matId, count]) => store.removeItem(matId, count))

  const success = Math.random() < pill.successRate
  if (success) {
    store.addItem({ id: pill.id, name: pill.name, type: 'pill', effect: pill.effect, quantity: 1 })
    store.addLog(`炼制${pill.name}成功！`, 'gain')

    // 自动使用
    if (pill.effect.hp) {
      store.player.hp = Math.min(store.player.maxHp, store.player.hp + pill.effect.hp)
      store.addLog(`服用${pill.name}，恢复${pill.effect.hp}点气血`, 'gain')
    }
    if (pill.effect.mp) {
      store.player.mp = Math.min(store.player.maxMp, store.player.mp + pill.effect.mp)
      store.addLog(`服用${pill.name}，恢复${pill.effect.mp}点内力`, 'gain')
    }
    if (pill.effect.maxHp) {
      store.player.maxHp += pill.effect.maxHp
      store.addLog('气血上限永久 +10', 'gain')
    }
    if (pill.effect.maxMp) {
      store.player.maxMp += pill.effect.maxMp
      store.addLog('内力上限永久 +8', 'gain')
    }
  } else {
    store.addLog(`炼制${pill.name}失败...`, 'combat')
  }

  for (let i = 0; i < pill.time; i++) store.nextDay()
}
</script>

<style scoped>
.room-container { padding: 20px; color: #e5e5e5; }
.room-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 10px; border-bottom: 1px solid #333; padding-bottom: 10px; }
.room-title { font-size: 1.8rem; color: #fbbf24; margin: 0; }
.close-btn { background: none; border: none; color: #888; font-size: 28px; cursor: pointer; transition: 0.2s; }
.close-btn:hover { color: #d4af37; }
.room-desc { color: #888; margin-bottom: 20px; }
.category-tabs { display: flex; gap: 10px; margin-bottom: 20px; }
.tab-btn { padding: 8px 16px; background: #222; border: 2px solid #444; border-radius: 8px; color: #888; cursor: pointer; }
.tab-btn.active { background: #d97706; border-color: #fbbf24; color: #fff; }
.materials-section, .pills-section { margin-bottom: 20px; }
h3 { color: #d4af37; margin-bottom: 10px; }
.materials-list { display: flex; flex-wrap: wrap; gap: 8px; padding: 10px; background: rgba(0,0,0,0.3); border-radius: 8px; }
.material-tag { background: #1e3a5f; border: 1px solid #3b82f6; padding: 4px 8px; border-radius: 4px; font-size: 0.9rem; }
.count { color: #60a5fa; font-weight: bold; margin-left: 4px; }
.pills-grid { display: grid; gap: 15px; }
.pill-card { background: #1a1a2e; border: 2px solid #333; border-radius: 10px; padding: 15px; }
.pill-card.can-craft { border-color: #22c55e; }
.pill-header { display: flex; justify-content: space-between; margin-bottom: 10px; }
.pill-info { display: flex; gap: 10px; align-items: center; }
.pill-name { font-weight: bold; color: #fbbf24; }
.pill-success { background: rgba(34,197,94,0.2); color: #22c55e; padding: 4px 8px; border-radius: 4px; font-size: 0.8rem; }
.pill-success.low { background: rgba(239,68,68,0.2); color: #ef4444; }
.pill-materials { display: grid; grid-template-columns: repeat(auto-fill, minmax(120px, 1fr)); gap: 5px; margin-bottom: 10px; padding: 8px; background: rgba(0,0,0,0.2); border-radius: 6px; }
.material-requirement { display: flex; justify-content: space-between; font-size: 0.85rem; padding: 2px 6px; border-radius: 3px; }
.material-requirement.enough { background: rgba(34,197,94,0.1); }
.pill-footer { display: flex; justify-content: space-between; align-items: center; }
.craft-btn { padding: 6px 20px; background: #059669; border: none; border-radius: 6px; color: #fff; cursor: pointer; }
.craft-btn:disabled { background: #444; color: #888; cursor: not-allowed; }
.no-data { color: #666; text-align: center; width: 100%; }
</style>