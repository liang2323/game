<template>
  <div class="room-container">
    <!-- 标题栏 + 关闭按钮 -->
    <div class="room-header">
      <h2 class="room-title">⚒️ 炼器房</h2>
      <button class="close-btn" @click="$emit('close')">✕</button>
    </div>

    <p class="room-desc">打造各种武器、防具、头盔。</p>

    <!-- 分类标签 -->
    <div class="category-tabs">
      <button :class="['tab-btn', { active: currentCategory === 'all' }]" @click="currentCategory = 'all'">全部</button>
      <button :class="['tab-btn', { active: currentCategory === 'weapon' }]" @click="currentCategory = 'weapon'">武器</button>
      <button :class="['tab-btn', { active: currentCategory === 'armor' }]" @click="currentCategory = 'armor'">防具</button>
      <button :class="['tab-btn', { active: currentCategory === 'helmet' }]" @click="currentCategory = 'helmet'">头盔</button>
    </div>

    <!-- 材料列表 -->
    <div class="materials-section">
      <h3>📦 你的材料</h3>
      <div class="materials-list">
        <div v-for="item in playerMaterials" :key="item.id" class="material-tag">
          <span>{{ item.name }}</span><span class="count">x{{ item.quantity }}</span>
        </div>
        <div v-if="playerMaterials.length === 0" class="no-data">暂无材料</div>
      </div>
    </div>

    <!-- 装备列表 -->
    <div class="equipment-section">
      <h3>🔨 可打造装备</h3>
      <div class="equipment-grid">
        <div v-for="equip in filteredEquipment" :key="equip.id" class="equipment-card" :class="{ 'can-craft': canCraft(equip) }">
          <div class="equip-header">
            <div class="equip-info">
              <span class="equip-icon">{{ getEquipIcon(equip.type) }}</span>
              <div>
                <div class="equip-name">{{ equip.name }}</div>
                <div class="equip-stats">
                  <span v-for="(value, stat) in equip.stats" :key="stat" class="stat-tag">
                    {{ getStatName(stat) }}+{{ value }}
                  </span>
                </div>
              </div>
            </div>
            <div class="equip-level">Lv.{{ equip.level }}</div>
          </div>

          <div class="equip-materials">
            <div v-for="(count, matId) in equip.materials" :key="matId" class="material-requirement" :class="{ enough: hasMaterial(matId, count) }">
              <span>{{ getMaterialName(matId) }}</span><span>{{ count }}</span>
            </div>
          </div>

          <div class="equip-footer">
            <span class="equip-time">⏱️ {{ equip.time }}天</span>
            <span class="equip-success" :class="{ low: equip.successRate < 0.6 }">{{ (equip.successRate * 100).toFixed(0) }}%</span>
            <button class="craft-btn" @click="forgeEquipment(equip)" :disabled="!canCraft(equip)">打造</button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import { useGameStore } from '@/stores/gameStore'
import { equipmentRecipes, forgeMaterials } from '@/data/equipment'

const emit = defineEmits(['close'])
const store = useGameStore()
const currentCategory = ref('all')

const playerMaterials = computed(() => store.player.inventory.filter(item => forgeMaterials.some(m => m.id === item.id)))

const filteredEquipment = computed(() => {
  if (currentCategory.value === 'all') return equipmentRecipes
  return equipmentRecipes.filter(e => e.type === currentCategory.value)
})

const hasMaterial = (materialId, required) => {
  const item = store.player.inventory.find(i => i.id === materialId)
  return item && item.quantity >= required
}

const getMaterialName = (id) => forgeMaterials.find(m => m.id === id)?.name || id

const getEquipIcon = (type) => ({ weapon: '⚔️', armor: '🛡️', helmet: '🪖' }[type] || '🔧')

const getStatName = (stat) => ({ attack: '攻', defense: '防', hit: '命中', dodge: '闪避', hp: '气血', mp: '内力' }[stat] || stat)

const canCraft = (equip) => Object.entries(equip.materials).every(([matId, count]) => hasMaterial(matId, count))

