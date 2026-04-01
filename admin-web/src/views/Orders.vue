<template>
  <div class="orders">
    <el-card>
      <template #header>
        <span>订单管理</span>
      </template>

      <div class="filter-bar">
        <el-select v-model="filterStatus" placeholder="订单状态" style="width: 150px" clearable>
          <el-option label="全部" value="" />
          <el-option label="待支付" value="pending" />
          <el-option label="已支付" value="paid" />
          <el-option label="已完成" value="used" />
          <el-option label="已退款" value="refund" />
        </el-select>
        <el-input v-model="keyword" placeholder="搜索订单号/用户名" style="width: 250px" clearable />
        <el-button type="primary" @click="loadData">搜索</el-button>
      </div>

      <el-table :data="tableData" v-loading="loading" stripe>
        <el-table-column prop="orderNo" label="订单号" width="180" />
        <el-table-column prop="userName" label="用户名" width="120" />
        <el-table-column prop="type" label="类型" width="100">
          <template #default="{ row }">
            <el-tag size="small">{{ typeMap[row.type] }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="itemName" label="订单内容" min-width="150" />
        <el-table-column prop="amount" label="金额" width="100">
          <template #default="{ row }">
            <span style="color: #F56C6C; font-weight: bold">¥{{ row.amount }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="statusType[row.status]">{{ statusMap[row.status] }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="下单时间" width="160" />
        <el-table-column label="操作" width="200" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" @click="handleView(row)">查看</el-button>
            <el-button link type="success" v-if="row.status === 'pending'" @click="handleConfirm(row)">确认</el-button>
            <el-button link type="danger" v-if="row.status === 'paid'" @click="handleRefund(row)">退款</el-button>
          </template>
        </el-table-column>
      </el-table>

      <el-pagination
        v-model:current-page="currentPage"
        v-model:page-size="pageSize"
        :total="total"
        layout="total, prev, pager, next"
        style="margin-top: 20px"
      />
    </el-card>

    <el-dialog v-model="detailVisible" title="订单详情" width="600px">
      <el-descriptions :column="2" border v-if="currentOrder">
        <el-descriptions-item label="订单号">{{ currentOrder.orderNo }}</el-descriptions-item>
        <el-descriptions-item label="用户名">{{ currentOrder.userName }}</el-descriptions-item>
        <el-descriptions-item label="订单类型">{{ typeMap[currentOrder.type] }}</el-descriptions-item>
        <el-descriptions-item label="订单状态">
          <el-tag :type="statusType[currentOrder.status]">{{ statusMap[currentOrder.status] }}</el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="订单内容">{{ currentOrder.itemName }}</el-descriptions-item>
        <el-descriptions-item label="订单金额">
          <span style="color: #F56C6C; font-weight: bold">¥{{ currentOrder.amount }}</span>
        </el-descriptions-item>
        <el-descriptions-item label="下单时间">{{ currentOrder.createTime }}</el-descriptions-item>
        <el-descriptions-item label="支付时间">{{ currentOrder.payTime || '-' }}</el-descriptions-item>
      </el-descriptions>
      <template #footer>
        <el-button @click="detailVisible = false">关闭</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script>
import { ref, reactive, onMounted, watch } from 'vue';
import { useRouter } from 'vue-router';
import { ElMessage, ElMessageBox } from 'element-plus';

export default {
  name: 'Orders',
  setup() {
    const router = useRouter();
    const loading = ref(false);
    const dialogVisible = ref(false);
    const detailVisible = ref(false);
    const filterStatus = ref('');
    const keyword = ref('');
    const currentPage = ref(1);
    const pageSize = ref(10);
    const total = ref(0);
    const currentOrder = ref(null);

    const typeMap = { attraction: '景点', hotel: '酒店', restaurant: '餐饮' };
    const statusMap = { pending: '待支付', paid: '已支付', used: '已完成', refund: '已退款' };
    const statusType = { pending: 'warning', paid: 'success', used: 'info', refund: 'danger' };

    const tableData = ref([
      { id: 1, orderNo: 'ORD20260324001', userName: '张三', type: 'attraction', itemName: '故宫博物院门票 × 2', amount: 120, status: 'pending', createTime: '2026-03-24 10:30:00', payTime: '' },
      { id: 2, orderNo: 'ORD20260323001', userName: '李四', type: 'hotel', itemName: '北京王府半岛酒店 × 1晚', amount: 2580, status: 'paid', createTime: '2026-03-23 15:20:00', payTime: '2026-03-23 15:25:00' },
      { id: 3, orderNo: 'ORD20260322001', userName: '王五', type: 'restaurant', itemName: '全聚德烤鸭店 × 3人', amount: 600, status: 'used', createTime: '2026-03-22 11:00:00', payTime: '2026-03-22 11:05:00' },
      { id: 4, orderNo: 'ORD20260321001', userName: '赵六', type: 'attraction', itemName: '八达岭长城门票 × 1', amount: 40, status: 'refund', createTime: '2026-03-21 09:00:00', payTime: '2026-03-21 09:05:00' }
    ]);

    const loadData = () => {
      loading.value = true;
      setTimeout(() => {
        let data = [...tableData.value];
        if (filterStatus.value) {
          data = data.filter(item => item.status === filterStatus.value);
        }
        if (keyword.value) {
          data = data.filter(item => 
            item.orderNo.includes(keyword.value) || item.userName.includes(keyword.value)
          );
        }
        total.value = data.length;
        loading.value = false;
      }, 500);
    };

    const handleView = (row) => {
      router.push(`/order-detail?id=${row.id}`);
    };

    const handleConfirm = async (row) => {
      await ElMessageBox.confirm('确定要确认该订单吗？', '提示');
      row.status = 'paid';
      row.payTime = new Date().toLocaleString();
      ElMessage.success('订单已确认');
    };

    const handleRefund = async (row) => {
      await ElMessageBox.confirm('确定要退款该订单吗？', '警告', { type: 'warning' });
      row.status = 'refund';
      ElMessage.success('退款成功');
    };

    watch(filterStatus, loadData);

    onMounted(() => loadData());

    return {
      loading, dialogVisible, detailVisible, filterStatus, keyword, currentPage, pageSize, total,
      tableData, currentOrder, typeMap, statusMap, statusType, loadData, handleView, handleConfirm, handleRefund
    };
  }
};
</script>

<style scoped>
.filter-bar {
  display: flex;
  gap: 10px;
  margin-bottom: 20px;
}
</style>
