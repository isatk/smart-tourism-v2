<template>
  <el-container class="admin-layout">
    <!-- 侧边栏 -->
    <el-aside :width="isCollapse ? '72px' : '220px'" class="sidebar">
      <!-- Logo 区域 -->
      <div class="sidebar-header">
        <div class="logo" :class="{ collapsed: isCollapse }">
          <svg width="36" height="36" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
            <rect width="48" height="48" rx="12" fill="#006767"/>
            <path d="M24 12L28 20H36L30 26L32 34L24 28L16 34L18 26L12 20H20L24 12Z" fill="white"/>
          </svg>
          <span v-show="!isCollapse" class="logo-text">智游随行</span>
        </div>
        <button class="collapse-btn" @click="isCollapse = !isCollapse">
          <el-icon :size="18">
            <component :is="isCollapse ? 'DArrowRight' : 'DArrowLeft'" />
          </el-icon>
        </button>
      </div>

      <!-- 导航菜单 -->
      <el-menu
        :default-active="activeMenu"
        :collapse="isCollapse"
        class="sidebar-menu"
        background-color="transparent"
        text-color="#64748B"
        active-text-color="#006767"
        :unique-opened="true"
        router
      >
        <el-menu-item index="/dashboard">
          <el-icon><Odometer /></el-icon>
          <template #title>数据概览</template>
        </el-menu-item>

        <el-sub-menu index="content">
          <template #title>
            <el-icon><Document /></el-icon>
            <span>内容管理</span>
          </template>
          <el-sub-menu index="attractions" popper-class="submenu-padding">
            <template #title>景点管理</template>
            <el-menu-item index="/attractions">景点列表</el-menu-item>
            <el-menu-item index="/attraction-ticket-types">票种管理</el-menu-item>
            <el-menu-item index="/attraction-inventory">库存管理</el-menu-item>
          </el-sub-menu>
          <el-sub-menu index="hotels-sub" popper-class="submenu-padding">
            <template #title>酒店管理</template>
            <el-menu-item index="/hotels">酒店列表</el-menu-item>
            <el-menu-item index="/hotel-room-types">房型管理</el-menu-item>
            <el-menu-item index="/hotel-price-settings">价格设置</el-menu-item>
          </el-sub-menu>
          <el-sub-menu index="restaurants-sub" popper-class="submenu-padding">
            <template #title>餐饮管理</template>
            <el-menu-item index="/restaurants">餐厅列表</el-menu-item>
            <el-menu-item index="/restaurant-menu">菜单管理</el-menu-item>
          </el-sub-menu>
          <el-menu-item index="/hot-management">热门推荐</el-menu-item>
          <el-menu-item index="/images">图片管理</el-menu-item>
          <el-menu-item index="/banners">轮播图管理</el-menu-item>
        </el-sub-menu>

        <el-menu-item index="/orders">
          <el-icon><Tickets /></el-icon>
          <template #title>订单管理</template>
        </el-menu-item>

        <el-sub-menu index="verify">
          <template #title>
            <el-icon><CircleCheck /></el-icon>
            <span>核销管理</span>
          </template>
          <el-menu-item index="/verify/manage">核销管理</el-menu-item>
          <el-menu-item index="/verify/scanner">扫码核销</el-menu-item>
          <el-menu-item index="/verify/staff">核销员管理</el-menu-item>
          <el-menu-item index="/verify/logs">核销记录</el-menu-item>
          <el-menu-item index="/verify/stats">核销统计</el-menu-item>
        </el-sub-menu>

        <el-menu-item index="/users">
          <el-icon><User /></el-icon>
          <template #title>用户管理</template>
        </el-menu-item>

        <el-menu-item index="/coupons">
          <el-icon><Tickets /></el-icon>
          <template #title>优惠券管理</template>
        </el-menu-item>

        <el-menu-item index="/reports">
          <el-icon><DataAnalysis /></el-icon>
          <template #title>数据报表</template>
        </el-menu-item>

        <el-sub-menu index="finance">
          <template #title>
            <el-icon><Money /></el-icon>
            <span>财务管理</span>
          </template>
          <el-menu-item index="/finance-income">收入报表</el-menu-item>
          <el-menu-item index="/finance-reconciliation">对账管理</el-menu-item>
        </el-sub-menu>

        <el-sub-menu index="business">
          <template #title>
            <el-icon><Shop /></el-icon>
            <span>商家管理</span>
          </template>
          <el-menu-item index="/business-dashboard">商家工作台</el-menu-item>
          <el-menu-item index="/business-users">商家用户</el-menu-item>
        </el-sub-menu>

        <el-sub-menu index="system">
          <template #title>
            <el-icon><Setting /></el-icon>
            <span>系统管理</span>
          </template>
          <el-menu-item index="/announcements">通知公告</el-menu-item>
          <el-menu-item index="/roles">角色管理</el-menu-item>
          <el-menu-item index="/menus">菜单管理</el-menu-item>
          <el-menu-item index="/logs">操作日志</el-menu-item>
        </el-sub-menu>
      </el-menu>

      <!-- 侧边栏底部用户信息 -->
      <div class="sidebar-footer">
        <div class="user-info" :class="{ collapsed: isCollapse }">
          <div class="user-avatar">
            <el-icon :size="18"><UserFilled /></el-icon>
          </div>
          <div class="user-meta" v-show="!isCollapse">
            <div class="user-name">{{ username }}</div>
            <div class="user-role">超级管理员</div>
          </div>
        </div>
        <el-button
          v-show="!isCollapse"
          class="logout-btn"
          text
          type="danger"
          @click="handleLogout"
          title="退出登录"
        >
          <el-icon :size="16"><SwitchButton /></el-icon>
        </el-button>
      </div>
    </el-aside>

    <!-- 主内容区 -->
    <el-container :class="{ 'sidebar-collapsed': isCollapse }">
      <!-- 顶部 Header -->
      <el-header height="64px" class="main-header">
        <div class="header-left">
          <h2 class="page-title">{{ pageTitle }}</h2>
        </div>
        <div class="header-right">
          <el-button text @click="$router.push('/')" title="返回首页">
            <el-icon :size="20"><HomeFilled /></el-icon>
          </el-button>
          <el-badge :value="3" :max="99" class="badge-item">
            <el-button text>
              <el-icon :size="20"><Bell /></el-icon>
            </el-button>
          </el-badge>
          <el-dropdown @command="handleCommand" trigger="click">
            <span class="user-info-btn">
              <el-avatar :size="36" style="background: linear-gradient(135deg, #006767, #008B8B);">
                <el-icon :size="18"><UserFilled /></el-icon>
              </el-avatar>
              <span class="username">{{ username }}</span>
              <el-icon :size="14"><ArrowDown /></el-icon>
            </span>
            <template #dropdown>
              <el-dropdown-menu>
                <el-dropdown-item command="profile">个人中心</el-dropdown-item>
                <el-dropdown-item command="settings">系统设置</el-dropdown-item>
                <el-dropdown-item command="logout" divided style="color: var(--danger-color)">
                  <el-icon><SwitchButton /></el-icon> 退出登录
                </el-dropdown-item>
              </el-dropdown-menu>
            </template>
          </el-dropdown>
        </div>
      </el-header>

      <!-- 页面内容 -->
      <el-main class="main-content">
        <router-view />
      </el-main>
    </el-container>
  </el-container>
