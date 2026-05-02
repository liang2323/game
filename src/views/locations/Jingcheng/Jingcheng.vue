<template>
  <div class="location-container">
    <h1 class="title">七玄门</h1>
    <p class="subtitle">岚州第一帮派，分为内外两门。</p>

    <div class="scene-grid">
      <button class="scene-btn" @click="enter('大厅')">大厅</button>
      <button class="scene-btn" @click="enter('演武堂')">演武堂</button>
      <button class="scene-btn" @click="enter('炼丹房')">炼丹房</button>
      <button class="scene-btn" @click="enter('炼器房')">炼器房</button>
      <button class="scene-btn" @click="enter('藏经阁')">藏经阁</button>
      <button class="scene-btn" @click="enter('寝室')">寝室</button>
    </div>
  </div>
</template>

<script setup>
import { useGameStore } from '@/stores/gameStore.js'
const store = useGameStore()

// 全局统一入口，不写任何弹窗逻辑
const enter = (sceneName) => {
  store.currentScene = sceneName
  store.openModal('scene')
  store.addLog(`进入${sceneName}`, 'info')
}
</script>

<style scoped>
/* 样式照旧，完全不用改 */
.location-container { width: 100%; }
.title { font-size: 2.8rem; color: #fff; margin: 0 0 10px; text-shadow: 0 0 20px rgba(255,255,255,0.3); }
.subtitle { color: #888; font-size: 1.1rem; margin: 0 0 30px; }
.scene-grid { display: flex; justify-content: center; gap: 12px; flex-wrap: wrap; }
.scene-btn { background: linear-gradient(135deg, #2a2a3a, #1a1a24); border: 2px solid #444; border-radius: 8px; padding: 12px 24px; color: #e5e5e5; cursor: pointer; font-weight: bold; min-width: 100px; }
.scene-btn:hover { border-color: #d4af37; transform: translateY(-3px); box-shadow: 0 5px 15px rgba(212,175,55,0.3); }
</style>