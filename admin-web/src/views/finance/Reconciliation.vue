<template>
  <div class="finance-reconciliation">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>对账管理</span>
          <div class="header-actions">
            <el-select v-model="filterPlatform" placeholder="支付渠道" style="width: 160px" clearable>
              <el-option label="全部" value="" />
              <el-option label="微信支付" value="wechat" />
              <el-option label="支付宝" value="alipay" />
            </el-select>
            <el-select v-model="filterStatus" placeholder="对账状态" style="width: 160px" clearable>
              <el-option label="全部" value="" />
              <el-option label="已对账" value="matched" />
              <el-option label="有差异" value="diff" />
              <el-option label="未对账" value="unmatched" />
            </el-select>
            <el-button type="primary" @click="loadData">查询</el-button>
            <el-button type="success" @click="handleAutoMatch">
              <el-icon><Connection /></el-icon>自动对账
            </el-button>
            <el-button type="warning" @click="handleExportDiff">
              <el-icon><Download /></el-icon>导出差异
            </el-button>
          </div>
        </div>
      </template>

      <el-alert v-if="diffCount > 0" type="warning" :closable="false" style="margin-bottom: 16px">
        当前共有 <strong>{{ diffCount }}</strong> 条对账差异记录需要处理
      </el-alert>

      <el-row :gutter="20" style="margin-bottom: 20px">
        <el-col :span="6">
          <el-statistic title="待对账订单" :value="stats.pendingCount">
            <template #suffix>笔</template>
          </el-statistic>
        </el-col>
        <el-col :span="6">
          <el-statistic title="已对账订单" :value="stats.matchedCount">
            <template #suffix>笔</template>
          </el-statistic>
        </el-col>
        <el-col :span="6">
          <el-statistic title="对账差异" :value="stats.diffCount">
            <template #suffix>笔</template>
          </el-statistic>
        </el-col>
        <el-col :span="6">
          <el-statistic title="差异金额" :value="stats.diffAmount" :precision="2">
            <template #suffix>元</template>
          </el-statistic>
        </el-col>
      </el-row>

      <el-table :data="tableData" border stripe v-loading="loading">
        <el-table-column prop="id" label="ID" width="70" />
        <el-table-column prop="orderNo" label="订单号" width="180" />
        <el-table-column prop="platform" label="支付渠道" width="120">
          <template #default="{ row }">
            <el-tag :type="row.platform === 'wechat' ? 'success' : 'primary'" size="small">
              {{ row.platform === 'wechat' ? '微信支付' : '支付宝' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="orderAmount" label="订单金额" width="120">
          <template #default="{ row }">
            <span style="color: #F56C6C; font-weight: bold">¥{{ row.orderAmount }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="platformAmount" label="平台金额" width="120">
          <template #default="{ row }">
            <span>¥{{ row.platformAmount }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="diffAmount" label="差异金额" width="120">
          <template #default="{ row }">
            <span :style="{ color: row.diffAmount !== 0 ? '#F56C6C' : '#67C23A', fontWeight: 'bold' }">
              ¥{{ row.diffAmount }}
            </span>
          </template>
        </el-table-column>
        <el-table-column prop="orderTime" label="订单时间" width="160" />
        <el-table-column prop="settleTime" label="结算时间" width="160" />
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="statusType[row.status]" size="small">{{ statusText[row.status] }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="150" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" @click="handleView(row)">查看</el-button>
            <el-button link type="success" v-if="row.status === 'diff'" @click="handleResolve(row)">处理</el-button>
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
        @size-change="loadData"
        @current-change="loadData"
      />
    </el-card>

    <el-dialog v-model="detailVisible" title="对账详情" width="650px">
      <el-descriptions :column="2" border v-if="currentRow">
        <el-descriptions-item label="订单号">{{ currentRow.orderNo }}</el-descriptions-item>
        <el-descriptions-item label="支付渠道">
          <el-tag :type="currentRow.platform === 'wechat' ? 'success' : 'primary'" size="small">
            {{ currentRow.platform === 'wechat' ? '微信支付' : '支付宝' }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="订单金额">
          <span style="color: #F56C6C; font-weight: bold">¥{{ currentRow.orderAmount }}</span>
        </el-descriptions-item>
        <el-descriptions-item label="平台金额">¥{{ currentRow.platformAmount }}</el-descriptions-item>
        <el-descriptions-item label="差异金额">
          <span :style="{ color: currentRow.diffAmount !== 0 ? '#F56C6C' : '#67C23A', fontWeight: 'bold' }">
            ¥{{ currentRow.diffAmount }}
          </span>
        </el-descriptions-item>
        <el-descriptions-item label="订单时间">{{ currentRow.orderTime }}</el-descriptions-item>
        <el-descriptions-item label="结算时间">{{ currentRow.settleTime }}</el-descriptions-item>
        <el-descriptions-item label="对账状态">
          <el-tag :type="statusType[currentRow.status]" size="small">{{ statusText[currentRow.status] }}</el-tag>
        </el-descriptions-item>
      </el-descriptions>
      <template #footer>
        <el-button @click="detailVisible = false">关闭</el-button>
        <el-button type="primary" v-if="currentRow?.status === 'diff'" @click="handleResolve(currentRow)">处理差异</el-button>
      </template>
    </el-dialog>

    <el-dialog v-model="resolveVisible" title="处理差异" width="500px">
      <el-form :model="resolveForm" ref="resolveFormRef" label-width="100px">
        <el-form-item label="差异原因">
          <el-select v-model="resolveForm.reason" placeholder="选择差异原因" style="width: 100%">
            <el-option label="平台手续费扣除" value="fee" />
            <el-option label="优惠抵扣" value="discount" />
            <el-option label="退款部分" value="partial_refund" />
            <el-option label="数据延迟" value="delay" />
            <el-option label="其他" value="other" />
          </el-select>
        </el-form-item>
        <el-form-item label="备注">
          <el-input v-model="resolveForm.remark" type="textarea" :rows="3" placeholder="请输入备注" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="resolveVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmitResolve">确认处理</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script>
import { ref, reactive, onMounted } from 'vue';
import { ElMessage, ElMessageBox } from 'element-plus';

export default {
  name: 'FinanceReconciliation',
  setup() {
    const loading = ref(false);
    const detailVisible = ref(false);
    const resolveVisible = ref(false);
    const filterPlatform = ref('');
    const filterStatus = ref('');
    const currentPage = ref(1);
    const pageSize = ref(10);
    const total = ref(0);
    const diffCount = ref(3);
    const currentRow = ref(null);
    const resolveFormRef = ref(null);
    const currentRowId = ref(null);

    const resolveForm = reactive({ reason: '', remark: '' });

    const stats = reactive({
      pendingCount: 45, matchedCount: 3800, diffCount: 11, diffAmount: 1256.50
    });

    const statusText = { matched: '已对账', diff: '有差异', unmatched: '未对账', resolved: '已处理' };
    const statusType = { matched: 'success', diff: 'warning', unmatched: 'info', resolved: 'info' };

    const tableData = ref([
      { id: 1, orderNo: 'ORD20260324001', platform: 'wechat', orderAmount: 120, platformAmount: 119.40, diffAmount: -0.60, orderTime: '2026-03-24 10:30:00', settleTime: '2026-03-24 10:31:00', status: 'matched' },
      { id: 2, orderNo: 'ORD20260324002', platform: 'alipay', orderAmount: 2580, platformAmount: 2570.00, diffAmount: -10.00, orderTime: '2026-03-24 11:00:00', settleTime: '2026-03-24 11:02:00', status: 'diff' },
      { id: 3, orderNo: 'ORD20260323001', platform: 'wechat', orderAmount: 600, platformAmount: 600, diffAmount: 0, orderTime: '2026-03-23 12:00:00', settleTime: '2026-03-23 12:01:00', status: 'matched' },
      { id: 4, orderNo: 'ORD20260323002', platform: 'alipay', orderAmount: 120, platformAmount: 120, diffAmount: 0, orderTime: '2026-03-23 14:20:00', settleTime: '2026-03-23 14:21:00', status: 'matched' },
      { id: 5, orderNo: 'ORD20260322001', platform: 'wechat', orderAmount: 40, platformAmount: 0, diffAmount: -40, orderTime: '2026-03-22 09:00:00', settleTime: '-', status: 'diff' }
    ]);

    const loadData = () => {
      loading.value = true;
      setTimeout(() => { loading.value = false; }, 300);
    };

    const handleView = (row) => {
      currentRow.value = row;
      detailVisible.value = true;
    };

    const handleResolve = (row) => {
      currentRowId.value = row.id;
      resolveForm.reason = '';
      resolveForm.remark = '';
      resolveVisible.value = true;
      detailVisible.value = false;
    };

    const handleSubmitResolve = async () => {
      if (!resolveForm.reason) { ElMessage.warning('请选择差异原因'); return; }
      const row = tableData.value.find(r => r.id === currentRowId.value);
      if (row) { row.status = 'resolved'; diffCount.value--; }
      resolveVisible.value = false;
      ElMessage.success('差异已处理');
    };

    const handleAutoMatch = async () => {
      await ElMessageBox.confirm('确定要执行自动对账吗？', '提示');
      ElMessage.success('自动对账完成');
      loadData();
    };

    const handleExportDiff = async () => {
      await ElMessageBox.confirm('确定要导出差异记录吗？', '提示');
      ElMessage.success('导出成功');
    };

    onMounted(() => loadData());

    return {
      loading, detailVisible, resolveVisible, filterPlatform, filterStatus, currentPage, pageSize,
      total, diffCount, currentRow, resolveFormRef, resolveForm, stats, tableData, statusText, statusType,
      loadData, handleView, handleResolve, handleSubmitResolve, handleAutoMatch, handleExportDiff
    };
  }
};
</script>

<style scoped>
.card-header { display: flex; justify-content: space-between; align-items: center; }
.header-actions { display: flex; gap: 10px; align-items: center; flex-wrap: wrap; }
</style>
