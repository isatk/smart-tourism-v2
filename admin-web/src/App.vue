<template>
  <router-view />
</template>

<script>
export default {
  name: 'App'
};
</script>

<style>
/* 全局样式变量 */
@import './assets/styles/variables.css';
@import './assets/styles/admin.css';

/* 全局基础重置 */
* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

html, body, #app {
  height: 100%;
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
  font-size: 14px;
  line-height: 1.5;
  -webkit-font-smoothing: antialiased;
}

/* Element Plus 全局覆盖 */
.el-header {
  background: var(--bg-secondary) !important;
  box-shadow: var(--shadow-sm) !important;
  border-bottom: 1px solid var(--border-color);
  display: flex !important;
  justify-content: space-between !important;
  align-items: center !important;
  padding: 0 24px !important;
}

.el-container {
  height: 100%;
}

.el-aside {
  background: var(--bg-secondary) !important;
  border-right: 1px solid var(--border-color);
  transition: width var(--transition-normal);
}

.el-main {
  background: var(--bg-primary) !important;
  padding: 0 !important;
}

/* Element Plus 按钮主题色覆盖 */
.el-button--primary {
  --el-button-bg-color: var(--primary-color);
  --el-button-border-color: var(--primary-color);
  --el-button-hover-bg-color: var(--primary-light);
  --el-button-hover-border-color: var(--primary-light);
  --el-button-active-bg-color: var(--primary-dark);
  --el-button-active-border-color: var(--primary-dark);
}

/* Element Plus 输入框覆盖 */
.el-input__wrapper {
  box-shadow: none !important;
  border: 1px solid var(--border-color);
  border-radius: var(--radius-md);
  transition: border-color var(--transition-fast), box-shadow var(--transition-fast);
}

.el-input__wrapper:hover,
.el-input__wrapper.is-focus {
  border-color: var(--primary-color);
  box-shadow: 0 0 0 3px var(--primary-alpha-10) !important;
}

/* Element Plus select 覆盖 */
.el-select .el-input__wrapper {
  border-radius: var(--radius-md);
}

/* Element Plus 表格覆盖 */
.el-table {
  --el-table-border-color: var(--border-color);
  --el-table-header-bg-color: var(--bg-primary);
  --el-table-header-text-color: var(--text-secondary);
  --el-table-row-hover-bg-color: var(--bg-hover);
  border-radius: var(--radius-md);
  overflow: hidden;
}

.el-table th.el-table__cell {
  font-weight: 600;
  font-size: 12px;
  text-transform: uppercase;
  letter-spacing: 0.5px;
}

.el-table .cell {
  padding-left: 20px;
  padding-right: 20px;
}

/* Element Plus 分页覆盖 */
.el-pagination {
  --el-pagination-button-bg-color: var(--bg-secondary);
}

.el-pagination.is-background .el-pager li:not(.is-disabled).is-active {
  background-color: var(--primary-color);
}

/* Element Plus 卡片覆盖 */
.el-card {
  --el-card-border-radius: var(--radius-lg);
  border: 1px solid var(--border-light);
  box-shadow: var(--shadow-sm);
}

/* Element Plus 弹窗覆盖 */
.el-dialog {
  border-radius: var(--radius-lg);
}

/* Element Plus 标签 */
.el-tag {
  border-radius: 20px;
}

/* Element Plus 评分 */
.el-rate__icon {
  font-size: 18px;
}
</style>
