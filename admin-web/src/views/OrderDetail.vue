<template>
  <div class="order-detail-page">
    <div class="breadcrumb">
      <router-link to="/dashboard"><el-icon><House /></el-icon> 首页</router-link>
      <el-icon><DArrowRight /></el-icon>
      <router-link to="/orders">订单管理</router-link>
      <el-icon><DArrowRight /></el-icon>
      <span class="current">订单详情</span>
    </div>

    <div class="detail-header">
      <div>
        <h1>订单详情</h1>
        <p v-if="orderData.id" style="color: var(--text-muted); margin-top: 8px;">
          <span>订单号: {{ orderData.id }}</span> · 
          <span>下单时间: {{ formatDate(orderData.created_at) }}</span>
        </p>
      </div>
      <div class="detail-actions">
        <el-button @click="$router.push('/orders')">
          <el-icon><ArrowLeft /></el-icon> 返回列表
        </el-button>
      </div>
    </div>

    <div v-if="loading" class="loading-state">
      <el-icon class="is-loading"><Loading /></el-icon>
      <p>加载中...</p>
    </div>

    <div v-else class="detail-content">
      <!-- 订单状态 -->
      <div class="detail-card">
        <h3><el-icon><InfoFilled /></el-icon> 订单状态</h3>
        <div class="status-info">
          <el-tag :type="getStatusType(orderData.status)" size="large">
            {{ getStatusText(orderData.status) }}
          </el-tag>
        </div>
      </div>

      <!-- 订单信息 -->
      <div class="detail-card">
        <h3><el-icon><Document /></el-icon> 订单信息</h3>
        <div class="info-grid">
          <div class="info-item">
            <label>订单编号</label>
            <span>{{ orderData.id || '-' }}</span>
          </div>
          <div class="info-item">
            <label>订单类型</label>
            <span>{{ getOrderTypeText(orderData.type) }}</span>
          </div>
          <div class="info-item">
            <label>下单用户</label>
            <span>{{ orderData.user_name || '-' }}</span>
          </div>
          <div class="info-item">
            <label>联系电话</label>
            <span>{{ orderData.phone || '-' }}</span>
          </div>
          <div class="info-item">
            <label>订单金额</label>
            <span class="price">¥{{ orderData.amount || 0 }}</span>
          </div>
          <div class="info-item">
            <label>实际支付</label>
            <span class="price">¥{{ orderData.pay_amount || 0 }}</span>
          </div>
          <div class="info-item">
            <label>下单时间</label>
            <span>{{ formatDate(orderData.created_at) }}</span>
          </div>
          <div class="info-item">
            <label>支付方式</label>
            <span>{{ getPayTypeText(orderData.pay_type) }}</span>
          </div>
        </div>
      </div>

      <!-- 商品信息 -->
      <div class="detail-card">
        <h3><el-icon><Goods /></el-icon> 商品信息</h3>
        <div class="product-info" v-if="orderData.items && orderData.items.length">
          <div v-for="item in orderData.items" :key="item.id" class="product-item">
            <div class="product-name">{{ item.name || '商品' }}</div>
            <div class="product-detail">
              <span>数量: {{ item.quantity || 1 }}</span>
              <span>单价: ¥{{ item.price || 0 }}</span>
            </div>
          </div>
        </div>
        <div v-else class="empty-info">
          <p>暂无商品信息</p>
        </div>
      </div>

      <!-- 核销信息 -->
      <div class="detail-card" v-if="orderData.verify_code">
        <h3><el-icon><Ticket /></el-icon> 核销信息</h3>
        <div class="info-grid">
          <div class="info-item">
            <label>核销码</label>
            <span class="verify-code">{{ orderData.verify_code }}</span>
          </div>
          <div class="info-item">
            <label>核销状态</label>
            <el-tag :type="orderData.verify_status === 1 ? 'success' : 'warning'">
              {{ orderData.verify_status === 1 ? '已核销' : '未核销' }}
            </el-tag>
          </div>
          <div class="info-item" v-if="orderData.verify_time">
            <label>核销时间</label>
            <span>{{ formatDate(orderData.verify_time) }}</span>
          </div>
          <div class="info-item" v-if="orderData.verifier_name">
            <label>核销员</label>
            <span>{{ orderData.verifier_name }}</span>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import { ref, onMounted } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { ElMessage } from 'element-plus';
