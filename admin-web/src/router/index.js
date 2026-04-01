import { createRouter, createWebHistory } from 'vue-router';

const routes = [
  {
    path: '/login',
    name: 'Login',
    component: () => import('../views/Login.vue')
  },
  {
    path: '/business-login',
    name: 'BusinessLogin',
    component: () => import('../views/BusinessLogin.vue'),
    meta: { title: '商家登录' }
  },
  {
    path: '/',
    component: () => import('../views/Layout.vue'),
    redirect: '/dashboard',
    children: [
      {
        path: 'dashboard',
        name: 'Dashboard',
        component: () => import('../views/Dashboard.vue'),
        meta: { title: '数据概览' }
      },
      {
        path: 'attractions',
        name: 'Attractions',
        component: () => import('../views/Attractions.vue'),
        meta: { title: '景点管理' }
      },
      {
        path: 'hotels',
        name: 'Hotels',
        component: () => import('../views/Hotels.vue'),
        meta: { title: '酒店管理' }
      },
      {
        path: 'restaurants',
        name: 'Restaurants',
        component: () => import('../views/Restaurants.vue'),
        meta: { title: '餐饮管理' }
      },
      {
        path: 'orders',
        name: 'Orders',
        component: () => import('../views/Orders.vue'),
        meta: { title: '订单管理' }
      },
      {
        path: 'verify/manage',
        name: 'VerifyManage',
        component: () => import('../views/verify/VerifyManage.vue'),
        meta: { title: '核销管理' }
      },
      {
        path: 'verify/scanner',
        name: 'ScannerVerify',
        component: () => import('../views/verify/Scanner.vue'),
        meta: { title: '扫码核销' }
      },
      {
        path: 'verify/logs',
        name: 'VerifyLogs',
        component: () => import('../views/verify/VerifyLogs.vue'),
        meta: { title: '核销记录' }
      },
      {
        path: 'verify/staff',
        name: 'VerifierManage',
        component: () => import('../views/verify/VerifierManage.vue'),
        meta: { title: '核销员管理' }
      },
      {
        path: 'users',
        name: 'Users',
        component: () => import('../views/Users.vue'),
        meta: { title: '用户管理' }
      },
      {
        path: 'coupons',
        name: 'Coupons',
        component: () => import('../views/Coupons.vue'),
        meta: { title: '优惠券管理' }
      },
      {
        path: 'settings',
        name: 'Settings',
        component: () => import('../views/Settings.vue'),
        meta: { title: '系统设置' }
      },
      {
        path: 'roles',
        name: 'Roles',
        component: () => import('../views/system/Roles.vue'),
        meta: { title: '角色管理' }
      },
      {
        path: 'menus',
        name: 'Menus',
        component: () => import('../views/system/Menus.vue'),
        meta: { title: '菜单管理' }
      },
      {
        path: 'logs',
        name: 'Logs',
        component: () => import('../views/system/Logs.vue'),
        meta: { title: '操作日志' }
      },
      {
        path: 'announcements',
        name: 'Announcements',
        component: () => import('../views/system/Announcements.vue'),
        meta: { title: '通知公告' }
      },
      {
        path: 'reports',
        name: 'Reports',
        component: () => import('../views/system/Reports.vue'),
        meta: { title: '数据报表' }
      },
      {
        path: 'images',
        name: 'Images',
        component: () => import('../views/ImageManagement.vue'),
        meta: { title: '图片管理' }
      },
      {
        path: 'banners',
        name: 'Banners',
        component: () => import('../views/Banners.vue'),
        meta: { title: '轮播图管理' }
      },
      {
        path: 'hot-management',
        name: 'HotManagement',
        component: () => import('../views/HotManagement.vue'),
        meta: { title: '热门推荐管理' }
      },
      {
        path: 'verify-staff',
        name: 'VerifyStaff',
        component: () => import('../views/verification/Staff.vue'),
        meta: { title: '核销员管理' }
      },
      {
        path: 'verify-records',
        name: 'VerifyRecords',
        component: () => import('../views/verification/Records.vue'),
        meta: { title: '核销记录' }
      },
      {
        path: 'verify-stats',
        name: 'VerifyStats',
        component: () => import('../views/verification/Stats.vue'),
        meta: { title: '核销统计' }
      },
      {
        path: 'finance-income',
        name: 'FinanceIncome',
        component: () => import('../views/finance/Income.vue'),
        meta: { title: '收入报表' }
      },
      {
        path: 'finance-reconciliation',
        name: 'FinanceReconciliation',
        component: () => import('../views/finance/Reconciliation.vue'),
        meta: { title: '对账管理' }
      },
      {
        path: 'attraction-detail',
        name: 'AttractionDetail',
        component: () => import('../views/AttractionDetail.vue'),
        meta: { title: '景区详情' }
      },
      {
        path: 'attraction-ticket-types',
        name: 'AttractionTicketTypes',
        component: () => import('../views/AttractionTicketTypes.vue'),
        meta: { title: '票种管理' }
      },
      {
        path: 'attraction-inventory',
        name: 'AttractionInventory',
        component: () => import('../views/AttractionInventory.vue'),
        meta: { title: '库存管理' }
      },
      {
        path: 'hotel-detail',
        name: 'HotelDetail',
        component: () => import('../views/HotelDetail.vue'),
        meta: { title: '酒店详情' }
      },
      {
        path: 'hotel-room-types',
        name: 'HotelRoomTypes',
        component: () => import('../views/HotelRoomTypes.vue'),
        meta: { title: '房型管理' }
      },
      {
        path: 'hotel-price-settings',
        name: 'HotelPriceSettings',
        component: () => import('../views/HotelPriceSettings.vue'),
        meta: { title: '价格设置' }
      },
      {
        path: 'restaurant-menu',
        name: 'RestaurantMenu',
        component: () => import('../views/RestaurantMenu.vue'),
        meta: { title: '菜单管理' }
      },
      {
        path: 'restaurant-detail',
        name: 'RestaurantDetail',
        component: () => import('../views/RestaurantDetail.vue'),
        meta: { title: '餐饮详情' }
      },
      {
        path: 'order-detail',
        name: 'OrderDetail',
        component: () => import('../views/OrderDetail.vue'),
        meta: { title: '订单详情' }
      },
      {
        path: 'user-detail',
        name: 'UserDetail',
        component: () => import('../views/UserDetail.vue'),
        meta: { title: '用户详情' }
      },
      {
        path: 'business-dashboard',
        name: 'MerchantDashboard',
        component: () => import('../views/MerchantDashboard.vue'),
        meta: { title: '商家工作台' }
      },
      {
        path: 'business-users',
        name: 'BusinessUsers',
        component: () => import('../views/BusinessUsers.vue'),
        meta: { title: '商家用户管理', roles: ['admin'] }
      },
      // ============ TripStar AI旅行规划 ============
      {
        path: 'trip-planner',
        name: 'TripPlanner',
        component: () => import('../views/TripPlanner.vue'),
        meta: { title: 'AI旅行规划' }
      },
      {
        path: 'ai-flow-analysis',
        name: 'AIFlowAnalysis',
        component: () => import('../views/AIFlowAnalysis.vue'),
        meta: { title: 'AI客流分析' }
      }
    ]
  }
];

const router = createRouter({
  history: createWebHistory(),
  routes
});

router.beforeEach((to, from, next) => {
  const publicPaths = ['/login', '/business-login'];
  if (publicPaths.includes(to.path)) {
    next();
    return;
  }

  // 商家端路由使用 business_token
  if (to.path === '/business-dashboard' || to.path === '/business-users') {
    const businessToken = localStorage.getItem('business_token');
    if (!businessToken) {
      next('/business-login');
      return;
    }
    next();
    return;
  }

  // 平台管理路由使用 token
  if (to.path !== '/login') {
    const token = localStorage.getItem('token');
    if (!token) {
      next('/login');
      return;
    }
  }
  next();
});

export default router;
