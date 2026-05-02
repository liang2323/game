import { createRouter, createWebHistory } from 'vue-router'

const routes = [
    // ✅ 1. 根路径显示开始页面（用户首先看到的）
    {
        path: '/',
        name: 'start',
        component: () => import('@/views/StartView.vue')
    },

    // ✅ 2. 游戏主界面（点击"开始游戏"后进入）
    {
        path: '/game',
        name: 'game',
        component: () => import('@/views/GameView.vue')
    },

    // ✅ 3. 备用路径（可选，访问 /start 也能看到开始页）
    {
        path: '/start',
        name: 'start-alt',
        component: () => import('@/views/StartView.vue')
    },

    // 其他页面（保留备用）
    {
        path: '/battle',
        name: 'battle',
        component: () => import('@/views/BattleView.vue')
    },

    {
        path: '/map',
        name: 'map',
        component: () => import('@/views/MapView.vue')
    },

    {
        path: '/scene',
        name: 'scene',
        component: () => import('@/views/SceneView.vue')
    }
]

const router = createRouter({
    history: createWebHistory(),
    routes
})

export default router