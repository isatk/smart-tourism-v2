<template>
  <div class="verify-manage">
    <!-- 统计卡片 -->
    <el-row :gutter="16" style="margin-bottom: 16px">
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-icon" style="background: #E3F2FD">📋</div>
          <div class="stat-info">
            <div class="stat-value">{{ stats.todayCount }}</div>
            <div class="stat-label">今日核销</div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-icon" style="background: #E8F5E9">💰</div>
          <div class="stat-info">
            <div class="stat-value">¥{{ stats.todayAmount }}</div>
            <div class="stat-label">今日核销金额</div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-icon" style="background: #FFF3E0">📅</div>
          <div class="stat-info">
            <div class="stat-value">{{ stats.monthCount }}</div>
            <div class="stat-label">本月核销</div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-icon" style="background: #FCE4EC">⚠️</div>
          <div class="stat-info">
            <div class="stat-value">{{ stats.failCount }}</div>
            <div class="stat-label">异常/失败</div>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <el-card>
      <template #header>
        <div class="card-header">
          <span>订单核销管理</span>
          <el-button type="primary" @click="loadStats">
            <el-icon><Refresh /></el-icon>刷新统计
          </el-button>
        </div>
      </template>

      <div class="filter-bar">
        <el-select v-model="filterStatus" placeholder="订单状态" style="width: 150px" clearable>
          <el-option label="全部" value="" />
          <el-option label="待支付" value="pending" />
          <el-option label="已支付" value="paid" />
          <el-option label="已核销" value="used" />
        </el-select>
        <el-input v-model="keyword" placeholder="订单号/商品名称" style="width: 220px" clearable />
        <el-date-picker v-model="dateRange" type="daterange" range-separator="至"
          start-placeholder="开始日期" end-placeholder="结束日期" style="width: 260px" />
        <el-button type="primary" @click="loadOrders">搜索</el-button>
        <el-button @click="resetFilters">重置</el-button>
      </div>

      <el-table :data="tableData" v-loading="loading" stripe>
        <el-table-column prop="id" label="ID" width="70" />
        <el-table-column prop="order_no" label="订单号" width="170">
          <template #default="{ row }">
            <span style="font-family: monospace; font-size: 12px">{{ row.order_no }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="item_name" label="商品名称" min-width="150" />
        <el-table-column prop="type" label="类型" width="100">
          <template #default="{ row }">
            <el-tag size="small">{{ typeMap[row.type] }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="actual_price" label="实付金额" width="100">
          <template #default="{ row }">
            <span style="color: #F56C6C; font-weight: bold">¥{{ row.actual_price }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="verify_code" label="核销码" width="180">
          <template #default="{ row }">
            <span v-if="row.verify_code" style="font-family: monospace; font-weight: bold; color: #409EFF; font-size: 11px">
              {{ row.verify_code }}
            </span>
            <el-tag v-else size="small" type="info">未生成</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="statusTagType[row.status]">{{ statusMap[row.status] }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="create_time" label="下单时间" width="160" />
        <el-table-column label="操作" width="220" fixed="right">
          <template #default="{ row }">
            <el-button link type="success" v-if="row.status === 'paid' && !row.verify_code"
              @click="handleGenerate(row)" :loading="row._generating">
              生成核销码
            </el-button>
            <el-button link type="primary" v-if="row.verify_code" @click="handleShowQR(row)">
              查看二维码
            </el-button>
            <el-button link type="warning" v-if="row.status === 'used'" @click="handleShowLog(row)">
              核销记录
            </el-button>
          </template>
        </el-table-column>
      </el-table>

      <el-pagination
        v-model:current-page="currentPage"
        v-model:page-size="pageSize"
        :total="total"
        :page-sizes="[10, 20, 50]"
        layout="total, sizes, prev, pager, next"
        style="margin-top: 20px"
        @size-change="loadOrders"
        @current-change="loadOrders"
      />
    </el-card>

    <!-- 二维码弹窗 -->
    <el-dialog v-model="qrVisible" title="订单核销二维码" width="400px" align-center>
      <div v-if="qrOrder" class="qr-dialog-content">
        <p class="qr-order-info">订单号：{{ qrOrder.order_no }}</p>
        <p class="qr-item-info">{{ qrOrder.item_name }}</p>
        <img :src="qrCode" class="qr-image" alt="核销二维码" />
        <p class="qr-code-text">{{ qrOrder.verify_code }}</p>
        <p class="qr-tip">请将此二维码展示给核销员扫描</p>
      </div>
      <template #footer>
        <el-button @click="qrVisible = false">关闭</el-button>
        <el-button type="primary" v-if="qrCode" @click="handleDownloadQR">下载二维码</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script>
import { ref, reactive, onMounted } from 'vue';
import { ElMessage, ElMessageBox } from 'element-plus';
import { Refresh } from '@element-plus/icons-vue';

export default {
  name: 'VerifyManage',
  components: { Refresh },
  setup() {
    const loading = ref(false);
    const qrVisible = ref(false);
    const keyword = ref('');
    const filterStatus = ref('');
    const dateRange = ref([]);
    const currentPage = ref(1);
    const pageSize = ref(10);
    const total = ref(0);
    const tableData = ref([]);
    const qrOrder = ref(null);
    const qrCode = ref('');
    const stats = reactive({ todayCount: 0, todayAmount: 0, monthCount: 0, failCount: 0 });

    const typeMap = { attraction: '景点', hotel: '酒店', restaurant: '餐饮' };
    const statusMap = { pending: '待支付', paid: '已支付', used: '已核销', refund: '已退款' };
    const statusTagType = { pending: 'warning', paid: 'success', used: 'info', refund: 'danger' };

    const loadStats = async () => {
      try {
        const res = await this.$axios.get('/verify/stats');
        if (res.code === 0) Object.assign(stats, res.data);
      } catch (e) { /* ignore */ }
    };

    const loadOrders = async () => {
      loading.value = true;
      try {
        const params = {
          page: currentPage.value,
          pageSize: pageSize.value,
          keyword: keyword.value,
          status: filterStatus.value
        };
        if (dateRange.value && dateRange.value.length === 2) {
          params.startDate = dateRange.value[0].toISOString().slice(0, 10);
          params.endDate = dateRange.value[1].toISOString().slice(0, 10);
        }
        const res = await this.$axios.get('/orders', { params });
        if (res.code === 0) {
          tableData.value = (res.data.list || []).map(o => ({ ...o, _generating: false }));
          total.value = res.data.total || 0;
        }
      } catch (e) {
        console.error(e);
      } finally {
        loading.value = false;
      }
    };

    const handleGenerate = async (row) => {
      row._generating = true;
      try {
        const res = await this.$axios.post('/verify/generate', { orderId: row.id });
        if (res.code === 0) {
          row.verify_code = res.data.verifyCode;
          ElMessage.success('核销码生成成功');
          qrCode.value = res.data.qrCode;
          qrOrder.value = row;
          qrVisible.value = true;
        } else {
          ElMessage.error(res.message || '生成失败');
        }
      } catch (e) {
        ElMessage.error('生成失败');
      } finally {
        row._generating = false;
      }
    };

    const handleShowQR = async (row) => {
      try {
        const res = await this.$axios.get(`/verify/code/${row.id}`);
        if (res.code === 0) {
          qrCode.value = res.data.qrCode;
          qrOrder.value = row;
          qrVisible.value = true;
        } else {
          ElMessage.error('获取二维码失败');
        }
      } catch (e) {
        ElMessage.error('获取二维码失败');
      }
    };

    const handleShowLog = async (row) => {
      try {
        const res = await this.$axios.get('/verify/logs', { params: { orderNo: row.order_no } });
        if (res.code === 0 && res.data.list.length > 0) {
          const log = res.data.list[0];
          ElMessageBox.alert(
            `核销时间：${log.create_time}\n核销员：${log.operator_name}\n结果：${log.result === 'success' ? '成功' : '失败'}`,
            '核销记录',
            { confirmButtonText: '确定' }
          );
        } else {
          ElMessage.info('暂无核销记录');
        }
      } catch (e) {
        ElMessage.info('暂无核销记录');
      }
    };

    const handleDownloadQR = () => {
      if (!qrCode.value) return;
      const link = document.createElement('a');
      link.download = `verify_${qrOrder.value.order_no}.png`;
      link.href = qrCode.value;
      link.click();
    };

    const resetFilters = () => {
      keyword.value = '';
      filterStatus.value = '';
      dateRange.value = [];
      currentPage.value = 1;
      loadOrders();
    };

    onMounted(() => {
      loadStats();
      loadOrders();
    });

    return {
      loading, qrVisible, keyword, filterStatus, dateRange, currentPage, pageSize, total,
      tableData, qrOrder, qrCode, stats, typeMap, statusMap, statusTagType,
      loadOrders, loadStats, handleGenerate, handleShowQR, handleShowLog,
      handleDownloadQR, resetFilters
    };
  }
};
</script>

<style scoped>
.stat-card {
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 8px 0;
}
.stat-icon {
  font-size: 32px;
  width: 60px;
  height: 60px;
  display: flex;
  align-items: center;
  justify-content: center;
  border-radius: 12px;
}
.stat-info { flex: 1; }
.stat-value { font-size: 24px; font-weight: bold; color: #333; }
.stat-label { font-size: 13px; color: #999; margin-top: 4px; }
.card-header { display: flex; justify-content: space-between; align-items: center; }
.filter-bar { margin-bottom: 16px; display: flex; gap: 10px; flex-wrap: wrap; }
.qr-dialog-content { text-align: center; }
.qr-order-info { font-size: 13px; color: #999; margin-bottom: 4px; }
.qr-item-info { font-size: 15px; font-weight: bold; margin-bottom: 16px; }
.qr-image { width: 220px; height: 220px; border: 1px solid #eee; border-radius: 8px; }
.qr-code-text { font-family: monospace; font-size: 14px; font-weight: bold; color: #409EFF; margin: 12px 0; }
.qr-tip { font-size: 12px; color: #999; }
</style>
