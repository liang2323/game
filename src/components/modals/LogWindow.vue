<template>
  <div ref="logBox" style="flex:1; background:#00000033; border:1px solid #444; padding:12px; overflow-y:auto; font-family:monospace; font-size:0.85rem; line-height:1.5; border-radius:6px;">
    <div v-for="(log, i) in store.logs" :key="i" :class="['log-entry', log.type]">{{ log.text }}</div>
  </div>
</template>
<script setup>
import { ref, watch } from 'vue'
import { useGameStore } from '@/stores/gameStore'
const store = useGameStore()
const logBox = ref(null)
watch(() => store.logs.length, () => { if(logBox.value) logBox.value.scrollTop = logBox.value.scrollHeight })
</script>
<style scoped>
.log-entry { margin-bottom:4px; }
.log-entry.combat { color:#fca5a5; } .log-entry.gain { color:#86efac; } .log-entry.info { color:#93c5fd; }
</style>