<template>
  <div class="start-screen">
    <!-- 动态背景 -->
    <div class="bg-animation">
      <div class="stars"></div>
      <div class="mountains">
        <div class="mountain mountain-1"></div>
        <div class="mountain mountain-2"></div>
        <div class="mountain mountain-3"></div>
      </div>
      <div class="fog fog-1"></div>
      <div class="fog fog-2"></div>
    </div>

    <!-- 主内容 -->
    <div class="content">
      <div class="title-container">
        <h1 class="main-title">
          <span class="char char-1">凡</span>
          <span class="char char-2">人</span>
          <span class="divider">✦</span>
          <span class="char char-3">修</span>
          <span class="char char-4">仙</span>
          <span class="char char-5">传</span>
        </h1>
        <p class="subtitle">七玄门篇</p>
        <div class="version-badge">v3.0 宗门完整版</div>
      </div>

      <div class="action-area">
        <button class="start-btn" @click="startGame">
          <span class="btn-text">✨ 开始修仙之旅 ✨</span>
          <span class="btn-glow"></span>
        </button>

        <div class="tips">
          <p class="tip-item">🎮 踏上从凡人到仙人的修仙之路</p>
          <p class="tip-item">⚔️ 炼体·筑基·结丹·元婴·化神</p>
          <p class="tip-item">🏯 加入七玄门，修炼绝世武学</p>
        </div>
      </div>

      <div class="footer">
        <p>© 2025 凡人修仙传 · 七玄门</p>
      </div>
    </div>
  </div>
</template>

<script setup>
import { useRouter } from 'vue-router'
const router = useRouter()

const startGame = () => {
  document.querySelector('.start-screen').classList.add('fade-out')
  setTimeout(() => {
    router.push('/game')
  }, 500)
}
</script>

<style scoped>
.start-screen {
  position: fixed;
  top: 0; left: 0;
  width: 100vw; height: 100vh;
  background: linear-gradient(180deg, #0a0a1a 0%, #1a1a3a 50%, #0f0f2a 100%);
  display: flex;
  justify-content: center;
  align-items: center;
  overflow: hidden;
  z-index: 2000;
  transition: opacity 0.5s;
}

.start-screen.fade-out {
  opacity: 0;
  pointer-events: none;
}

/* 背景动画 */
.bg-animation {
  position: absolute;
  width: 100%; height: 100%;
  overflow: hidden;
}

.stars {
  position: absolute;
  width: 100%; height: 100%;
  background-image:
      radial-gradient(2px 2px at 20% 30%, rgba(255,255,255,0.8), transparent),
      radial-gradient(2px 2px at 60% 70%, rgba(255,255,255,0.6), transparent),
      radial-gradient(1px 1px at 50% 50%, rgba(255,255,255,0.9), transparent),
      radial-gradient(1px 1px at 80% 10%, rgba(255,255,255,0.7), transparent);
  background-size: 200% 200%;
  animation: starsMove 20s ease-in-out infinite;
}

@keyframes starsMove {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(-20px); }
}

.mountains {
  position: absolute;
  bottom: 0; left: 0; right: 0;
  height: 40%;
  display: flex;
  align-items: flex-end;
}

.mountain {
  position: absolute;
  bottom: 0;
  background: linear-gradient(to top, rgba(26,26,58,0.8), transparent);
  clip-path: polygon(50% 0%, 0% 100%, 100% 100%);
}

.mountain-1 { left: 10%; width: 40%; height: 60%; }
.mountain-2 { left: 40%; width: 35%; height: 50%; z-index: 2; }
.mountain-3 { left: 70%; width: 30%; height: 40%; }

.fog {
  position: absolute;
  bottom: 0; left: 0; right: 0;
  height: 30%;
  background: linear-gradient(to top, rgba(15,15,42,0.6), transparent);
  filter: blur(20px);
  animation: fogMove 15s ease-in-out infinite;
}

.fog-2 { animation-delay: -7s; }

@keyframes fogMove {
  0%, 100% { transform: translateX(0); }
  50% { transform: translateX(30px); }
}

