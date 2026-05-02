<template>
  <div v-if="store.modals.map" class="map-container">
    <button class="back-btn" @click.stop="store.closeModal('map')">← 返回</button>

    <div class="map-wrapper"
         @mousedown="startPan" @mousemove="onPan" @mouseup="stopPan"
         @mouseleave="stopPan" @wheel.prevent="onZoom">
      <div class="map-canvas" :style="canvasStyle">
        <svg class="lines">
          <line v-for="(line, i) in connectionLines" :key="i"
                :x1="line.x1" :y1="line.y1" :x2="line.x2" :y2="line.y2"
                stroke="#555" stroke-width="2" stroke-dasharray="5,3" />
        </svg>

        <div v-for="node in mapNodes" :key="node.id"
             class="city-node"
             :class="{ current: node.id === store.currentLocation }"
             :style="{ left: node.x + 'px', top: node.y + 'px' }"
             @click="handleCityClick(node)">
          <div class="node-circle">
            <span class="node-icon">{{ node.icon }}</span>
          </div>
          <div class="node-label">
            <span class="node-name">{{ node.name }}</span>
            <span v-if="!node.unlocked" class="lock-hint">🔒</span>
          </div>
        </div>
      </div>
    </div>

    <div class="map-tips">
      <span>🖱️ 拖拽平移</span>
      <span>🔄 滚轮缩放</span>
      <span>📍 点击城市进入</span>
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import { useGameStore } from '@/stores/gameStore'
import { mapNodes, mapConnections } from '@/data/mapData'

const store = useGameStore()
const scale = ref(1)
const translate = ref({ x: 0, y: 0 })
const isPanning = ref(false)
const dragStart = ref({ x: 0, y: 0 })

const canvasStyle = computed(() => ({
  transform: `translate(${translate.value.x}px, ${translate.value.y}px) scale(${scale.value})`
}))

const connectionLines = computed(() => {
  return mapConnections.map(conn => {
    const from = mapNodes.find(n => n.id === conn.from)
    const to = mapNodes.find(n => n.id === conn.to)
    return from && to ? { x1: from.x, y1: from.y, x2: to.x, y2: to.y } : null
  }).filter(Boolean)
})

// ✅ 核心修复：点击城市直接切换位置并关闭地图
const handleCityClick = (node) => {
  if (!node.unlocked) {
    store.addLog(`${node.name} 尚未解锁，需提升境界或完成前置任务。`, 'info')
    return
  }
  store.changeLocation(node.id)
  store.changeScene('广场') // 默认进入城市广场
  store.closeModal('map')
  store.addLog(`你来到了${node.name}`, 'info')
}

const startPan = (e) => {
  isPanning.value = true
  dragStart.value = { x: e.clientX - translate.value.x, y: e.clientY - translate.value.y }
}
const onPan = (e) => {
  if (!isPanning.value) return
  translate.value = { x: e.clientX - dragStart.value.x, y: e.clientY - dragStart.value.y }
}
const stopPan = () => { isPanning.value = false }
const onZoom = (e) => {
  scale.value = Math.min(Math.max(0.5, scale.value - e.deltaY * 0.001), 3)
}
</script>

<style scoped>
.map-container { position: fixed; inset: 0; background: #0a0a0a; z-index: 3000; overflow: hidden; }
.back-btn { position: absolute; top: 20px; left: 20px; background: #333; border: 2px solid #555; color: #fff; padding: 10px 20px; border-radius: 8px; cursor: pointer; z-index: 3100; font-weight: bold; }
.back-btn:hover { border-color: #d4af37; background: #444; }
.map-wrapper { width: 100%; height: 100%; overflow: hidden; cursor: grab; background: radial-gradient(circle at center, #1a1a2e 0%, #0f0f1a 100%); }
.map-wrapper:active { cursor: grabbing; }
.map-canvas { position: absolute; top: 50%; left: 50%; width: 1200px; height: 900px; transform-origin: center center; }
.lines { position: absolute; top: 0; left: 0; width: 100%; height: 100%; pointer-events: none; }

/* ✅ 修复点击阻挡 */
.city-node {
  position: absolute; display: flex; flex-direction: column; align-items: center;
  cursor: pointer; transform: translate(-50%, -50%); z-index: 10; transition: all 0.3s;
  pointer-events: auto !important; /* 强制允许点击 */
}
.city-node:hover { transform: translate(-50%, -50%) scale(1.15); z-index: 20; }
.city-node.current .node-circle { border-color: #22c55e; box-shadow: 0 0 25px rgba(34,197,94,0.8); }
.node-circle { width: 70px; height: 70px; background: #1a1a2e; border: 3px solid #555; border-radius: 50%; display: flex; justify-content: center; align-items: center; margin-bottom: 8px; }
.node-icon { font-size: 32px; }
.node-label { background: rgba(0,0,0,0.85); padding: 6px 12px; border-radius: 6px; border: 1px solid #444; color: #fff; font-size: 13px; white-space: nowrap; display: flex; align-items: center; gap: 6px; }
.map-tips { position: absolute; bottom: 20px; left: 50%; transform: translateX(-50%); display: flex; gap: 20px; background: rgba(0,0,0,0.8); padding: 10px 16px; border-radius: 8px; color: #888; font-size: 12px; z-index: 3100; }
</style>