</template>

<script>
import { useRoute, useRouter } from 'vue-router';
import { computed, ref, watch } from 'vue';

export default {
  name: 'Layout',
  setup() {
    const route = useRoute();
    const router = useRouter();
    const isCollapse = ref(false);
    const username = localStorage.getItem('username') || '管理员';

    const activeMenu = computed(() => route.path);

    // 根据路由计算页面标题
    const routeTitleMap = {
      '/dashboard': '数据概览',
      '/attractions': '景点管理',
      '/attraction-ticket-types': '票种管理',
      '/attraction-inventory': '库存管理',
      '/hotels': '酒店管理',
      '/hotel-room-types': '房型管理',
      '/hotel-price-settings': '价格设置',
      '/restaurants': '餐厅管理',
      '/restaurant-menu': '菜单管理',
      '/hot-management': '热门推荐',
      '/images': '图片管理',
      '/banners': '轮播图管理',
      '/orders': '订单管理',
      '/verify/manage': '核销管理',
      '/verify/scanner': '扫码核销',
      '/verify/staff': '核销员管理',
      '/verify/logs': '核销记录',
      '/verify/stats': '核销统计',
      '/users': '用户管理',
      '/coupons': '优惠券管理',
      '/reports': '数据报表',
      '/finance-income': '收入报表',
      '/finance-reconciliation': '对账管理',
      '/business-dashboard': '商家工作台',
      '/business-users': '商家用户',
      '/announcements': '通知公告',
      '/roles': '角色管理',
      '/menus': '菜单管理',
      '/logs': '操作日志',
      '/settings': '系统设置',
    };

    const pageTitle = computed(() => {
      return routeTitleMap[route.path] || '管理后台';
    });

    const handleCommand = (command) => {
      if (command === 'logout') {
        handleLogout();
      } else if (command === 'profile') {
        router.push('/profile');
      } else if (command === 'settings') {
        router.push('/settings');
      }
    };

    const handleLogout = () => {
      localStorage.removeItem('token');
      localStorage.removeItem('username');
      router.push('/login');
    };

    return {
      isCollapse,
      username,
      activeMenu,
      pageTitle,
      handleCommand,
      handleLogout
    };
  }
};
</script>

<style scoped>
/* ---- 整体布局 ---- */
.admin-layout {
  display: flex;
  min-height: 100vh;
}

/* 主容器需要为侧边栏留出空间 */
.admin-layout > .el-container {
  margin-left: 220px;
  transition: margin-left 0.25s ease;
}

