<template>
  <div class="modal-inventory">
    <!-- 标题栏 + 关闭按钮 -->
    <div class="room-header">
      <h2 class="room-title">🎒 背包</h2>
      <button class="close-btn" @click="$emit('close')">×</button>
    </div>

    <!-- 背包物品 -->
    <div v-if="store.player.inventory.length > 0" class="inventory-grid">
      <div v-for="(item, index) in store.player.inventory" :key="index" class="item-card">
        <div class="item-header">
          <span class="item-icon">{{ getItemIcon(item.type) }}</span>
          <span class="item-name">{{ item.name }}</span>
        </div>
        <div class="item-quantity">数量：x{{ item.quantity }}</div>
        <div v-if="item.effect" class="item-effect">
          {{ getItemEffectText(item.effect) }}
        </div>
      </div>
    </div>

    <!-- 空背包提示 -->
    <div v-else class="empty-inventory">
      <p>📦 背包是空的</p>
      <p style="color: #666; font-size: 0.9rem;">去大地图采集或购买物品吧</p>
    </div>
  </div>
</template>

<script setup>
import { useGameStore } from '@/stores/gameStore'

const emit = defineEmits(['close'])
const store = useGameStore()

const getItemIcon = (type) => {
  const icons = {
    pill: '💊',
    weapon: '⚔️',
    armor: '🛡️',
    helmet: '🪖',
    herb: '🌿',
    material: '📦'
  }
  return icons[type] || '📦'
}

const getItemEffectText = (effect) => {
  const texts = []
  if (effect.hp) texts.push(`气血+${effect.hp}`)
  if (effect.mp) texts.push(`内力+${effect.mp}`)
  if (effect.maxHp) texts.push(`气血上限+${effect.maxHp}`)
  if (effect.maxMp) texts.push(`内力上限+${effect.maxMp}`)
  if (effect.attack) texts.push(`攻击+${effect.attack}`)
  if (effect.defense) texts.push(`防御+${effect.defense}`)
  return texts.join(' | ')
}
</script>

<style scoped>
.modal-inventory { padding: 20px; color: #e5e5e5; }
.room-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; border-bottom: 1px solid #333; padding-bottom: 10px; }
.room-title { font-size: 1.8rem; color: #fbbf24; margin: 0; }
.close-btn { background: none; border: none; color: #888; font-size: 28px; cursor: pointer; }
.close-btn:hover { color: #d4af37; }
.inventory-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(180px, 1fr)); gap: 12px; }
.item-card { background: linear-gradient(135deg, #1a1a2e, #0f0f1a); border: 2px solid #444; border-radius: 10px; padding: 12px; }
.item-header { display: flex; align-items: center; gap: 8px; margin-bottom: 8px; }
.item-icon { font-size: 1.5rem; }
.item-name { font-weight: bold; color: #fbbf24; }
.item-quantity { color: #888; font-size: 0.9rem; margin-bottom: 5px; }
.item-effect { color: #22c55e; font-size: 0.85rem; }
.empty-inventory { text-align: center; padding: 40px 20px; }
.empty-inventory p { margin: 5px 0; }
</style>