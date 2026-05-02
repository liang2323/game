<template>
  <div class="game-container">
    <!-- 1. 左上角：玩家信息 -->
    <div class="player-info" @click="showAttrPanel = true">
      <div class="avatar">🧙‍️</div>
      <div class="player-details">
        <div class="player-name">{{ store.player.name || '张三' }}</div>
        <div class="player-day">📅 第 {{ store.player.day }} 日</div>
      </div>
    </div>

    <!-- 2. 右上角：任务栏 + 大地图 -->
    <div class="top-right">
      <div class="task-bar" @click="showTaskPanel = !showTaskPanel">
        <div class="task-header">📜 任务栏</div>
        <div v-if="showTaskPanel" class="task-panel" @click.stop>
          <div class="task-tabs">
            <button :class="['tab', { active: store.currentTaskTab === 'daily' }]" @click="store.switchTaskTab('daily')">📅 日常</button>
            <button :class="['tab', { active: store.currentTaskTab === 'main' }]" @click="store.switchTaskTab('main')">⭐ 主线</button>
            <button :class="['tab', { active: store.currentTaskTab === 'side' }]" @click="store.switchTaskTab('side')">🔹 副任务</button>
          </div>
          <div class="task-list">
            <div v-if="currentTasks.length === 0" class="empty">暂无任务</div>
            <div v-else v-for="task in currentTasks" :key="task.id" class="task-item">
              <div>{{ task.completed ? '✅' : '📌' }} {{ task.name }}</div>
              <div style="color:#888;font-size:12px">{{ task.desc }}</div>
            </div>
          </div>
        </div>
      </div>
      <button class="map-btn" @click="store.openModal('map')">🗺️ 大地图</button>
    </div>

    <!-- 3. 中央：动态加载当前城市组件 -->
    <div class="main-content">
      <component :is="currentLocationComponent" />
    </div>

    <!-- 4. 底部：仅七玄门显示快捷房间 -->
    <div v-if="store.currentLocation === 'qixuanmen'" class="bottom-bar">
      <button class="quick-btn" @click="store.openModal('alchemy')">🔥 炼丹房</button>
      <button class="quick-btn" @click="store.openModal('forge')">⚒️ 炼器房</button>
      <button class="quick-btn" @click="store.openModal('cultivation')">🧘 打坐室</button>
      <button class="quick-btn" @click="store.openModal('training')">⚔️ 演武堂</button>
      <button class="quick-btn" @click="store.openModal('bedroom')">🛏️ 寝室</button>
    </div>

    <!-- 5. 全局弹窗遮罩 -->
    <div v-if="activeModal" class="modal-overlay" @click.self="closeAll">
      <div class="modal-box">
        <div class="modal-content">
          <AlchemyRoom v-if="store.modals.alchemy" @close="closeAll" />
          <ForgeRoom v-if="store.modals.forge" @close="closeAll" />
          <CultivationPanel v-if="store.modals.cultivation" @close="closeAll" />
          <TrainingHall v-if="store.modals.training" @close="closeAll" />
          <Bedroom v-if="store.modals.bedroom" @close="closeAll" />
          <ModalProfile v-if="store.modals.profile" @close="closeAll" />
          <ModalInventory v-if="store.modals.inventory" @close="closeAll" />
          <SceneModal v-if="store.modals.scene" @close="closeAll" />

          <div v-if="showAttrPanel" class="attr-panel">
            <h3>人物属性</h3>
            <div class="attr-grid">
              <div>❤️ 气血：{{ store.player.hp }}/{{ store.player.maxHp }}</div>
              <div>💧 内力：{{ store.player.mp }}/{{ store.player.maxMp }}</div>
              <div>💰 银两：{{ store.player.money }}</div>
              <div>⚔️ 境界：{{ store.player.realm }}</div>
            </div>
            <div class="panel-buttons">
              <button @click="store.openModal('profile'); showAttrPanel = false">📊 详细属性</button>
              <button @click="store.openModal('inventory'); showAttrPanel = false">🎒 背包</button>
            </div>
          </div>
        </div>
      </div>
    </div>

    <ModalMap v-if="store.modals.map" @close="store.closeModal('map')" />
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import { useGameStore } from '@/stores/gameStore'

// 导入弹窗组件
import ModalMap from '@/components/modals/ModalMap.vue'
import ModalProfile from '@/components/modals/ModalProfile.vue'
import ModalInventory from '@/components/modals/ModalInventory.vue'
import AlchemyRoom from '@/components/modals/AlchemyRoom.vue'
import ForgeRoom from '@/components/modals/ForgeRoom.vue'
import CultivationPanel from '@/components/modals/CultivationPanel.vue'
import TrainingHall from '@/components/modals/TrainingHall.vue'
import Bedroom from '@/components/modals/Bedroom.vue'
import SceneModal from '@/components/modals/SceneModal.vue'

// ✅ 导入城市组件（路径正确：文件夹/文件同名）
import QixuanMen from '@/views/locations/QixuanMen/QixuanMen.vue'
import Yangzhou from '@/views/locations/Yangzhou/Yangzhou.vue'
import Jingcheng from '@/views/locations/Jingcheng/Jingcheng.vue'
import Suzhou from '@/views/locations/Suzhou/Suzhou.vue'
import Ximen from '@/views/locations/Ximen/Ximen.vue'
import Nanhai from '@/views/locations/Nanhai/Nanhai.vue'

