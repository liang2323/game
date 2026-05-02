// src/stores/uiStore.js
import { defineStore } from 'pinia'

export const useUIStore = defineStore('ui', {
    state: () => ({
        // 左侧面板折叠状态
        isPanelCollapsed: true,

        // 底部栏显示状态（战斗时注入技能槽）
        showBottomBar: false,

        // 当前视图类型：'scene' | 'battle' | 'map'
        currentView: 'scene',

        // 面板栈（支持多层面板叠加）
        panelStack: []
    }),

    actions: {
        togglePanel() {
            this.isPanelCollapsed = !this.isPanelCollapsed
        },

        collapsePanel() {
            this.isPanelCollapsed = true
        },

        setView(view) {
            this.currentView = view
            // 视图切换时自动折叠面板
            if (view !== 'scene') this.collapsePanel()
        },

        openPanel(panelId) {
            if (!this.panelStack.includes(panelId)) {
                this.panelStack.push(panelId)
            }
        },

        closePanel(panelId) {
            const index = this.panelStack.indexOf(panelId)
            if (index > -1) this.panelStack.splice(index, 1)
        }
    }
})