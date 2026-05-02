<template>
  <header style="background:#2d2d2d; border-bottom:1px solid #444; padding:12px 16px; display:flex; justify-content:space-between; flex-wrap:wrap; gap:12px;">
    <div style="display:flex; align-items:center; gap:8px;">
      <span style="color:var(--accent-gold); font-size:1.1rem; font-weight:bold;">凡人修仙传</span>
      <span style="font-size:0.8rem; color:#888;">| 七玄门篇</span>
    </div>
    <div style="display:flex; gap:16px; font-size:0.9rem;">
      <div class="stat"><span class="label">📅 天数</span><span class="val">{{ store.player.day }}</span></div>
      <div class="stat"><span class="label">⚔️ 修为</span><span class="val">{{ store.player.exp }}</span></div>
      <div class="stat"><span class="label">❤️ 气血</span><span class="val text-red">{{ store.player.hp }}/{{ store.player.maxHp }}</span></div>
      <div class="stat"><span class="label">💪 内力</span><span class="val text-cyan">{{ store.player.mp }}/{{ store.player.maxMp }}</span></div>
      <div class="stat"><span class="label">💰 银两</span><span class="val text-gold">{{ store.player.money }}</span></div>
      <div class="stat"><span class="label">🏆 境界</span><span class="val text-amber">{{ store.player.realm }}</span></div>
    </div>
  </header>
</template>
<script setup>
import { useGameStore } from '@/stores/gameStore'
const store = useGameStore()
</script>
<style scoped>
.stat { display:flex; flex-direction:column; align-items:center; line-height:1.1; }
.label { font-size:0.7rem; color:#777; }
.val { font-family:monospace; font-weight:bold; }
</style>