<template>
  <div class="location-container">
    <h1 class="title">扬州城</h1>
    <p class="subtitle">繁华的商业城市，商铺林立，江湖人士聚集之地。</p>

    <div class="scene-grid">
      <button class="scene-btn" v-for="scene in sceneNames" :key="scene" @click="enter(scene)">
        {{ scene }}
      </button>
    </div>
  </div>
</template>

<script setup>
import { useGameStore } from '@/stores/gameStore'
import { yangzhouScenes } from './scenes.js'

const store = useGameStore()
const sceneNames = Object.keys(yangzhouScenes)

const enter = (sceneName) => {
  store.currentLocation = 'yangzhou'
  store.currentScene = sceneName
  store.openModal('scene')
  store.addLog(`你进入了扬州城的${sceneName}`, 'info')
}
</script>

<style scoped>
.location-container { width: 100%; }
.title { font-size: 2.8rem; color: #fff; margin: 0 0 10px; text-shadow: 0 0 20px rgba(255,255,255,0.3); }
.subtitle { color: #888; font-size: 1.1rem; margin: 0 0 30px; }
.scene-grid { display: flex; justify-content: center; gap: 12px; flex-wrap: wrap; }
.scene-btn { background: linear-gradient(135deg, #2a2a3a, #1a1a24); border: 2px solid #444; border-radius: 8px; padding: 12px 24px; color: #e5e5e5; cursor: pointer; font-weight: bold; min-width: 100px; }
.scene-btn:hover { border-color: #d4af37; transform: translateY(-3px); box-shadow: 0 5px 15px rgba(212,175,55,0.3); }
</style>