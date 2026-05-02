<template>
  <div v-if="store.modals.realm" class="modal-overlay" @click="store.closeModal('realm')">
    <div class="modal-box" @click.stop>
      <div class="modal-header">
        <h3 class="modal-title">🔮 境界详解</h3>
        <button class="close-btn" @click="store.closeModal('realm')">&times;</button>
      </div>
      <div class="modal-body">
        <h4 class="section-title">武者境界对照表</h4>
        <div class="realm-list">
          <div v-for="(r, i) in realms" :key="r.name" class="realm-item" :class="{ active: r.name === store.player.realm }">
            <div class="realm-header">
              <span class="realm-order">{{ i + 1 }}</span>
              <span class="realm-name">{{ r.name }}</span>
              <span v-if="r.name === store.player.realm" class="current-badge">当前</span>
            </div>
            <p class="realm-desc">{{ r.desc }}</p>
            <p class="realm-example"><span class="label">代表：</span>{{ r.example }}</p>
          </div>
        </div>

        <h4 class="section-title" style="margin-top: 24px;">武学等级对照表</h4>
        <div class="skill-level-list">
          <div v-for="sl in skillLevels" :key="sl.name" class="skill-level-item">
            <span class="level-name">{{ sl.name }}</span>
            <span class="level-desc">{{ sl.desc }}</span>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { useGameStore } from '@/stores/gameStore'
const store = useGameStore()

const realms = [
  { name: '外劲', desc: '基础体术阶段，依靠肌肉筋骨之力，力量远超常人。', example: '普通七玄门弟子' },
  { name: '内劲', desc: '产生内力，可外放攻击，以柔克刚。', example: '赵长老(混圆手)、马副门主(玄阴指)' },
  { name: '化劲', desc: '内力化为无形，借力打力，内力凝聚外放。', example: '灰衣人(二寸剑芒)' },
  { name: '先天', desc: '真气遍布全身，五感敏锐，凡俗武者巅峰。', example: '墨大夫、三位师叔祖' },
  { name: '天人', desc: '武道天花板，几乎超凡入圣，七玄门历史无此人。', example: '江湖传说' }
]

const skillLevels = [
  { name: '下乘', desc: '江湖好手可练，基础招式。如：长拳、野狼拳' },
  { name: '中乘', desc: '三流武者可练，中级招式。如：正阳劲、拂柳剑法' },
  { name: '上乘', desc: '二流武者可练，高级招式。如：眨眼剑法、罗烟步' },
  { name: '顶级', desc: '一流武者可练，精妙招式。如：金刚掌、狂蟒劲、风雷刀法' },
  { name: '传说', desc: '顶尖/传说武者可练，绝世秘籍。如：霸王甲、铁壁诀' }
]
</script>

<style scoped>
.section-title {
  color: #d97706;
  margin-bottom: 12px;
  font-size: 1rem;
  border-left: 3px solid #d97706;
  padding-left: 8px;
}
.realm-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}
.realm-item {
  border-left: 3px solid #444;
  padding: 12px 16px;
  background: #1a1a1a;
  border-radius: 0 6px 6px 0;
  transition: all 0.2s;
}
.realm-item.active {
  border-left-color: #fbbf24;
  background: rgba(251, 191, 36, 0.08);
}
.realm-header {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 6px;
}
.realm-order {
  width: 24px; height: 24px; background: #444; border-radius: 50%;
  display: flex; align-items: center; justify-content: center;
  font-size: 0.8rem; font-weight: bold; color: #aaa;
}
.realm-item.active .realm-order { background: #fbbf24; color: #000; }
.realm-name { font-size: 1.1rem; font-weight: bold; color: #e5e5e5; }
.current-badge {
  background: #fbbf24; color: #000; padding: 2px 8px; border-radius: 4px;
  font-size: 0.7rem; font-weight: bold;
}
.realm-desc { color: #a3a3a3; line-height: 1.5; margin-bottom: 4px; font-size: 0.95rem; }
.realm-example { font-size: 0.85rem; color: #666; }
.label { color: #888; }

.skill-level-list { display: flex; flex-direction: column; gap: 6px; }
.skill-level-item {
  display: flex; gap: 12px; padding: 10px 0; border-bottom: 1px solid #2a2a2a;
}
.level-name {
  font-weight: bold; color: #fbbf24; min-width: 50px;
}
.level-desc { color: #999; font-size: 0.9rem; line-height: 1.4; }

/* === 通用弹窗样式 === */
.modal-overlay {
  position: fixed; top: 0; left: 0; width: 100%; height: 100%;
  background: rgba(0,0,0,0.85); display: flex; justify-content: center; align-items: center; z-index: 1000;
}
.modal-box {
  background: #262626; border: 1px solid #555; border-radius: 10px;
  width: 90%; max-width: 600px; max-height: 80vh; display: flex; flex-direction: column; overflow: hidden;
}
.modal-header {
  padding: 15px 20px; border-bottom: 1px solid #444;
  display: flex; justify-content: space-between; align-items: center;
}
.modal-title { color: #d97706; margin: 0; }
.close-btn { background: none; border: none; color: #888; font-size: 24px; cursor: pointer; }
.close-btn:hover { color: #fff; }
.modal-body { padding: 20px; overflow-y: auto; }
</style>