<template>
  <div style="text-align:center; padding:10px 0;">
    <h2 style="font-size:1.4rem; color:#d4d4d4;">{{ store.currentLocation || '七玄门山门' }}</h2>
  </div>
  <div style="display:grid; grid-template-columns:repeat(4, 1fr); gap:10px; margin-bottom:16px;">
    <button class="btn">🗺️ 大地图</button>
    <button class="btn" @click="store.openModal('profile')">👤 人物</button>
    <button class="btn" @click="store.openModal('inventory')">🎒 背包</button>
    <button class="btn" @click="store.openModal('sect')">⚔️ 门派</button>
    <button class="btn" @click="store.openModal('library')">📚 藏经阁</button>
    <button class="btn" @click="store.openModal('realm')">🔮 境界</button>
    <button class="btn btn-green" @click="store.rest()">🛏️ 休息</button>
    <button class="btn btn-amber" @click="store.nextDay()">⏭️ 下一天</button>
  </div>
</template>
<script setup>
import { useGameStore } from '@/stores/gameStore'
const store = useGameStore()
</script>