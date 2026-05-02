<template>
  <div v-if="store.modals.library" class="modal-overlay" @click="store.closeModal('library')">
    <div class="modal-box" @click.stop>
      <div class="modal-header">
        <h3 class="modal-title">📚 七玄门藏经阁</h3>
        <button class="close-btn" @click="store.closeModal('library')">&times;</button>
      </div>
      <div class="modal-body">
        <div class="card">
          <h4>📖 已习武学</h4>
          <div class="skills-list">
            <div v-for="skill in store.player.skills" :key="skill.name" class="skill-item">
              <span class="skill-name">{{ skill.name }}</span>
              <span class="skill-level">Lv.{{ skill.level }}</span>
            </div>
          </div>
        </div>

        <div class="card">
          <h4>📜 可学武学（未解锁）</h4>
          <div class="locked-skills">
            <div class="skill-item locked">
              <span>野狼拳</span>
              <span style="color:#888; font-size:0.8rem;">需修为50</span>
            </div>
            <div class="skill-item locked">
              <span>正阳劲</span>
              <span style="color:#888; font-size:0.8rem;">需境界：内劲</span>
            </div>
            <div class="skill-item locked">
              <span>拂柳剑法</span>
              <span style="color:#888; font-size:0.8rem;">需境界：内劲</span>
            </div>
            <div class="skill-item locked">
              <span>眨眼剑法</span>
              <span style="color:#888; font-size:0.8rem;">需境界：化劲</span>
            </div>
            <div class="skill-item locked">
              <span>罗烟步</span>
              <span style="color:#888; font-size:0.8rem;">需境界：化劲</span>
            </div>
            <div class="skill-item locked">
              <span>混元手</span>
              <span style="color:#888; font-size:0.8rem;">需境界：先天（赵长老绝学）</span>
            </div>
            <div class="skill-item locked">
              <span>玄阴指</span>
              <span style="color:#888; font-size:0.8rem;">需境界：先天（马副门主绝学）</span>
            </div>
            <div class="skill-item locked">
              <span>金刚掌</span>
              <span style="color:#888; font-size:0.8rem;">需境界：先天</span>
            </div>
            <div class="skill-item locked">
              <span>狂蟒劲</span>
              <span style="color:#888; font-size:0.8rem;">需境界：天人</span>
          </div>
        </div>
      </div>
    </div>
  </div>
  </div>
</template>

<script setup>
import { useGameStore } from '@/stores/gameStore'
const store = useGameStore()
</script>

<style scoped>
.skills-list, .locked-skills {
  display: flex;
  flex-direction: column;
  gap: 8px;
}
.skill-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 10px 14px;
  background: #1a1a1a;
  border: 1px solid #444;
  border-radius: 6px;
}
.skill-item.locked {
  opacity: 0.6;
  border-color: #333;
}
.skill-name {
  font-weight: bold;
  color: #e5e5e5;
}
.skill-level {
  color: #fbbf24;
  font-family: monospace;
}

/* 通用弹窗样式 */
.modal-overlay {
  position: fixed;
  top: 0; left: 0;
  width: 100%; height: 100%;
  background: rgba(0,0,0,0.85);
  display: flex;
  justify-content: center;
  align-items: center;
  z-index: 1000;
}
.modal-box {
  background: #262626;
  border: 1px solid #555;
  border-radius: 10px;
  width: 90%;
  max-width: 600px;
  max-height: 80vh;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}
.modal-header {
  padding: 15px 20px;
  border-bottom: 1px solid #444;
  display: flex;
  justify-content: space-between;
  align-items: center;
}
.modal-title { color: #d97706; margin: 0; }
.close-btn {
  background: none;
  border: none;
  color: #888;
  font-size: 24px;
  cursor: pointer;
}
.close-btn:hover { color: #fff; }
.modal-body { padding: 20px; overflow-y: auto; }
.card {
  background: #1a1a1a;
  padding: 15px;
  border: 1px solid #444;
  border-radius: 6px;
  margin-bottom: 15px;
}
.card h4 {
  color: #d97706;
  margin-bottom: 10px;
}
</style>