const store = useGameStore()
const showAttrPanel = ref(false)
const showTaskPanel = ref(false)

// ✅ 城市组件映射表（只声明一次）
const locationMap = {
  qixuanmen: QixuanMen,
  yangzhou: Yangzhou,
  jingcheng: Jingcheng,
  suzhou: Suzhou,
  ximen: Ximen,
  nanhai: Nanhai
}

// 动态获取当前城市组件
const currentLocationComponent = computed(() => locationMap[store.currentLocation] || QixuanMen)

const activeModal = computed(() => Object.values(store.modals).some(Boolean) || showAttrPanel.value)
const totalTasks = computed(() => {
  const t = store.tasks
  return (t.daily?.length || 0) + (t.main?.length || 0) + (t.side?.length || 0)
})
const currentTasks = computed(() => store.tasks[store.currentTaskTab] || [])

const closeAll = () => {
  showAttrPanel.value = false
  showTaskPanel.value = false
  Object.keys(store.modals).forEach(key => store.closeModal(key))
}
</script>

<style scoped>
.game-container { width: 100vw; height: 100vh; background: linear-gradient(180deg, #1a1a2e 0%, #0f0f1a 100%); position: relative; overflow: hidden; }
.player-info { position: absolute; top: 20px; left: 20px; display: flex; align-items: center; gap: 12px; background: rgba(0,0,0,0.6); border: 2px solid #d4af37; border-radius: 12px; padding: 12px 16px; cursor: pointer; z-index: 10; }
.player-info:hover { transform: scale(1.05); box-shadow: 0 0 15px rgba(212,175,55,0.4); }
.avatar { font-size: 32px; }
.player-details { text-align: left; }
.player-name { font-weight: bold; color: #fff; margin-bottom: 4px; }
.player-day { font-size: 12px; color: #888; }
.top-right { position: absolute; top: 20px; right: 20px; display: flex; flex-direction: column; gap: 10px; z-index: 10; }
.task-bar { position: relative; background: rgba(0,0,0,0.6); border: 2px solid #555; border-radius: 8px; padding: 10px 15px; min-width: 120px; cursor: pointer; }
.task-bar:hover { border-color: #d4af37; }
.task-header { color: #d4af37; font-weight: bold; font-size: 14px; }
.task-panel { position: absolute; top: 100%; right: 0; margin-top: 8px; width: 250px; max-height: 350px; background: #1a1a24; border: 1px solid #444; border-radius: 8px; box-shadow: 0 4px 12px rgba(0,0,0,0.5); z-index: 20; overflow-y: auto; }
.task-tabs { display: flex; border-bottom: 1px solid #333; }
.tab { flex: 1; padding: 8px; background: transparent; border: none; border-bottom: 2px solid transparent; color: #888; cursor: pointer; font-size: 12px; }
.tab.active { color: #fbbf24; border-bottom-color: #fbbf24; background: rgba(251,191,36,0.1); }
.task-list { padding: 10px; }
.task-item { background: rgba(0,0,0,0.3); padding: 8px; margin-bottom: 8px; border-radius: 4px; }
.empty { color: #666; text-align: center; padding: 20px; }
.map-btn { background: linear-gradient(135deg, #1e40af, #3b82f6); border: none; border-radius: 8px; padding: 10px 20px; color: #fff; font-weight: bold; cursor: pointer; }
.map-btn:hover { transform: translateY(-2px); box-shadow: 0 5px 15px rgba(59,130,246,0.5); }
.main-content { position: absolute; top: 40%; left: 50%; transform: translate(-50%, -50%); text-align: center; width: 90%; max-width: 800px; }
.bottom-bar { position: absolute; bottom: 40px; left: 50%; transform: translateX(-50%); display: flex; gap: 15px; z-index: 10; }
.quick-btn { background: linear-gradient(135deg, #404040, #2d2d2d); border: 2px solid #555; border-radius: 10px; padding: 15px 25px; color: #fff; cursor: pointer; font-size: 15px; font-weight: bold; }
.quick-btn:hover { border-color: #d4af37; transform: translateY(-5px); box-shadow: 0 5px 15px rgba(212,175,55,0.4); }
.modal-overlay { position: fixed; inset: 0; background: rgba(0,0,0,0.85); display: flex; justify-content: center; align-items: center; z-index: 3000; }
.modal-box { background: #1a1a24; border: 2px solid #d4af37; border-radius: 16px; width: 90%; max-width: 600px; max-height: 85vh; position: relative; overflow-y: auto; }
.modal-content { padding: 20px; color: #e5e5e5; }
.attr-panel { padding: 10px; }
.attr-panel h3 { color: #d4af37; text-align: center; margin-bottom: 20px; }
.attr-grid { display: grid; gap: 12px; margin-bottom: 20px; font-size: 14px; }
.panel-buttons { display: flex; gap: 10px; }
.panel-buttons button { flex: 1; padding: 10px; background: #333; border: 1px solid #d4af37; color: #fff; border-radius: 6px; cursor: pointer; }
.panel-buttons button:hover { background: #d4af37; color: #000; }
</style>