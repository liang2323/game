<template>
  <!-- 在这里：战斗动画组件（显示在面板最上方） -->
  <BattleAnimation v-if="store.inCombat" />

  <!-- 下方：原有的战斗控制板 -->
  <div style="display:flex; flex-direction:column; gap:12px; background:rgba(239,68,68,0.15); border:1px solid #991b1b; padding:14px; border-radius:8px; margin-bottom:16px;">
    <div style="display:flex; justify-content:space-between; border-bottom:1px solid #991b1b55; padding-bottom:8px;">
      <h3 style="color:#f87171; font-weight:bold;">⚔️ 遭遇战斗</h3>
      <span style="color:#fecaca;">{{ store.enemy.name }}</span>
    </div>
    <div style="display:flex; flex-direction:column; gap:8px;">
      <div><div style="display:flex; justify-content:space-between; font-size:0.8rem; margin-bottom:2px;"><span>你</span><span>{{ store.player.hp }}/{{ store.player.maxHp }}</span></div>
        <div style="height:6px; background:#2d2d2d; border-radius:3px; overflow:hidden;"><div :style="{width:(store.player.hp/store.player.maxHp*100)+'%', height:'100%', background:'#22c55e'}"></div></div></div>
      <div><div style="display:flex; justify-content:space-between; font-size:0.8rem; margin-bottom:2px;"><span>{{ store.enemy.name }}</span><span>{{ store.enemy.hp }}/{{ store.enemy.maxHp }}</span></div>
        <div style="height:6px; background:#2d2d2d; border-radius:3px; overflow:hidden;"><div :style="{width:(store.enemy.hp/store.enemy.maxHp*100)+'%', height:'100%', background:'#ef4444'}"></div></div></div>
    </div>
    <div style="display:grid; grid-template-columns:repeat(4,1fr); gap:8px; margin-top:4px;">
      <button class="btn" style="background:#991b1b;" @click="store.combatAction('attack')">攻击</button>
      <button class="btn" style="background:#374151;" @click="store.combatAction('defend')">防御</button>
      <button class="btn" style="background:#1e3a8a;" @click="store.combatAction('skill')">武学</button>
      <button class="btn" style="background:#854d0e;" @click="store.combatAction('item')">物品</button>
    </div>
  </div>
</template>

<script setup>
import { useGameStore } from '@/stores/gameStore'
import BattleAnimation from './BattleAnimation.vue'  // ← 这里引入了动画组件

const store = useGameStore()
</script>