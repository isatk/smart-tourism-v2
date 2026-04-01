<template>
  <div class="attractions-page">
    <!-- 统计卡片 -->
    <div class="stats-grid">
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg, #667eea, #764ba2);">
          <el-icon :size="24"><Landmark /></el-icon>
        </div>
        <div class="stat-info">
          <h3>{{ stats.total }}</h3>
          <p>景区总数</p>
        </div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg, #10B981, #34D399);">
          <el-icon :size="24"><CircleCheck /></el-icon>
        </div>
        <div class="stat-info">
          <h3>{{ stats.active }}</h3>
          <p>已上架</p>
        </div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg, #F59E0B, #FBBF24);">
          <el-icon :size="24"><Star /></el-icon>
        </div>
        <div class="stat-info">
          <h3>{{ stats.avgRating }}</h3>
          <p>平均评分</p>
        </div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg, #EF4444, #F87171);">
          <el-icon :size="24"><TrendCharts /></el-icon>
        </div>
        <div class="stat-info">
          <h3>{{ stats.totalOrders }}</h3>
          <p>总订单数</p>
        </div>
      </div>
    </div>

    <!-- 操作栏 + 数据表格卡片 -->
    <div class="admin-card">
      <!-- 卡片头部：操作栏 -->
      <div class="card-header">
        <h3>景区列表</h3>
        <div class="header-actions">
          <div class="search-box">
            <el-icon :size="16" style="color: var(--text-muted);"><Search /></el-icon>
            <input
              v-model="keyword"
              type="text"
              placeholder="搜索景区名称..."
              @keyup.enter="loadData"
            />
            <el-icon
              v-if="keyword"
              :size="14"
              style="color: var(--text-muted); cursor: pointer;"
              @click="keyword = ''; loadData()"
            ><Close /></el-icon>
          </div>
          <el-button type="primary" @click="handleAdd">
            <el-icon><Plus /></el-icon> 新增景区
          </el-button>
        </div>
      </div>

      <!-- 数据表格 -->
      <el-table
        :data="tableData"
        v-loading="loading"
        stripe
        style="width: 100%"
        :row-class-name="tableRowClassName"
      >
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column label="景区信息" min-width="200">
          <template #default="{ row }">
            <div class="item-info">
              <el-avatar
                :size="48"
                shape="square"
                :src="getCover(row)"
                fit="cover"
                style="border-radius: 8px; flex-shrink: 0;"
              >
                <el-icon :size="24"><Landmark /></el-icon>
              </el-avatar>
              <div>
                <div class="name">{{ row.name }}</div>
                <div class="desc">{{ row.location || '暂无地址' }}</div>
              </div>
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="price" label="门票价格" width="120">
          <template #default="{ row }">
            <span style="color: var(--primary-color); font-weight: 600; font-size: 15px;">
              ¥{{ row.price }}
            </span>
          </template>
        </el-table-column>
        <el-table-column prop="rating" label="评分" width="120">
          <template #default="{ row }">
            <div style="display: flex; align-items: center; gap: 4px;">
              <span class="rating">{{ Number(row.rating) || 5.0 }}</span>
              <el-rate
                :model-value="Number(row.rating) || 5"
                disabled
                :size="14"
                style="--el-rate-fill-color: #f59e0b;"
              />
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="open_time" label="开放时间" width="130">
          <template #default="{ row }">
            <span style="color: var(--text-secondary); font-size: 13px;">
              {{ row.open_time || '-' }}
            </span>
          </template>
        </el-table-column>
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <span class="status-badge" :class="row.status === 'active' ? 'active' : 'inactive'">
              {{ row.status === 'active' ? '上架' : '下架' }}
            </span>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="200" fixed="right">
          <template #default="{ row }">
            <div class="action-group">
              <button class="btn-text" @click="handleView(row)">查看</button>
              <button class="btn-text" @click="handleEdit(row)">编辑</button>
              <button class="btn-text" :class="row.status === 'active' ? 'warning' : ''" @click="handleToggle(row)">
                {{ row.status === 'active' ? '下架' : '上架' }}
              </button>
              <button class="btn-text danger" @click="handleDelete(row)">删除</button>
            </div>
          </template>
        </el-table-column>
      </el-table>

      <!-- 分页 -->
      <div class="pagination-wrapper">
        <div class="pagination-info">
          共 <strong>{{ total }}</strong> 条记录，每页显示
          <el-select v-model="pageSize" size="small" style="width: 80px; margin: 0 4px;" @change="loadData">
            <el-option :value="5" label="5条" />
            <el-option :value="10" label="10条" />
            <el-option :value="20" label="20条" />
            <el-option :value="50" label="50条" />
          </el-select>
        </div>
        <el-pagination
          v-model:current-page="currentPage"
          v-model:page-size="pageSize"
          :total="total"
          :page-sizes="[5, 10, 20, 50]"
          layout="prev, pager, next"
          background
          @size-change="loadData"
          @current-change="loadData"
        />
      </div>
    </div>
  </div>
