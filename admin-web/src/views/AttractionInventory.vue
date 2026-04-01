<template>
  <div class="attraction-inventory">
    <!-- 统计卡片 -->
    <div class="stats-grid" style="grid-template-columns: repeat(3, 1fr); margin-bottom: 24px;">
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg, #006767, #008B8B);">
          <el-icon :size="22"><Tickets /></el-icon>
        </div>
        <div class="stat-info">
          <h3>{{ stats.totalTickets }}</h3>
          <p>票种总数</p>
        </div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg, #F59E0B, #FBBF24);">
          <el-icon :size="22"><Warning /></el-icon>
        </div>
        <div class="stat-info">
          <h3>{{ stats.lowStock }}</h3>
          <p>库存不足</p>
        </div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg, #EF4444, #F87171);">
          <el-icon :size="22"><CloseBold /></el-icon>
        </div>
        <div class="stat-info">
          <h3>{{ stats.soldOut }}</h3>
          <p>已售罄</p>
        </div>
      </div>
    </div>

    <!-- 操作栏 + 数据表格 -->
    <div class="admin-card">
      <div class="card-header">
        <h3>票种库存</h3>
        <div class="header-actions">
          <el-button type="warning" @click="handleBatchRestock">
            <el-icon><RefreshRight /></el-icon>批量补货
          </el-button>
        </div>
      </div>

      <!-- 警告提示 -->
      <div v-if="lowStockCount > 0" style="padding: 12px 24px;">
        <el-alert type="warning" :closable="false" style="border-radius: var(--radius-md);">
          当前有 <strong>{{ lowStockCount }}</strong> 个票种库存不足（&lt;10张），请及时补货
        </el-alert>
      </div>

      <!-- 筛选栏 -->
      <div style="padding: 16px 24px; display: flex; gap: 12px; align-items: center; flex-wrap: wrap; border-bottom: 1px solid var(--border-color);">
        <el-select v-model="filterAttraction" placeholder="选择景点" style="width: 200px;" clearable>
          <el-option v-for="item in attractions" :key="item.id" :label="item.name" :value="item.id" />
        </el-select>
        <el-select v-model="filterStock" placeholder="库存状态" style="width: 160px;" clearable>
          <el-option label="全部" value="" />
          <el-option label="充足（>50）" value="enough" />
          <el-option label="不足（<10）" value="low" />
          <el-option label="已售罄" value="zero" />
        </el-select>
        <el-button type="primary" @click="loadData">搜索</el-button>
        <el-button @click="resetFilters">重置</el-button>
      </div>

      <!-- 数据表格 -->
      <el-table :data="tableData" v-loading="loading" stripe style="width: 100%">
        <el-table-column prop="id" label="ID" width="70" />
        <el-table-column prop="ticketName" label="票种名称" min-width="150" />
        <el-table-column prop="attractionName" label="所属景点" width="150" />
        <el-table-column prop="price" label="价格" width="100">
          <template #default="{ row }">
            <span style="color: var(--primary-color); font-weight: 600;">¥{{ row.price }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="totalStock" label="总库存" width="100" />
        <el-table-column prop="stock" label="当前库存" width="110">
          <template #default="{ row }">
            <el-tag :type="getStockType(row.stock, row.totalStock)" size="small" style="border-radius: 20px;">
              {{ row.stock }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="soldCount" label="已售" width="90" />
        <el-table-column prop="usedCount" label="已核销" width="90" />
        <el-table-column prop="refundCount" label="已退款" width="90" />
        <el-table-column prop="availableStock" label="可售" width="100">
          <template #default="{ row }">
            <span :style="{ color: row.availableStock < 10 ? 'var(--danger-color)' : 'var(--success-color)', fontWeight: '600' }">
              {{ row.availableStock }}
            </span>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="180" fixed="right">
          <template #default="{ row }">
            <div class="action-group">
              <button class="btn-text" @click="handleRestockOne(row)">补货</button>
              <button class="btn-text" @click="handleViewLog(row)">日志</button>
            </div>
          </template>
        </el-table-column>
      </el-table>

      <!-- 分页 -->
      <div class="pagination-wrapper">
        <div class="pagination-info">
          共 <strong>{{ total }}</strong> 条记录
        </div>
        <el-pagination
          v-model:current-page="currentPage"
          v-model:page-size="pageSize"
          :total="total"
          :page-sizes="[10, 20, 50]"
          layout="sizes, prev, pager, next"
          background
          @size-change="loadData"
          @current-change="loadData"
        />
      </div>
    </div>

    <!-- 补货弹窗 -->
    <el-dialog v-model="restockVisible" title="补货" width="450px">
      <el-form :model="restockForm" ref="restockFormRef" label-width="100px">
        <el-descriptions :column="1" border v-if="currentTicket" style="margin-bottom: 16px;">
          <el-descriptions-item label="票种">{{ currentTicket.ticketName }}</el-descriptions-item>
          <el-descriptions-item label="所属景点">{{ currentTicket.attractionName }}</el-descriptions-item>
          <el-descriptions-item label="当前库存">
            <span style="color: var(--danger-color); font-weight: 600;">{{ currentTicket.stock }}</span>
          </el-descriptions-item>
        </el-descriptions>
        <el-form-item label="补货数量" prop="quantity">
          <el-input-number v-model="restockForm.quantity" :min="1" style="width: 100%;" />
        </el-form-item>
        <el-form-item label="备注">
          <el-input v-model="restockForm.remark" placeholder="补货备注（可选）" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="restockVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmitRestock">确认补货</el-button>
      </template>
    </el-dialog>

    <!-- 日志弹窗 -->
    <el-dialog v-model="logVisible" title="库存变动日志" width="750px">
      <el-table :data="logData" stripe size="small" max-height="400">
        <el-table-column prop="time" label="时间" width="160" />
        <el-table-column prop="type" label="变动类型" width="110">
          <template #default="{ row }">
            <el-tag :type="logType[row.type]" size="small" style="border-radius: 20px;">{{ logTypeText[row.type] }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="quantity" label="变动数量" width="110">
          <template #default="{ row }">
            <span :style="{ color: row.type === 'in' ? 'var(--success-color)' : 'var(--danger-color)', fontWeight: '600' }">
              {{ row.type === 'in' ? '+' : '-' }}{{ row.quantity }}
            </span>
          </template>
        </el-table-column>
        <el-table-column prop="before" label="变动前" width="90" />
        <el-table-column prop="after" label="变动后" width="90" />
        <el-table-column prop="operator" label="操作人" width="100" />
        <el-table-column prop="remark" label="备注" min-width="150" />
      </el-table>
    </el-dialog>
  </div>
</template>

<script>
import { ref, reactive, onMounted } from 'vue';
import { ElMessage, ElMessageBox } from 'element-plus';

export default {
  name: 'AttractionInventory',
  setup() {
    const loading = ref(false);
    const restockVisible = ref(false);
    const logVisible = ref(false);
    const filterAttraction = ref('');
    const filterStock = ref('');
    const currentPage = ref(1);
    const pageSize = ref(10);
    const total = ref(0);
    const lowStockCount = ref(2);
    const currentTicket = ref(null);
    const restockFormRef = ref(null);
    const restockForm = reactive({ quantity: 100, remark: '' });

    const stats = reactive({
      totalTickets: 5,
      lowStock: 2,
      soldOut: 1
    });

    const attractions = ref([
      { id: 1, name: '故宫博物院' },
      { id: 2, name: '八达岭长城' },
      { id: 3, name: '颐和园' },
      { id: 4, name: '天坛公园' },
      { id: 5, name: '圆明园' }
    ]);

    const tableData = ref([
      { id: 1, ticketName: '成人票', attractionId: 1, attractionName: '故宫博物院', price: 60, totalStock: 1000, stock: 856, soldCount: 120, usedCount: 100, refundCount: 24, availableStock: 732 },
      { id: 2, ticketName: '儿童票', attractionId: 1, attractionName: '故宫博物院', price: 30, totalStock: 500, stock: 8, soldCount: 450, usedCount: 420, refundCount: 42, availableStock: 8 },
      { id: 3, ticketName: '优惠票', attractionId: 1, attractionName: '故宫博物院', price: 30, totalStock: 200, stock: 45, soldCount: 120, usedCount: 100, refundCount: 35, availableStock: 45 },
      { id: 4, ticketName: '成人票', attractionId: 2, attractionName: '八达岭长城', price: 40, totalStock: 2000, stock: 1200, soldCount: 600, usedCount: 500, refundCount: 200, availableStock: 1000 },
      { id: 5, ticketName: '儿童票', attractionId: 2, attractionName: '八达岭长城', price: 20, totalStock: 800, stock: 5, soldCount: 750, usedCount: 700, refundCount: 45, availableStock: 5 }
    ]);

    const logData = ref([
      { time: '2026-03-24 10:00:00', type: 'in', quantity: 200, before: 656, after: 856, operator: '系统', remark: '自动补货' },
      { time: '2026-03-23 14:30:00', type: 'out', quantity: 2, before: 658, after: 656, operator: '系统', remark: '用户购买' },
      { time: '2026-03-22 09:00:00', type: 'out', quantity: 1, before: 659, after: 658, operator: '系统', remark: '用户退款' }
    ]);

    const logType = { in: 'success', out: 'danger', adjust: 'warning' };
    const logTypeText = { in: '补货', out: '售出/退款', adjust: '调整' };

    const tableDataAll = [...tableData.value];

    const loadData = () => {
      loading.value = true;
      let data = [...tableDataAll];
      if (filterAttraction.value) data = data.filter(item => item.attractionId === Number(filterAttraction.value));
      if (filterStock.value === 'enough') data = data.filter(item => item.stock > 50);
      if (filterStock.value === 'low') data = data.filter(item => item.stock < 10 && item.stock > 0);
      if (filterStock.value === 'zero') data = data.filter(item => item.stock === 0);
      tableData.value = data;
      lowStockCount.value = data.filter(item => item.stock < 10 && item.stock > 0).length;
      stats.lowStock = lowStockCount.value;
      stats.soldOut = data.filter(item => item.stock === 0).length;
      stats.totalTickets = data.length;
      total.value = data.length;
      setTimeout(() => { loading.value = false; }, 300);
    };

    const resetFilters = () => {
      filterAttraction.value = '';
      filterStock.value = '';
      currentPage.value = 1;
      loadData();
    };

    const getStockType = (stock, total) => {
      if (stock === 0) return 'danger';
      if (stock < 10) return 'warning';
      if (stock < total * 0.2) return 'warning';
      return 'success';
    };

    const handleRestockOne = (row) => {
      currentTicket.value = row;
      restockForm.quantity = 100;
      restockForm.remark = '';
      restockVisible.value = true;
    };

    const handleBatchRestock = async () => {
      await ElMessageBox.confirm('确定要对所有低库存票种进行批量补货吗？', '提示');
      ElMessage.success('批量补货完成');
      loadData();
    };

    const handleSubmitRestock = async () => {
      if (restockForm.quantity < 1) { ElMessage.warning('补货数量至少为1'); return; }
      if (currentTicket.value) {
        currentTicket.value.stock += restockForm.quantity;
        currentTicket.value.totalStock += restockForm.quantity;
        currentTicket.value.availableStock = currentTicket.value.stock;
      }
      restockVisible.value = false;
      ElMessage.success('补货成功');
    };

    const handleViewLog = (row) => {
      currentTicket.value = row;
      logVisible.value = true;
    };

    onMounted(() => loadData());

    return {
      loading, restockVisible, logVisible, filterAttraction, filterStock,
      currentPage, pageSize, total, lowStockCount, currentTicket,
      restockFormRef, restockForm, tableData, logData,
      logType, logTypeText, attractions, stats,
      loadData, resetFilters, getStockType,
      handleRestockOne, handleBatchRestock, handleSubmitRestock, handleViewLog
    };
  }
};
</script>

<style scoped>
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
  gap: 10px;
}
</style>
