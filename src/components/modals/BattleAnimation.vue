<template>
  <div class="battle-scene">
    <!-- 玩家：金黄色火柴人 -->
    <div class="fighter player" :class="{ 'attacking': store.currentAction === 'attack', 'blocking': store.currentAction === 'defend' }">
      <svg viewBox="0 0 100 150" class="fighter-svg">
        <circle cx="50" cy="20" r="12" fill="#fbbf24" stroke="#fff" stroke-width="2"/>
        <line x1="50" y1="32" x2="50" y2="80" stroke="#fbbf24" stroke-width="4" stroke-linecap="round"/>
        <line x1="50" y1="50" x2="25" y2="70" stroke="#fbbf24" stroke-width="4" stroke-linecap="round" class="arm-left"/>
        <line x1="50" y1="50" x2="75" y2="70" stroke="#fbbf24" stroke-width="4" stroke-linecap="round" class="arm-right"/>
        <line x1="50" y1="80" x2="35" y2="115" stroke="#fbbf24" stroke-width="4" stroke-linecap="round"/>
        <line x1="50" y1="80" x2="65" y2="115" stroke="#fbbf24" stroke-width="4" stroke-linecap="round"/>
      </svg>
    </div>

    <div class="vs-text">VS</div>

    <!-- 敌人：红色火柴人 -->
    <div class="fighter enemy" :class="{ 'hit': store.currentAction === 'hit' }">
      <svg viewBox="0 0 100 150" class="fighter-svg">
        <circle cx="50" cy="20" r="12" fill="#ef4444" stroke="#fff" stroke-width="2"/>
        <line x1="50" y1="32" x2="50" y2="80" stroke="#ef4444" stroke-width="4" stroke-linecap="round"/>
        <line x1="50" y1="50" x2="25" y2="70" stroke="#ef4444" stroke-width="4" stroke-linecap="round"/>
        <line x1="50" y1="50" x2="75" y2="70" stroke="#ef4444" stroke-width="4" stroke-linecap="round"/>
        <line x1="50" y1="80" x2="35" y2="115" stroke="#ef4444" stroke-width="4" stroke-linecap="round"/>
        <line x1="50" y1="80" x2="65" y2="115" stroke="#ef4444" stroke-width="4" stroke-linecap="round"/>
      </svg>
    </div>
  </div>
</template>

<script setup>
import { useGameStore } from '@/stores/gameStore'
const store = useGameStore()
</script>

<style scoped>
.battle-scene {
  display: flex;
  justify-content: space-around;
  align-items: center;
  padding: 20px;
  background: rgba(0,0,0,0.4);
  border-radius: 8px;
  margin-bottom: 16px;
  min-height: 180px;
  position: relative;
}

.fighter-svg {
  width: 120px;
  height: 180px;
  filter: drop-shadow(0 0 5px rgba(255,255,255,0.5));
}

.vs-text {
  font-size: 24px;
  font-weight: bold;
  color: #fff;
  text-shadow: 0 0 10px #f00;
}

/* 玩家攻击动画 */
.fighter.player.attacking .arm-right {
  animation: punch 0.2s ease-out;
}
@keyframes punch {
  0% { transform: rotate(0deg); }
  50% { transform: rotate(-90deg) translateX(20px); }
  100% { transform: rotate(0deg); }
}

/* 玩家格挡动画 */
.fighter.player.blocking .arm-left,
.fighter.player.blocking .arm-right {
  animation: block 0.2s ease-out;
}
@keyframes block {
  0% { transform: rotate(0deg); }
  50% { transform: rotate(-45deg); }
  100% { transform: rotate(0deg); }
}

/* 敌人受击动画 */
.fighter.enemy.hit {
  animation: hit 0.3s ease-out;
}
@keyframes hit {
  0% { transform: translateX(0); }
  20% { transform: translateX(-10px) rotate(-10deg); }
  40% { transform: translateX(10px) rotate(10deg); }
  60% { transform: translateX(-10px); }
  80% { transform: translateX(5px); }
  100% { transform: translateX(0); }
}
</style>