/* 主内容 */
.content {
  text-align: center;
  z-index: 10;
  padding: 20px;
  max-width: 800px;
}

.title-container {
  margin-bottom: 60px;
}

.main-title {
  font-size: 4.5rem;
  font-weight: bold;
  color: #fbbf24;
  text-shadow: 0 0 30px rgba(251,191,36,0.8), 0 0 60px rgba(251,191,36,0.4);
  letter-spacing: 12px;
  margin-bottom: 16px;
  animation: titleGlow 3s ease-in-out infinite;
}

@keyframes titleGlow {
  0%, 100% { text-shadow: 0 0 30px rgba(251,191,36,0.8); }
  50% { text-shadow: 0 0 50px rgba(251,191,36,1), 0 0 80px rgba(251,191,36,0.6); }
}

.char {
  display: inline-block;
  animation: charFloat 2.5s ease-in-out infinite;
}

.char-1 { animation-delay: 0s; }
.char-2 { animation-delay: 0.1s; }
.char-3 { animation-delay: 0.2s; }
.char-4 { animation-delay: 0.3s; }
.char-5 { animation-delay: 0.4s; }

@keyframes charFloat {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(-8px); }
}

.divider {
  color: #666;
  margin: 0 15px;
  font-size: 2rem;
}

.subtitle {
  font-size: 2rem;
  color: #e5e5e5;
  margin: 12px 0;
  letter-spacing: 8px;
}

.version-badge {
  display: inline-block;
  background: rgba(251,191,36,0.2);
  border: 1px solid #fbbf24;
  color: #fbbf24;
  padding: 6px 20px;
  border-radius: 20px;
  font-size: 0.9rem;
  margin-top: 20px;
}

/* 开始按钮 */
.action-area {
  margin: 40px 0;
}

.start-btn {
  position: relative;
  background: linear-gradient(135deg, #78350f, #92400e, #78350f);
  background-size: 200% 200%;
  border: 2px solid #fbbf24;
  border-radius: 16px;
  padding: 24px 80px;
  font-size: 1.4rem;
  font-weight: bold;
  color: #fde68a;
  cursor: pointer;
  overflow: hidden;
  transition: all 0.3s;
  box-shadow: 0 0 30px rgba(251,191,36,0.4);
  animation: btnGradient 3s ease infinite, btnPulse 2s ease infinite;
}

@keyframes btnGradient {
  0% { background-position: 0% 50%; }
  50% { background-position: 100% 50%; }
  100% { background-position: 0% 50%; }
}

@keyframes btnPulse {
  0%, 100% { box-shadow: 0 0 30px rgba(251,191,36,0.4); }
  50% { box-shadow: 0 0 50px rgba(251,191,36,0.8), 0 0 80px rgba(251,191,36,0.4); }
}

.start-btn:hover {
  transform: scale(1.05);
  box-shadow: 0 0 60px rgba(251,191,36,0.8);
}

.start-btn:active {
  transform: scale(0.98);
}

.btn-glow {
  position: absolute;
  top: -50%; left: -50%;
  width: 200%; height: 200%;
  background: radial-gradient(circle, rgba(251,191,36,0.3) 0%, transparent 70%);
  animation: glowRotate 4s linear infinite;
  pointer-events: none;
}

@keyframes glowRotate {
  from { transform: rotate(0deg); }
  to { transform: rotate(360deg); }
}

/* 提示文字 */
.tips {
  margin-top: 40px;
  color: #888;
  font-size: 1rem;
  line-height: 2;
}

.tip-item {
  margin: 8px 0;
  opacity: 0;
  animation: tipFadeIn 0.8s ease forwards;
}

.tip-item:nth-child(1) { animation-delay: 0.2s; }
.tip-item:nth-child(2) { animation-delay: 0.4s; }
.tip-item:nth-child(3) { animation-delay: 0.6s; }

@keyframes tipFadeIn {
  to { opacity: 1; }
}

/* 底部 */
.footer {
  position: absolute;
  bottom: 20px;
  width: 100%;
  text-align: center;
  color: #555;
  font-size: 0.85rem;
}
</style>