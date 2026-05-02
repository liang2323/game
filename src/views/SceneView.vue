<template>
  <div class="scene-view">
    <!-- 黑色占位背景框（后期替换为扬州城立绘） -->
    <div class="bg-placeholder" :style="{ backgroundImage: `url(${bgImage})` }">

      <!-- 四周大街延伸提示（装饰性纹理） -->
      <div class="street-hint north">🛣️ 北街</div>
      <div class="street-hint south">🛣️ 南街</div>
      <div class="street-hint east">🛣️ 东街</div>
      <div class="street-hint west">🛣️ 西街</div>

      <!-- 横向场景卡片（酒楼/武馆/商铺/驿站/赌场） -->
      <div class="scene-cards">
        <SceneCard
            v-for="card in sceneCards"
            :key="card.id"
            :card="card"
            @click="handleCardClick(card)"
        />
      </div>

    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import SceneCard from '@/components/ui/SceneCard.vue'

// 黑色占位图（后期替换为实际图片）
const bgImage = ref('/assets/images/placeholders/bg_scene.png')

// 场景卡片配置
const sceneCards = ref([
  { id: 'tavern', name: '酒楼', icon: '🍶', desc: '喝酒/打听消息' },
  { id: 'dojo', name: '武馆', icon: '⚔️', desc: '学艺/切磋' },
  { id: 'shop', name: '商铺', icon: '💰', desc: '买卖道具' },
  { id: 'inn', name: '驿站', icon: '🏨', desc: '休息/接任务' },
  { id: 'casino', name: '赌场', icon: '🎲', desc: '赌博/高风险' }
])

const handleCardClick = (card) => {
  // 弹出对应功能面板（不遮挡中央画布）
  // 示例：打开酒楼面板
  console.log(`打开${card.name}面板`)
}
</script>

<style scoped>
.scene-view {
  width: 100%;
  height: 100%;
  position: relative;
}

/* 黑色占位背景框：16:9横屏 */
.bg-placeholder {
  width: 100%;
  height: 100%;
  background-color: #000;  /* 黑色占位 */
  background-size: cover;
  background-position: center;
  position: relative;
}

/* 四周大街提示（绝对定位） */
.street-hint {
  position: absolute;
  font-size: 12px;
  color: var(--color-text-secondary);
  background: rgba(0,0,0,0.6);
  padding: 4px 12px;
  border-radius: 4px;
}
.street-hint.north { top: 20px; left: 50%; transform: translateX(-50%); }
.street-hint.south { bottom: 20px; left: 50%; transform: translateX(-50%); }
.street-hint.east { right: 20px; top: 50%; transform: translateY(-50%); }
.street-hint.west { left: 20px; top: 50%; transform: translateY(-50%); }

/* 横向场景卡片容器 */
.scene-cards {
  position: absolute;
  bottom: 30px;
  left: 50%;
  transform: translateX(-50%);
  display: flex;
  gap: 16px;
  z-index: 5;
}
</style>