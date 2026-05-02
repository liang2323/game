<template>
  <div class="battle-view">
    <!-- 黑色占位战斗背景 -->
    <div class="battle-bg" :style="{ backgroundImage: `url(${bgImage})` }">

      <!-- Canvas战斗渲染层（敌人/主角/特效） -->
      <BattleCanvas
          ref="canvasRef"
          :enemies="combatStore.enemies"
          :player="playerStore"
          @skillUsed="handleSkillUsed"
      />

    </div>

    <!-- 底部技能槽（动态注入） -->
    <SkillBar
        v-if="uiStore.showBottomBar"
        :skills="playerStore.skills"
        @useSkill="handleSkillUsed"
    />
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted } from 'vue'
import { useUIStore } from '@/stores/uiStore'
import { useCombatStore } from '@/stores/combatStore'
import { usePlayerStore } from '@/stores/playerStore'
import BattleCanvas from '@/components/canvas/BattleCanvas.vue'
import SkillBar from '@/components/ui/SkillBar.vue'

const uiStore = useUIStore()
const combatStore = useCombatStore()
const playerStore = usePlayerStore()
const canvasRef = ref(null)
const bgImage = ref('/assets/images/placeholders/bg_battle.png')

onMounted(() => {
  // 进入战斗时显示底部技能槽
  uiStore.showBottomBar = true
})

onUnmounted(() => {
  // 离开战斗时隐藏
  uiStore.showBottomBar = false
})

const handleSkillUsed = (skill) => {
  // 调用Canvas播放技能动画 + 结算逻辑
  canvasRef.value?.playSkillAnimation(skill)
}
</script>

<style scoped>
.battle-view {
  width: 100%;
  height: 100%;
  position: relative;
  display: flex;
  flex-direction: column;
}

.battle-bg {
  flex: 1;
  background-color: #000;  /* 黑色占位 */
  background-size: cover;
  background-position: center;
}

/* 底部技能槽占位高度 */
:deep(.skill-bar) {
  min-height: 120px;  /* 根据技能图标数量调整 */
}
</style>