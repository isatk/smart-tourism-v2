<template>
  <div class="merchant-dashboard">
    <!-- 商家信息卡片 -->
    <el-card class="info-card" shadow="hover">
      <div class="merchant-info">
        <div class="merchant-avatar">
          <el-avatar :size="60" icon="UserFilled" />
        </div>
        <div class="merchant-detail">
          <h3>{{ profile.businessName || '商家名称' }}</h3>
          <p class="merchant-type">
            <el-tag :type="typeTagType" size="small">{{ profile.typeName }}</el-tag>
          </p>
          <p class="merchant-meta">
            <span>账号：{{ profile.username }}</span>
            <span v-if="profile.phone">手机：{{ profile.phone }}</span>
          </p>
        </div>
        <div class="merchant-stats">
          <div class="stat-item">
            <span class="stat-num">{{ stats.totalOrders }}</span>
            <span class="stat-label">总订单</span>
          </div>
          <div class="stat-item">
            <span class="stat-num">¥{{ stats.totalRevenue }}</span>
            <span class="stat-label">总收入</span>
          </div>
        </div>
      </div>
    </el-card>

    <!-- 快捷功能 -->
    <el-row :gutter="20" class="quick-actions">
      <el-col :span="6" v-for="action in quickActions" :key="action.key">
        <el-card class="action-card" shadow="hover" @click="handleAction(action)">
          <el-icon :size="32" :color="action.color">
            <component :is="action.icon" />
          </el-icon>
          <p>{{ action.label }}</p>
        </el-card>
      </el-col>
    </el-row>

    <!-- 订单列表 -->
    <el-card class="orders-card">
      <template #header>
        <div class="card-header">
          <span>我的订单</span>
          <div class="header-right">
            <el-select v-model="queryParams.status" placeholder="订单状态" size="small" clearable style="width: 120px; margin-right: 10px" @change="loadOrders">
              <el-option label="全部" value="" />
              <el-option label="待支付" value="pending" />
              <el-option label="已支付" value="paid" />
              <el-option label="已核销" value="used" />
              <el-option label="已退款" value="refunded" />
            </el-select>
            <el-input v-model="queryParams.keyword" placeholder="搜索订单号/联系人" size="small" clearable style="width: 180px; margin-right: 10px" @change="loadOrders" />
            <el-button type="primary" size="small" @click="loadOrders">刷新</el-button>
          </div>
        </div>
      </template>

      <el-table :data="orders" v-loading="loading" stripe>
        <el-table-column prop="order_no" label="订单号" width="180" />
        <el-table-column prop="item_name" label="商品名称" min-width="150" />
        <el-table-column prop="contact_name" label="联系人" width="100" />
        <el-table-column prop="contact_phone" label="联系电话" width="120" />
        <el-table-column prop="quantity" label="数量" width="70" align="center" />
        <el-table-column prop="actual_price" label="实付金额" width="100" align="center">
          <template #default="{ row }">¥{{ row.actual_price }}</template>
        </el-table-column>
        <el-table-column prop="visit_date" label="游玩/入住日期" width="120" />
        <el-table-column prop="status" label="状态" width="100" align="center">
          <template #default="{ row }">
            <el-tag :type="statusType(row.status)">{{ statusText(row.status) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="create_time" label="下单时间" width="160" />
        <el-table-column label="操作" width="150" fixed="right">
          <template #default="{ row }">
            <el-button link type="success" size="small" v-if="row.status === 'pending'" @click="confirmOrder(row)">确认订单</el-button>
            <el-tag v-else type="info" size="small">—</el-tag>
          </template>
        </el-table-column>
      </el-table>

      <el-pagination
        v-if="total > 0"
        background
        layout="prev, pager, next, total"
        :total="total"
        :page-size="queryParams.pageSize"
        :current-page="queryParams.page"
        @current-change="handlePageChange"
        style="margin-top: 20px; justify-content: center"
      />
    </el-card>
  </div>
</template>

<script>
import { ref, reactive, onMounted, computed, getCurrentInstance } from 'vue';
import { useRouter } from 'vue-router';
import { ElMessage } from 'element-plus';
import { Odometer, Ticket, Setting, Plus } from '@element-plus/icons-vue';

const typeTagMap = {
  platform_admin: '',
  scenic_spot: 'warning',
  hotel: 'primary',
  restaurant: 'success'
};

const statusTextMap = {
  pending: '待支付',
  paid: '已支付',
  used: '已核销',
  refunded: '已退款',
  cancelled: '已取消'
};

export default {
  name: 'MerchantDashboard',
  setup() {
    const { proxy } = getCurrentInstance();
    const router = useRouter();
    const profile = ref({});
    const stats = ref({ totalOrders: 0, totalRevenue: 0 });
    const orders = ref([]);
    const total = ref(0);
    const loading = ref(false);
    const businessType = localStorage.getItem('business_type') || '';
    const businessId = localStorage.getItem('business_id') || '';

    const queryParams = reactive({
      page: 1,
      pageSize: 10,
      status: '',
      keyword: ''
    });

    const quickActions = computed(() => {
      const actions = [
        { key: 'orders', label: '我的订单', icon: Ticket, color: '#409EFF', path: '/business-dashboard' },
        { key: 'profile', label: '商家信息', icon: Setting, color: '#67C23A', path: '/business-dashboard' }
      ];
      if (businessType === 'scenic_spot') {
        actions.push({ key: 'tickets', label: '票种管理', icon: Plus, color: '#E6A23C', path: '/attraction-ticket-types' });
        actions.push({ key: 'inventory', label: '库存管理', icon: Odometer, color: '#F56C6C', path: '/attraction-inventory' });
      } else if (businessType === 'hotel') {
        actions.push({ key: 'rooms', label: '房型管理', icon: Plus, color: '#E6A23C', path: '/hotel-room-types' });
        actions.push({ key: 'prices', label: '价格设置', icon: Setting, color: '#F56C6C', path: '/hotel-price-settings' });
      } else if (businessType === 'restaurant') {
        actions.push({ key: 'menu', label: '菜单管理', icon: Plus, color: '#E6A23C', path: '/restaurant-menu' });
      }
      return actions;
    });

    const typeTagType = computed(() => typeTagMap[businessType] || '');

    const statusType = (status) => {
      const map = { pending: 'warning', paid: 'success', used: 'info', refunded: 'danger', cancelled: 'info' };
      return map[status] || '';
    };

    const statusText = (status) => statusTextMap[status] || status;

    const loadProfile = async () => {
      try {
        const res = await proxy.$axios.get('/business/profile');
        if (res.code === 0) {
          profile.value = res.data;
          stats.value = res.data.stats || {};
        }
      } catch (e) {
        console.error('加载商家信息失败:', e);
      }
    };

    const loadOrders = async () => {
      if (!businessType || !businessId) return;
      loading.value = true;
      try {
        const params = new URLSearchParams({
          page: queryParams.page,
          pageSize: queryParams.pageSize,
          status: queryParams.status,
          keyword: queryParams.keyword
        });
        const res = await proxy.$axios.get(`/business/${businessType}/${businessId}/orders?${params}`);
        if (res.code === 0) {
          orders.value = res.data.list || [];
          total.value = res.data.total || 0;
        }
      } catch (e) {
        console.error('加载订单失败:', e);
        ElMessage.error('加载订单失败');
      } finally {
        loading.value = false;
      }
    };

    const confirmOrder = async (row) => {
      try {
        const res = await proxy.$axios.put(`/business/${businessType}/${businessId}/orders/${row.id}/confirm`);
        if (res.code === 0) {
          ElMessage.success('订单已确认');
          loadOrders();
        } else {
          ElMessage.error(res.message || '操作失败');
        }
      } catch (e) {
        ElMessage.error('操作失败');
      }
    };

    const handlePageChange = (page) => {
      queryParams.page = page;
      loadOrders();
    };

    const handleAction = (action) => {
      if (action.path === '/business-dashboard') return;
      router.push(action.path);
    };

    onMounted(() => {
      const token = localStorage.getItem('business_token');
      if (!token) {
        router.push('/business-login');
        return;
      }
      loadProfile();
      loadOrders();
    });

    return {
      profile, stats, orders, total, loading, queryParams,
      quickActions, typeTagType,
      statusType, statusText,
      loadOrders, confirmOrder, handlePageChange, handleAction
    };
  }
};
</script>

<style scoped>
.merchant-dashboard {
  padding: 20px;
}

.info-card {
  margin-bottom: 20px;
}

.merchant-info {
  display: flex;
  align-items: center;
  gap: 20px;
}

.merchant-detail {
  flex: 1;
}

.merchant-detail h3 {
  margin: 0 0 8px 0;
  font-size: 20px;
  color: #333;
}

.merchant-meta {
  font-size: 13px;
  color: #999;
  display: flex;
  gap: 20px;
  margin-top: 5px;
}

.merchant-stats {
  display: flex;
  gap: 30px;
}

.stat-item {
  text-align: center;
}

.stat-num {
  display: block;
  font-size: 24px;
  font-weight: bold;
  color: #409EFF;
}

.stat-label {
  font-size: 12px;
  color: #999;
}

.quick-actions {
  margin-bottom: 20px;
}

.action-card {
  cursor: pointer;
  text-align: center;
  padding: 15px;
  transition: all 0.3s;
}

.action-card:hover {
  transform: translateY(-3px);
}

.action-card p {
  margin: 10px 0 0;
  font-size: 14px;
  color: #666;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.header-right {
  display: flex;
  align-items: center;
}
</style>