</template>

<script>
import { ref, reactive, onMounted, getCurrentInstance } from 'vue';
import { ElMessage, ElMessageBox } from 'element-plus';

export default {
  name: 'Attractions',
  setup() {
    const { proxy } = getCurrentInstance();
    const axios = proxy.$axios;
    const loading = ref(false);
    const keyword = ref('');
    const currentPage = ref(1);
    const pageSize = ref(10);
    const total = ref(0);

    const stats = reactive({
      total: 0,
      active: 0,
      avgRating: '0.0',
      totalOrders: 0
    });

    const imageBaseUrl = 'http://localhost:3000';

    const tableData = ref([]);

    const getCover = (row) => {
      if (row.cover) return imageBaseUrl + row.cover;
      if (row.images) {
        try {
          const imgs = typeof row.images === 'string' ? JSON.parse(row.images) : row.images;
          if (Array.isArray(imgs) && imgs.length > 0) return imageBaseUrl + imgs[0];
        } catch (e) {}
      }
      return '';
    };

    const loadData = async () => {
      loading.value = true;
      try {
        const res = await axios.get('/attractions', {
          params: {
            page: currentPage.value,
            pageSize: pageSize.value,
            keyword: keyword.value
          }
        });
        if (res.code === 0) {
          const list = res.data.list || [];
          tableData.value = list.map(item => ({
            ...item,
            rating: parseFloat(item.rating) || 5,
            price: parseFloat(item.price) || 0
          }));
          total.value = res.data.total || 0;

          // 更新统计
          stats.total = res.data.total || list.length;
          stats.active = list.filter(i => i.status === 'active').length;
          const ratings = list.filter(i => i.rating).map(i => parseFloat(i.rating));
          stats.avgRating = ratings.length > 0 ? (ratings.reduce((a, b) => a + b, 0) / ratings.length).toFixed(1) : '0.0';
        }
      } catch (error) {
        console.error('加载数据失败:', error);
        ElMessage.error('加载数据失败');
      } finally {
        loading.value = false;
      }
    };

    const tableRowClassName = ({ rowIndex }) => {
      return rowIndex % 2 === 0 ? '' : 'stripe-row';
    };

    const handleAdd = () => {
      router.push('/attraction-detail?new=1');
    };

    const handleView = (row) => {
      router.push(`/attraction-detail?id=${row.id}`);
    };

    const handleEdit = (row) => {
      router.push(`/attraction-detail?id=${row.id}&edit=1`);
    };

    const handleToggle = async (row) => {
      const action = row.status === 'active' ? '下架' : '上架';
      try {
        await ElMessageBox.confirm(`确定要${action}该景点吗？`, '提示');
        const newStatus = row.status === 'active' ? 'inactive' : 'active';
        await axios.put(`/attractions/${row.id}`, { status: newStatus });
        row.status = newStatus;
        stats.active = tableData.value.filter(i => i.status === 'active').length;
        ElMessage.success(`${action}成功`);
      } catch (error) {
        if (error !== 'cancel') ElMessage.error(`${action}失败`);
      }
    };

    const handleDelete = async (row) => {
      try {
        await ElMessageBox.confirm('确定要删除该景点吗？', '警告', { type: 'warning' });
        await axios.delete(`/attractions/${row.id}`);
        loadData();
        ElMessage.success('删除成功');
      } catch (error) {
        if (error !== 'cancel') ElMessage.error('删除失败');
      }
    };

    onMounted(() => { loadData(); });

    return {
      loading,
      tableData, keyword, currentPage, pageSize, total,
      stats, imageBaseUrl,
      loadData, getCover, tableRowClassName,
      handleAdd, handleView, handleEdit, handleToggle, handleDelete
    };
  }
};
</script>

<style scoped>
/* ---- 页面标题 ---- */
.attractions-page h2 {
  font-size: 20px;
  font-weight: 600;
  color: var(--text-primary);
}

/* ---- 卡片头部 ---- */
.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 16px 24px;
  border-bottom: 1px solid var(--border-color);
}

.card-header h3 {
  font-size: 15px;
  font-weight: 600;
  color: var(--text-primary);
}

.header-actions {
  display: flex;
  align-items: center;
  gap: 12px;
}

/* ---- 搜索框 ---- */
.search-box {
  display: flex;
  align-items: center;
  gap: 8px;
  background: var(--bg-primary);
  border: 1px solid var(--border-color);
  border-radius: var(--radius-md);
  padding: 0 12px;
  height: 36px;
  width: 240px;
  transition: border-color var(--transition-fast), box-shadow var(--transition-fast);
}

.search-box:focus-within {
  border-color: var(--primary-color);
  box-shadow: 0 0 0 3px var(--primary-alpha-10);
  background: var(--bg-secondary);
}

.search-box input {
  border: none;
  background: none;
  outline: none;
  font-size: 13px;
  flex: 1;
  color: var(--text-primary);
}

.search-box input::placeholder {
  color: var(--text-muted);
}
</style>