/* 折叠时调整边距 */
.admin-layout > .el-container.sidebar-collapsed {
  margin-left: 72px;
}

/* ---- 侧边栏 ---- */
.sidebar {
  background: var(--bg-secondary) !important;
  border-right: 1px solid var(--border-color);
  display: flex;
  flex-direction: column;
  position: fixed;
  height: 100vh;
  z-index: 100;
  transition: width 0.25s ease;
  overflow: hidden;
}

/* ---- Logo 区域 ---- */
.sidebar-header {
  padding: 16px;
  border-bottom: 1px solid var(--border-color);
  display: flex;
  align-items: center;
  justify-content: space-between;
  height: 64px;
  flex-shrink: 0;
}

.logo {
  display: flex;
  align-items: center;
  gap: 10px;
  overflow: hidden;
  transition: all 0.25s ease;
}

.logo.collapsed {
  justify-content: center;
}

.logo svg {
  flex-shrink: 0;
  border-radius: 10px;
}

.logo-text {
  font-size: 17px;
  font-weight: 700;
  color: var(--text-primary);
  white-space: nowrap;
}

.collapse-btn {
  width: 28px;
  height: 28px;
  border: none;
  background: var(--bg-primary);
  border-radius: var(--radius-sm);
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  color: var(--text-secondary);
  transition: all 0.2s;
  flex-shrink: 0;
}

.collapse-btn:hover {
  background: var(--primary-alpha-10);
  color: var(--primary-color);
}

/* ---- 菜单 ---- */
.sidebar-menu {
  flex: 1;
  overflow-y: auto;
  overflow-x: hidden;
  border-right: none !important;
  padding: 8px;
}

.sidebar-menu:not(.el-menu--collapse) {
  width: 100%;
}

.el-menu--collapse .el-menu-item {
  padding-left: 24px !important;
  padding-right: 24px;
  justify-content: center;
}

.el-menu-item,
.el-sub-menu__title {
  height: 44px;
  line-height: 44px;
  border-radius: var(--radius-md);
  margin-bottom: 2px;
  transition: all 0.2s;
}

.el-menu-item:hover,
.el-sub-menu__title:hover {
  background: var(--bg-hover) !important;
}

.el-menu-item.is-active {
  background: var(--primary-alpha-10) !important;
  color: var(--primary-color) !important;
}

.el-menu-item.is-active::before {
  content: '';
  position: absolute;
  left: 0;
  top: 8px;
  bottom: 8px;
  width: 3px;
  background: var(--primary-color);
  border-radius: 0 3px 3px 0;
}

.el-sub-menu .el-menu-item {
  height: 40px;
  line-height: 40px;
  font-size: 13px;
}

/* ---- 侧边栏底部 ---- */
.sidebar-footer {
  padding: 12px 16px;
  border-top: 1px solid var(--border-color);
  display: flex;
  align-items: center;
  justify-content: space-between;
  flex-shrink: 0;
  background: var(--bg-secondary);
}

.user-info {
  display: flex;
  align-items: center;
  gap: 10px;
  overflow: hidden;
  transition: all 0.25s ease;
}

.user-info.collapsed {
  justify-content: center;
}

.user-avatar {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  background: linear-gradient(135deg, var(--primary-color), var(--primary-light));
  display: flex;
  align-items: center;
  justify-content: center;
  color: white;
  flex-shrink: 0;
}

.user-meta {
  overflow: hidden;
}

.user-name {
  font-size: 13px;
  font-weight: 600;
  color: var(--text-primary);
  white-space: nowrap;
}

.user-role {
  font-size: 11px;
  color: var(--text-muted);
  white-space: nowrap;
}

.logout-btn {
  padding: 6px !important;
  flex-shrink: 0;
}

/* ---- 主 Header ---- */
.main-header {
  background: var(--bg-secondary) !important;
  border-bottom: 1px solid var(--border-color);
  display: flex !important;
  justify-content: space-between !important;
  align-items: center !important;
  padding: 0 24px !important;
  position: sticky;
  top: 0;
  z-index: 50;
  height: 64px !important;
  box-shadow: var(--shadow-sm);
}

.header-left {
  display: flex;
  align-items: center;
}

.page-title {
  font-size: 18px;
  font-weight: 600;
  color: var(--text-primary);
}

.header-right {
  display: flex;
  align-items: center;
  gap: 8px;
}

.badge-item {
  margin-top: 0;
}

.user-info-btn {
  display: flex;
  align-items: center;
  gap: 8px;
  cursor: pointer;
  padding: 4px 8px;
  border-radius: var(--radius-md);
  transition: background var(--transition-fast);
}

.user-info-btn:hover {
  background: var(--bg-primary);
}

.username {
  font-size: 14px;
  font-weight: 500;
  color: var(--text-primary);
}

/* ---- 主内容区 ---- */
.main-content {
  background: var(--bg-primary) !important;
  padding: 24px !important;
  min-height: calc(100vh - 64px);
}
</style>
