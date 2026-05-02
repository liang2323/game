<template>
  <RouterView />
</template>

<script setup>
// 根组件不需要任何逻辑，只负责挂载路由
</script>

<style>
/* 全局样式重置 */
* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}
body {
  background: #0a0a0a;
  color: #fff;
  font-family: sans-serif;
  overflow: hidden; /* 防止出现滚动条 */
}
</style>