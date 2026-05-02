<template>
  <div class="game-layout">
    <!-- 左侧人物面板（折叠/展开） -->
    <LeftPanel
        :collapsed="uiStore.isPanelCollapsed"
        @toggle="uiStore.togglePanel"
        @close="uiStore.collapsePanel"
    />

    <!-- 中央主视图（横屏画布） -->
    <main class="main-view">
      <!-- 动态路由视图：SceneView / BattleView / MapView -->
      <RouterView v-slot="{ Component }">
        <transition name="fade" mode="out-in">
          <component :is="Component" :key="$route.fullPath" />
        </transition>
      </RouterView>
    </main>

    <!-- 右侧返回角标 -->
    <ReturnButton @click="handleReturn" />

    <!-- 底部动态区域（战斗时注入技能槽） -->
    <div v-if="uiStore.showBottomBar" class="bottom-bar">
      <slot name="bottomBar"></slot>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { useRouter } from 'vue-router'
import { useUIStore } from '@/stores/uiStore'
import LeftPanel from '@/components/layout/LeftPanel.vue'
import ReturnButton from '@/components/layout/ReturnButton.vue'

const router = useRouter()
const uiStore = useUIStore()

const handleReturn = () => {
  // 路由回退逻辑：场景→大地图→上一级
  if (router.options.history.state.back) {
    router.back()
  } else {
    // 默认回大地图
    router.push({ name: 'map' })
  }
}
</script>

<style scoped>
.game-layout {
  display: grid;
  grid-template-columns: auto 1fr auto;  /* 左面板 | 中央画布 | 右按钮 */
  grid-template-rows: 1fr auto;           /* 主视图 | 底部栏 */
  width: 100vw;
  height: 100vh;
  background: var(--color-bg-primary);
  overflow: hidden;
}

/* 左侧面板：折叠时占120px，展开时320px */
:deep(.left-panel) {
  grid-column: 1;
  grid-row: 1;
  width: v-bind('uiStore.isPanelCollapsed ? "var(--width-left-panel-collapsed)" : "var(--width-left-panel-expanded)"');
  transition: width var(--transition-normal);
  z-index: 10;
}

/* 中央主视图：横屏铺满剩余空间 */
.main-view {
  grid-column: 2;
  grid-row: 1;
  position: relative;
  overflow: hidden;
}

/* 右侧返回按钮 */
:deep(.return-button) {
  grid-column: 3;
  grid-row: 1;
  justify-self: end;
  align-self: start;
  margin: 20px;
  z-index: 20;
}

/* 底部动态栏：默认高度0，战斗时注入内容后自动撑开 */
.bottom-bar {
  grid-column: 2;
  grid-row: 2;
  min-height: var(--height-bottom-bar);
  transition: min-height var(--transition-normal);
}

/* 视图切换淡入淡出 */
.fade-enter-active,
.fade-leave-active {
  transition: opacity var(--transition-normal);
}
.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}
</style>