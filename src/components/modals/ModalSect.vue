<template>
  <div v-if="store.modals.sect" class="modal-overlay" @click="store.closeModal('sect')">
    <div class="modal-box" @click.stop>
      <div class="modal-header">
        <h3 class="modal-title">🏯 七玄门</h3>
        <button class="close-btn" @click="store.closeModal('sect')">&times;</button>
      </div>
      <div class="modal-body">
        <div class="card">
          <p style="color:#a3a3a3; line-height:1.6;">
            七玄门是岚州越京一带的第一大帮派。门下弟子众多，势力庞大，分为内外两门。
            内门弟子可学习高深武学，外门弟子负责杂务与基础修炼。
          </p>
        </div>

        <div class="sect-actions">
          <!-- 接取任务 -->
          <button class="btn" @click="openQuest" style="margin-bottom:10px;">
            <span style="font-weight:bold; color:#fbbf24;">📋 接取任务</span>
            <div style="font-size:0.8rem; color:#888; margin-top:4px;">完成门派任务获取贡献点</div>
          </button>

          <!-- 炼丹房 -->
          <button class="btn" @click="openAlchemy" style="margin-bottom:10px;">
            <span style="font-weight:bold; color:#60a5fa;">🔥 炼丹房</span>
            <div style="font-size:0.8rem; color:#888; margin-top:4px;">炼制丹药提升修为</div>
          </button>

          <!-- 炼器室 -->
          <button class="btn" @click="openForge" style="margin-bottom:10px;">
            <span style="font-weight:bold; color:#a78bfa;">⚒️ 炼器室</span>
            <div style="font-size:0.8rem; color:#888; margin-top:4px;">打造武器装备</div>
          </button>

          <!-- 演武堂 -->
          <button class="btn" @click="openTraining" style="margin-bottom:10px;">
            <span style="font-weight:bold; color:#f472b6;">⚔️ 演武堂</span>
            <div style="font-size:0.8rem; color:#888; margin-top:4px;">练习外功提升武学</div>
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { useGameStore } from '@/stores/gameStore'

const store = useGameStore()

// 打开对应弹窗的方法
const openQuest = () => {
  store.closeModal('sect')
  store.openModal('quest')
  store.addLog('打开任务面板', 'info')
}

const openAlchemy = () => {
  store.closeModal('sect')
  store.openModal('alchemy')
  store.addLog('进入炼丹房', 'info')
}

const openForge = () => {
  store.closeModal('sect')
  store.openModal('forge')
  store.addLog('进入炼器室', 'info')
}

const openTraining = () => {
  store.closeModal('sect')
  store.openModal('training')
  store.addLog('进入演武堂', 'info')
}
</script>

<style scoped>
.sect-actions {
  display: flex;
  flex-direction: column;
  gap: 8px;
}
.btn {
  background: #404040;
  border: 1px solid #555;
  color: #e5e5e5;
  padding: 14px;
  border-radius: 8px;
  cursor: pointer;
  transition: all 0.2s;
  text-align: center;
}
.btn:hover {
  background: #525252;
  border-color: #fbbf24;
  transform: translateY(-2px);
}
</style>