const forgeEquipment = (equip) => {
  if (!canCraft(equip)) return store.addLog('材料不足！', 'combat')

  Object.entries(equip.materials).forEach(([matId, count]) => store.removeItem(matId, count))

  const success = Math.random() < equip.successRate
  if (success) {
    const newEquip = { id: equip.id, name: equip.name, type: equip.type, stats: equip.stats, level: equip.level }
    store.addItem({ ...newEquip, quantity: 1 })
    store.addLog(`打造${equip.name}成功！`, 'gain')
    if (!store.player.equipment[equip.type]) store.equipItem(newEquip)
  } else {
    store.addLog(`打造${equip.name}失败...`, 'combat')
  }

  for (let i = 0; i < equip.time; i++) store.nextDay()
}
</script>

<style scoped>
.room-container { padding: 20px; color: #e5e5e5; }
.room-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 15px; border-bottom: 1px solid #333; padding-bottom: 10px; }
.room-title { font-size: 1.8rem; color: #fbbf24; margin: 0; }
.close-btn { background: none; border: none; color: #888; font-size: 28px; cursor: pointer; transition: 0.2s; }
.close-btn:hover { color: #d4af37; }
.room-desc { color: #888; margin-bottom: 20px; }
.category-tabs { display: flex; gap: 10px; margin-bottom: 20px; }
.tab-btn { padding: 8px 16px; background: #222; border: 2px solid #444; border-radius: 8px; color: #888; cursor: pointer; }
.tab-btn.active { background: #7c2d12; border-color: #f97316; color: #fff; }
.materials-section, .equipment-section { margin-bottom: 20px; }
h3 { color: #d4af37; margin-bottom: 10px; }
.materials-list { display: flex; flex-wrap: wrap; gap: 8px; padding: 10px; background: rgba(0,0,0,0.3); border-radius: 8px; }
.material-tag { background: #4a3b0f; border: 1px solid #fbbf24; padding: 4px 8px; border-radius: 4px; font-size: 0.9rem; }
.count { color: #fde68a; font-weight: bold; margin-left: 4px; }
.equipment-grid { display: grid; gap: 15px; }
.equipment-card { background: #1a1a2e; border: 2px solid #333; border-radius: 10px; padding: 15px; }
.equipment-card.can-craft { border-color: #22c55e; }
.equip-header { display: flex; justify-content: space-between; margin-bottom: 10px; }
.equip-info { display: flex; gap: 10px; align-items: center; }
.equip-name { font-weight: bold; color: #f97316; }
.equip-stats { display: flex; gap: 5px; flex-wrap: wrap; margin-top: 4px; }
.stat-tag { background: rgba(34,197,94,0.2); color: #22c55e; padding: 2px 6px; border-radius: 4px; font-size: 0.8rem; }
.equip-level { background: rgba(251,191,36,0.2); color: #fbbf24; padding: 4px 8px; border-radius: 4px; font-weight: bold; }
.equip-materials { display: grid; grid-template-columns: repeat(auto-fill, minmax(120px, 1fr)); gap: 5px; margin-bottom: 10px; padding: 8px; background: rgba(0,0,0,0.2); border-radius: 6px; }
.material-requirement { display: flex; justify-content: space-between; font-size: 0.85rem; padding: 2px 6px; border-radius: 3px; }
.material-requirement.enough { background: rgba(34,197,94,0.1); }
.equip-footer { display: flex; justify-content: space-between; align-items: center; }
.equip-time { color: #888; font-size: 0.9rem; }
.equip-success { background: rgba(34,197,94,0.2); color: #22c55e; padding: 4px 8px; border-radius: 4px; font-size: 0.8rem; }
.equip-success.low { background: rgba(239,68,68,0.2); color: #ef4444; }
.craft-btn { padding: 6px 20px; background: #7c2d12; border: none; border-radius: 6px; color: #fff; cursor: pointer; }
.craft-btn:disabled { background: #444; color: #888; cursor: not-allowed; }
.no-data { color: #666; text-align: center; width: 100%; }
</style>