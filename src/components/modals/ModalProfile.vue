<template>
  <div class="modal-profile">
    <!-- 标题栏 + 关闭按钮 -->
    <div class="room-header">
      <h2 class="room-title">📊 详细属性</h2>
      <button class="close-btn" @click="$emit('close')">×</button>
    </div>

    <!-- 基础属性 -->
    <div class="section">
      <h3>🎯 基础属性</h3>
      <div class="stats-grid">
        <div class="stat-item">
          <span class="stat-label">💪 力量</span>
          <span class="stat-value">{{ store.player.strength }}</span>
        </div>
        <div class="stat-item">
          <span class="stat-label">🛡️ 根骨</span>
          <span class="stat-value">{{ store.player.constitution }}</span>
        </div>
        <div class="stat-item">
          <span class="stat-label">⚡ 敏捷</span>
          <span class="stat-value">{{ store.player.agility }}</span>
        </div>
        <div class="stat-item">
          <span class="stat-label">📚 悟性</span>
          <span class="stat-value">{{ store.player.wisdom }}</span>
        </div>
      </div>
    </div>

    <!-- 战斗属性 -->
    <div class="section">
      <h3>⚔️ 战斗属性</h3>
      <div class="stats-grid">
        <div class="stat-item">
          <span class="stat-label">攻击</span>
          <span class="stat-value">{{ store.player.combatStats.attack }}</span>
        </div>
        <div class="stat-item">
          <span class="stat-label">防御</span>
          <span class="stat-value">{{ store.player.combatStats.defense }}</span>
        </div>
        <div class="stat-item">
          <span class="stat-label">命中</span>
          <span class="stat-value">{{ store.player.combatStats.hit }}</span>
        </div>
        <div class="stat-item">
          <span class="stat-label">闪避</span>
          <span class="stat-value">{{ store.player.combatStats.dodge }}</span>
        </div>
      </div>
    </div>

    <!-- 装备栏 -->
    <div class="section">
      <h3>🎒 装备</h3>
      <div class="equipment-grid">
        <div class="equip-slot">
          <span class="slot-label">武器</span>
          <span class="slot-value">{{ store.player.equipment.weapon?.name || '无' }}</span>
        </div>
        <div class="equip-slot">
          <span class="slot-label">防具</span>
          <span class="slot-value">{{ store.player.equipment.armor?.name || '无' }}</span>
        </div>
        <div class="equip-slot">
          <span class="slot-label">头盔</span>
          <span class="slot-value">{{ store.player.equipment.helmet?.name || '无' }}</span>
        </div>
      </div>
    </div>

    <!-- 技能列表 -->
    <div class="section">
      <h3>🥋 武学功法</h3>
      <div class="skills-list">
        <div v-for="skill in store.player.skills" :key="skill.id" class="skill-item">
          <span class="skill-name">{{ skill.name }}</span>
          <span class="skill-level">Lv.{{ skill.level }}</span>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { useGameStore } from '@/stores/gameStore'

const emit = defineEmits(['close'])
const store = useGameStore()
</script>

<style scoped>
.modal-profile { padding: 20px; color: #e5e5e5; }
.room-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; border-bottom: 1px solid #333; padding-bottom: 10px; }
.room-title { font-size: 1.8rem; color: #fbbf24; margin: 0; }
.close-btn { background: none; border: none; color: #888; font-size: 28px; cursor: pointer; }
.close-btn:hover { color: #d4af37; }
.section { margin-bottom: 25px; }
.section h3 { color: #d4af37; margin-bottom: 12px; font-size: 1.1rem; }
.stats-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 12px; }
.stat-item { background: rgba(0,0,0,0.3); padding: 10px; border-radius: 6px; display: flex; justify-content: space-between; align-items: center; }
.stat-label { color: #888; font-size: 0.9rem; }
.stat-value { color: #22d3ee; font-weight: bold; }
.equipment-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 10px; }
.equip-slot { background: rgba(0,0,0,0.3); padding: 10px; border-radius: 6px; text-align: center; }
.slot-label { display: block; color: #888; font-size: 0.85rem; margin-bottom: 5px; }
.slot-value { color: #fbbf24; font-size: 0.9rem; }
.skills-list { display: grid; gap: 8px; }
.skill-item { background: rgba(0,0,0,0.3); padding: 10px; border-radius: 6px; display: flex; justify-content: space-between; }
.skill-name { color: #a78bfa; }
.skill-level { color: #fbbf24; font-weight: bold; }
</style>