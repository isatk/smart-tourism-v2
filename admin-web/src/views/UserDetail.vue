<template>
  <div class="user-detail-page">
    <div class="breadcrumb">
      <router-link to="/dashboard"><el-icon><House /></el-icon> 首页</router-link>
      <el-icon><DArrowRight /></el-icon>
      <router-link to="/users">用户管理</router-link>
      <el-icon><DArrowRight /></el-icon>
      <span class="current">用户详情</span>
    </div>

    <div class="detail-header">
      <div>
        <h1>{{ userData.nickname || '用户详情' }}</h1>
        <p style="color: var(--text-muted); margin-top: 8px;">
          <span>ID: {{ userData.id || '-' }}</span> · 
          <span>注册时间: {{ formatDate(userData.created_at) }}</span>
        </p>
      </div>
      <div class="detail-actions">
        <el-button @click="$router.push('/users')">
          <el-icon><ArrowLeft /></el-icon> 返回列表
        </el-button>
      </div>
    </div>

    <div v-if="loading" class="loading-state">
      <el-icon class="is-loading"><Loading /></el-icon>
      <p>加载中...</p>
    </div>

    <div v-else class="detail-content">
      <!-- 用户信息 -->
      <div class="detail-card">
        <h3><el-icon><User /></el-icon> 基本信息</h3>
        <div class="user-header">
          <el-avatar :size="80" :src="userData.avatar">
            <el-icon :size="40"><User /></el-icon>
          </el-avatar>
          <div class="user-info">
            <div class="user-name">{{ userData.nickname || '-' }}</div>
            <div class="user-id">ID: {{ userData.id }}</div>
            <div class="user-status">
              <el-tag :type="userData.status === 'active' ? 'success' : 'info'" size="small">
                {{ userData.status === 'active' ? '正常' : '禁用' }}
              </el-tag>
            </div>
          </div>
        </div>
        <div class="info-grid" style="margin-top: 24px;">
          <div class="info-item">
            <label>手机号</label>
            <span>{{ userData.phone || '-' }}</span>
          </div>
          <div class="info-item">
            <label>性别</label>
            <span>{{ getGenderText(userData.gender) }}</span>
          </div>
          <div class="info-item">
            <label>生日</label>
            <span>{{ userData.birthday || '-' }}</span>
          </div>
          <div class="info-item">
            <label>注册时间</label>
            <span>{{ formatDate(userData.created_at) }}</span>
          </div>
        </div>
      </div>

      <!-- 账户信息 -->
      <div class="detail-card">
        <h3><el-icon><Wallet /></el-icon> 账户信息</h3>
        <div class="info-grid">
          <div class="info-item">
            <label>余额</label>
            <span class="balance">¥{{ userData.balance || 0 }}</span>
          </div>
          <div class="info-item">
            <label>积分</label>
            <span>{{ userData.points || 0 }}</span>
          </div>
        </div>
      </div>

      <!-- 统计数据 -->
      <div class="detail-card">
        <h3><el-icon><DataAnalysis /></el-icon> 行为统计</h3>
        <div class="stat-grid">
          <div class="stat-item">
            <div class="stat-value">{{ stats.orders }}</div>
            <div class="stat-label">订单数</div>
          </div>
          <div class="stat-item">
            <div class="stat-value">{{ stats.favorites }}</div>
            <div class="stat-label">收藏数</div>
          </div>
          <div class="stat-item">
            <div class="stat-value">{{ stats.reviews }}</div>
            <div class="stat-label">评价数</div>
          </div>
          <div class="stat-item">
            <div class="stat-value">{{ stats.coupons }}</div>
            <div class="stat-label">优惠券</div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import { ref, reactive, onMounted } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { ElMessage } from 'element-plus';
import {
  House, DArrowRight, ArrowLeft, User, Wallet, DataAnalysis, Loading
} from '@element-plus/icons-vue';

export default {
  name: 'UserDetail',
  components: {
    House, DArrowRight, ArrowLeft, User, Wallet, DataAnalysis, Loading
  },
  setup() {
    const route = useRoute();
    const router = useRouter();
    const loading = ref(false);
    const userData = ref({});
    const stats = reactive({ orders: 0, favorites: 0, reviews: 0, coupons: 0 });

    const getAxios = () => window.axios || window.parent?.axios || {};
    const axios = getAxios();

    const formatDate = (date) => {
      if (!date) return '-';
      return new Date(date).toLocaleDateString('zh-CN');
    };

    const getGenderText = (gender) => {
      const texts = { male: '男', female: '女', unknown: '未知' };
      return texts[gender] || '未知';
    };

    const loadDetail = async () => {
      const id = route.query.id;
      if (!id) { router.push('/users'); return; }
      loading.value = true;
      try {
        const res = await axios.get(`/users/${id}`);
        if (res.code === 0 || res.success) {
          userData.value = res.data || res;
          // 模拟统计数据
          stats.orders = Math.floor(Math.random() * 50) + 5;
          stats.favorites = Math.floor(Math.random() * 20) + 3;
          stats.reviews = Math.floor(Math.random() * 15) + 1;
          stats.coupons = Math.floor(Math.random() * 10);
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
      loading, userData, stats, formatDate, getGenderText
    };
  }
};
</script>

<style scoped>
.user-detail-page { padding: 24px; max-width: 1000px; margin: 0 auto; }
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
.user-header { display: flex; align-items: center; gap: 20px; }
.user-info { display: flex; flex-direction: column; gap: 4px; }
.user-name { font-size: 20px; font-weight: 600; color: var(--text-primary); }
.user-id { font-size: 13px; color: var(--text-muted); }
.info-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 20px; }
.info-item { display: flex; flex-direction: column; gap: 4px; }
.info-item label { font-size: 13px; color: var(--text-muted); }
.info-item span { font-size: 14px; color: var(--text-primary); }
.info-item .balance { font-size: 24px; font-weight: 600; color: var(--primary-color); }
.stat-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 16px; }
.stat-item { text-align: center; padding: 20px; background: var(--bg-primary); border-radius: var(--radius-md); }
.stat-value { font-size: 28px; font-weight: 600; color: var(--primary-color); }
.stat-label { font-size: 13px; color: var(--text-muted); margin-top: 8px; }
</style>
