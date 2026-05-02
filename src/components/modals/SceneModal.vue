<template>
  <div class="scene-modal">
    <div class="scene-header">
      <h2>📍 {{ sceneName }}</h2>
      <button class="close-btn" @click="$emit('close')">×</button>
    </div>

    <p class="scene-desc">{{ sceneData?.desc || '暂无描述' }}</p>

    <!-- 动作按钮 -->
    <div class="scene-section" v-if="sceneData?.actions?.length">
      <h3>⚡ 可执行动作</h3>
      <div class="action-buttons">
        <button v-for="action in sceneData.actions" :key="action" class="action-btn" @click="doAction(action)">
          {{ action }}
        </button>
      </div>
    </div>

    <!-- NPC列表 -->
    <div class="scene-section" v-if="sceneData?.npcs?.length">
      <h3>👥 在场人物（点击对话）</h3>
      <div class="npc-container">
        <div v-for="npc in sceneData.npcs" :key="npc" class="npc-card" @click="talkToNPC(npc)">
          <div class="npc-avatar">👤</div>
          <div class="npc-name">{{ npc }}</div>
          <div class="npc-hint">点击对话</div>
        </div>
      </div>
    </div>

    <!-- 对话窗口 -->
    <div v-if="currentNPC" class="dialogue-box">
      <div class="dialogue-header">
        <span class="dialogue-npc">💬 {{ currentNPCData?.name || currentNPC }}</span>
        <button class="dialogue-close" @click="currentNPC = null">×</button>
      </div>
      <div class="dialogue-content">
        <p class="dialogue-text">{{ currentNPCData?.dialogues?.greet || '...' }}</p>
        <div class="dialogue-options">
          <button v-for="(response, option) in currentNPCData?.dialogues?.options" :key="option" class="dialogue-opt" @click="chooseDialogue(option, response)">
            {{ option }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import { useGameStore } from '@/stores/gameStore'

// ✅ 导入所有城市的数据（scenes 和 npcs 分开导入）
import { qixuanMenScenes } from '@/views/locations/QixuanMen/scenes.js'
import { qixuanMenNPCs } from '@/views/locations/QixuanMen/npcs.js'

import { yangzhouScenes } from '@/views/locations/Yangzhou/scenes.js'
import { yangzhouNPCs } from '@/views/locations/Yangzhou/npcs.js'

import { jingchengScenes } from '@/views/locations/Jingcheng/scenes.js'
import { jingchengNPCs } from '@/views/locations/Jingcheng/npcs.js'

import { suzhouScenes } from '@/views/locations/Suzhou/scenes.js'
import { suzhouNPCs } from '@/views/locations/Suzhou/npcs.js'

import { ximenScenes } from '@/views/locations/Ximen/scenes.js'
import { ximenNPCs } from '@/views/locations/Ximen/npcs.js'

import { nanhaiScenes } from '@/views/locations/Nanhai/scenes.js'
import { nanhaiNPCs } from '@/views/locations/Nanhai/npcs.js'

const emit = defineEmits(['close'])
const store = useGameStore()
const currentNPC = ref(null)

const sceneName = computed(() => store.currentScene)
const currentLocation = computed(() => store.currentLocation)

// 城市数据映射
const cityDataMap = {
  qixuanmen: { scenes: qixuanMenScenes, npcs: qixuanMenNPCs },
  yangzhou: { scenes: yangzhouScenes, npcs: yangzhouNPCs },
  jingcheng: { scenes: jingchengScenes, npcs: jingchengNPCs },
  suzhou: { scenes: suzhouScenes, npcs: suzhouNPCs },
  ximen: { scenes: ximenScenes, npcs: ximenNPCs },
  nanhai: { scenes: nanhaiScenes, npcs: nanhaiNPCs }
}

// 获取当前场景数据
const sceneData = computed(() => {
  const city = cityDataMap[currentLocation.value]
  return city?.scenes?.[sceneName.value] || null
})

// 获取当前NPC数据
const currentNPCData = computed(() => {
  const city = cityDataMap[currentLocation.value]
  return city?.npcs?.[currentNPC.value] || null
})

// 点击动作
const doAction = (action) => {
  store.addLog(`在${sceneName.value}执行了：${action}`, 'info')
  if (action === '离开') emit('close')
}

// 点击NPC
const talkToNPC = (npc) => {
  currentNPC.value = npc
  store.addLog(`你与${npc}交谈`, 'info')
}

// 选择对话
const chooseDialogue = (option, response) => {
  store.addLog(`${currentNPC.value}：${response}`, 'info')
  if (option === '离开' || option === '告辞' || option === '告退') {
    currentNPC.value = null
  }
}
</script>

<style scoped>
.scene-modal { padding: 10px; }
.scene-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 15px; border-bottom: 1px solid #333; padding-bottom: 10px; }
.scene-header h2 { color: #d4af37; margin: 0; font-size: 1.5rem; }
.close-btn { background: none; border: none; color: #888; font-size: 28px; cursor: pointer; }
.close-btn:hover { color: #d4af37; }
.scene-desc { color: #aaa; margin-bottom: 20px; font-size: 0.95rem; line-height: 1.6; }
.scene-section { margin-bottom: 20px; }
.scene-section h3 { color: #d4af37; margin-bottom: 12px; font-size: 1rem; }
.action-buttons { display: flex; gap: 8px; flex-wrap: wrap; }
.action-btn { flex: 1; min-width: 80px; padding: 10px; background: #2a2a3a; border: 1px solid #444; color: #e5e5e5; border-radius: 6px; cursor: pointer; }
.action-btn:hover { border-color: #d4af37; background: #333; }
.npc-container { display: flex; gap: 12px; flex-wrap: wrap; }
.npc-card { background: rgba(59,130,246,0.1); border: 1px solid #3b82f6; border-radius: 8px; padding: 12px; cursor: pointer; transition: 0.2s; min-width: 100px; text-align: center; }
.npc-card:hover { background: rgba(59,130,246,0.2); transform: translateY(-3px); }
.npc-avatar { font-size: 2rem; margin-bottom: 5px; }
.npc-name { color: #60a5fa; font-weight: bold; margin-bottom: 4px; }
.npc-hint { color: #888; font-size: 0.8rem; }
.dialogue-box { position: fixed; bottom: 20px; left: 50%; transform: translateX(-50%); background: #1a1a24; border: 2px solid #d4af37; border-radius: 12px; width: 90%; max-width: 500px; box-shadow: 0 10px 30px rgba(0,0,0,0.8); z-index: 4000; }
.dialogue-header { display: flex; justify-content: space-between; align-items: center; padding: 12px 16px; background: rgba(212,175,55,0.1); border-bottom: 1px solid #333; border-radius: 10px 10px 0 0; }
.dialogue-npc { color: #fbbf24; font-weight: bold; }
.dialogue-close { background: none; border: none; color: #888; font-size: 24px; cursor: pointer; }
.dialogue-content { padding: 16px; }
.dialogue-text { color: #e5e5e5; margin-bottom: 16px; line-height: 1.6; }
.dialogue-options { display: flex; flex-direction: column; gap: 8px; }
.dialogue-opt { padding: 10px; background: #2a2a3a; border: 1px solid #444; color: #e5e5e5; border-radius: 6px; cursor: pointer; text-align: left; }
.dialogue-opt:hover { border-color: #d4af37; background: #333; }
</style>