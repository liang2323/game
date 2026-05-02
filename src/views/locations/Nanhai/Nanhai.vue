<template>
  <div class="location-container">
    <h1 class="title">南海群岛</h1>
    <p class="subtitle">海外仙岛，传说中有仙人居住，物产丰富。</p>

    <div class="scene-grid">
      <button class="scene-btn" @click="openScene('渔村')">渔村</button>
      <button class="scene-btn" @click="openScene('港口')">港口</button>
      <button class="scene-btn" @click="openScene('仙洞')">仙洞</button>
      <button class="scene-btn" @click="openScene('珊瑚礁')">珊瑚礁</button>
      <button class="scene-btn" @click="openScene('灯塔')">灯塔</button>
    </div>
  </div>
</template>

<script setup>
import { useGameStore } from '@/stores/gameStore.js'
const store = useGameStore()

const openScene = (sceneName) => {
  store.currentScene = sceneName
  store.addLog(`你进入了南海群岛的${sceneName}`, 'info')
}
</script>

<style scoped>
.location-container { width: 100%; }
.title { font-size: 2.8rem; color: #fff; margin: 0 0 10px; text-shadow: 0 0 20px rgba(255,255,255,0.3); }
.subtitle { color: #888; font-size: 1.1rem; margin: 0 0 30px; }
.scene-grid { display: flex; justify-content: center; gap: 12px; flex-wrap: wrap; }
.scene-btn { background: linear-gradient(135deg, #2a2a3a, #1a1a24); border: 2px solid #444; border-radius: 8px; padding: 12px 24px; color: #e5e5e5; cursor: pointer; font-weight: bold; min-width: 100px; transition: 0.2s; }
.scene-btn:hover { border-color: #d4af37; transform: translateY(-3px); box-shadow: 0 5px 15px rgba(212,175,55,0.3); }
</style>