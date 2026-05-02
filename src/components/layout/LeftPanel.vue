<template>
  <aside class="left-panel" :class="{ collapsed }">
    <!-- 折叠态：仅头像+名字+时间+位置 -->
    <div class="collapsed-view" @click="$emit('toggle')">
      <div class="avatar-circle">
        <img :src="playerStore.avatar" alt="头像" />
      </div>
      <div class="name">{{ playerStore.name }}</div>
      <div class="meta">
        <div>📅 {{ gameTime }}</div>
        <div>📍 {{ playerStore.location }}</div>
      </div>
    </div>

    <!-- 展开态：全属性/背包/设置（覆盖式面板） -->
    <transition name="slide">
      <div v-if="!collapsed" class="expanded-view">
        <div class="header">
          <button class="close-btn" @click="$emit('close')">&times;</button>
          <h3>人物详情</h3>
        </div>

        <!-- 标签页：属性/功法/队友/军队/背包/设置 -->
        <div class="tabs">
          <button
              v-for="tab in tabs"
              :key="tab"
              :class="{ active: activeTab === tab }"
              @click="activeTab = tab"
          >
            {{ tab }}
          </button>
        </div>

        <!-- 标签内容区 -->
        <div class="content">
          <div v-if="activeTab === '属性'">
            <!-- 属性加点逻辑 -->
          </div>
          <div v-if="activeTab === '背包'">
            <!-- 背包网格逻辑 -->
          </div>
          <!-- 其他标签同理 -->
        </div>
      </div>
    </transition>
  </aside>
</template>

<script setup>
import { ref } from 'vue'
import { usePlayerStore } from '@/stores/playerStore'

defineProps(['collapsed'])
defineEmits(['toggle', 'close'])

const playerStore = usePlayerStore()
const activeTab = ref('属性')
const tabs = ['属性', '功法', '队友', '军队', '背包', '设置']

const gameTime = computed(() => {
  // 格式化游戏时间：第45日 申时
  return `${playerStore.day}日 ${playerStore.timeLabel}`
})
</script>

<style scoped>
.left-panel {
  background: var(--color-bg-panel);
  border-right: 2px solid var(--color-border);
  display: flex;
  flex-direction: column;
  position: relative;
}

/* 折叠态样式 */
.collapsed-view {
  padding: 20px 10px;
  text-align: center;
  cursor: pointer;
  transition: opacity var(--transition-fast);
}

.avatar-circle {
  width: 80px;
  height: 80px;
  border-radius: 50%;
  border: 3px solid var(--color-border);
  margin: 0 auto 10px;
  overflow: hidden;
}

.avatar-circle img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.name {
  font-weight: bold;
  font-size: 16px;
  margin-bottom: 8px;
}

.meta {
  font-size: 12px;
  color: var(--color-text-secondary);
  line-height: 1.6;
}

/* 展开态样式 */
.expanded-view {
  position: absolute;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  background: var(--color-bg-panel);
  padding: 16px;
  z-index: 5;
}

.header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
  padding-bottom: 12px;
  border-bottom: 1px solid var(--color-border);
}

.close-btn {
  background: none;
  border: none;
  color: var(--color-text-secondary);
  font-size: 24px;
  cursor: pointer;
}

.tabs {
  display: flex;
  gap: 8px;
  margin-bottom: 16px;
  overflow-x: auto;
}

.tabs button {
  padding: 8px 16px;
  background: transparent;
  border: 1px solid var(--color-border);
  border-radius: 6px;
  color: var(--color-text-primary);
  cursor: pointer;
  white-space: nowrap;
}

.tabs button.active {
  background: var(--color-border);
  color: var(--color-bg-panel);
}

.content {
  flex: 1;
  overflow-y: auto;
}

/* 展开动画 */
.slide-enter-active,
.slide-leave-active {
  transition: transform var(--transition-normal);
}
.slide-enter-from,
.slide-leave-to {
  transform: translateX(-100%);
}
</style>