import {
  House, DArrowRight, ArrowLeft, InfoFilled, Document, Goods, Ticket, Loading
} from '@element-plus/icons-vue';

export default {
  name: 'OrderDetail',
  components: {
    House, DArrowRight, ArrowLeft, InfoFilled, Document, Goods, Ticket, Loading
  },
  setup() {
    const route = useRoute();
    const router = useRouter();
    const loading = ref(false);
    const orderData = ref({});

    const getAxios = () => window.axios || window.parent?.axios || {};
    const axios = getAxios();

    const formatDate = (date) => {
      if (!date) return '-';
      return new Date(date).toLocaleString('zh-CN');
    };

    const getStatusType = (status) => {
      const types = { pending: 'warning', paid: 'success', cancelled: 'info', refunded: 'danger' };
      return types[status] || 'info';
    };

    const getStatusText = (status) => {
      const texts = { pending: '待支付', paid: '已支付', cancelled: '已取消', refunded: '已退款' };
      return texts[status] || status || '-';
    };

    const getOrderTypeText = (type) => {
      const texts = { attraction: '景区门票', hotel: '酒店预订', restaurant: '餐饮', route: '线路' };
      return texts[type] || type || '-';
    };

    const getPayTypeText = (type) => {
      const texts = { wechat: '微信支付', alipay: '支付宝', balance: '余额' };
      return texts[type] || type || '-';
    };

    const loadDetail = async () => {
      const id = route.query.id;
      if (!id) { router.push('/orders'); return; }
      loading.value = true;
      try {
        const res = await axios.get(`/orders/${id}`);
        if (res.code === 0 || res.success) {
          orderData.value = res.data || res;
        } else {
          ElMessage.error(res.message || '加载失败');
        }
      } catch (error) {
        ElMessage.error('加载失败');
      } finally {
        loading.value = false;
      }
    };

    onMounted(() => loadDetail());

    return {
      loading, orderData, formatDate, getStatusType, getStatusText, getOrderTypeText, getPayTypeText
    };
  }
};
</script>

<style scoped>
.order-detail-page { padding: 24px; max-width: 1200px; margin: 0 auto; }
.breadcrumb { display: flex; align-items: center; gap: 8px; margin-bottom: 24px; font-size: 14px; color: var(--text-muted); }
.breadcrumb a { color: var(--text-muted); text-decoration: none; display: flex; align-items: center; gap: 4px; }
.breadcrumb a:hover { color: var(--primary-color); }
.breadcrumb .current { color: var(--text-primary); }
.detail-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 24px; }
.detail-header h1 { font-size: 24px; font-weight: 600; color: var(--text-primary); }
.detail-actions { display: flex; gap: 12px; }
.loading-state { text-align: center; padding: 80px 20px; color: var(--text-muted); }
.loading-state .el-icon { font-size: 48px; margin-bottom: 16px; color: var(--primary-color); }
.detail-content { display: flex; flex-direction: column; gap: 24px; }
.detail-card { background: var(--bg-secondary); border-radius: var(--radius-lg); padding: 24px; }
.detail-card h3 { font-size: 16px; font-weight: 600; color: var(--text-primary); margin-bottom: 16px; padding-bottom: 12px; border-bottom: 1px solid var(--border-color); display: flex; align-items: center; gap: 8px; }
.status-info { padding: 12px 0; }
.info-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 20px; }
.info-item { display: flex; flex-direction: column; gap: 4px; }
.info-item label { font-size: 13px; color: var(--text-muted); }
.info-item span { font-size: 14px; color: var(--text-primary); }
.info-item .price { font-size: 20px; font-weight: 600; color: var(--primary-color); }
.info-item .verify-code { font-family: monospace; font-size: 18px; font-weight: 600; letter-spacing: 2px; }
.product-info { display: flex; flex-direction: column; gap: 12px; }
.product-item { padding: 12px; background: var(--bg-primary); border-radius: var(--radius-md); }
.product-name { font-weight: 600; margin-bottom: 8px; }
.product-detail { display: flex; gap: 24px; color: var(--text-secondary); font-size: 13px; }
.empty-info { text-align: center; padding: 20px; color: var(--text-muted); }
</style>
