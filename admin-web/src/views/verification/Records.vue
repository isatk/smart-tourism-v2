<template>
  <div class="verification-records">
    <el-card>
      <template #header>
        <span>核销记录查询</span>
      </template>

      <div class="filter-bar">
        <el-input v-model="keyword" placeholder="订单号/核销码/用户" style="width: 220px" clearable />
        <el-select v-model="filterType" placeholder="类型" style="width: 150px" clearable>
          <el-option label="景点门票" value="attraction" />
          <el-option label="酒店" value="hotel" />
          <el-option label="餐饮" value="restaurant" />
        </el-select>
        <el-date-picker v-model="dateRange" type="daterange" range-separator="至" start-placeholder="开始日期" end-placeholder="结束日期" style="width: 260px" />
        <el-button type="primary" @click="loadData">查询</el-button>
        <el-button @click="resetFilters">重置</el-button>
      </div>

      <el-table :data="tableData" v-loading="loading" stripe>
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="orderNo" label="订单号" width="180" />
        <el-table-column prop="verifyCode" label="核销码" width="120">
          <template #default="{ row }">
            <span style="font-family: monospace; font-weight: bold; color: #409EFF">{{ row.verifyCode }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="staffName" label="核销员" width="100" />
        <el-table-column prop="type" label="类型" width="100">
          <template #default="{ row }">
            <el-tag size="small">{{ typeMap[row.type] }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="itemName" label="核销内容" min-width="150" />
        <el-table-column prop="quantity" label="数量" width="80" />
        <el-table-column prop="amount" label="金额" width="100">
          <template #default="{ row }">
            <span style="color: #F56C6C; font-weight: bold">¥{{ row.amount }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="verifyTime" label="核销时间" width="160" />
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="row.status === 'success' ? 'success' : 'danger'" size="small">
              {{ row.status === 'success' ? '已核销' : '已退款' }}
            </el-tag>
          </template>
        </el-table-column>
      </el-table>

      <el-pagination
        v-model:current-page="currentPage"
        v-model:page-size="pageSize"
        :total="total"
        :page-sizes="[10, 20, 50, 100]"
        layout="total, sizes, prev, pager, next"
        style="margin-top: 20px"
        @size-change="loadData"
        @current-change="loadData"
      />
    </el-card>
  </div>
</template>

<script>
import { ref, reactive, onMounted, getCurrentInstance } from 'vue';

export default {
  name: 'VerificationRecords',
  setup() {
    const { proxy } = getCurrentInstance();
    const axios = proxy.$axios;

    const loading = ref(false);
    const keyword = ref('');
    const filterType = ref('');
    const dateRange = ref([]);
    const currentPage = ref(1);
    const pageSize = ref(10);
    const total = ref(0);

    const typeMap = { attraction: '景点门票', hotel: '酒店', restaurant: '餐饮' };

    const tableData = ref([
      { id: 1, orderNo: 'ORD20260324001', verifyCode: 'VX001ABC', staffName: '张伟', type: 'attraction', itemName: '故宫博物院门票 × 2', quantity: 2, amount: 120, verifyTime: '2026-03-24 10:30:00', status: 'success' },
      { id: 2, orderNo: 'ORD20260324002', verifyCode: 'VX001DEF', staffName: '张伟', type: 'attraction', itemName: '故宫博物院门票 × 1', quantity: 1, amount: 60, verifyTime: '2026-03-24 11:00:00', status: 'success' },
      { id: 3, orderNo: 'ORD20260323001', verifyCode: 'VX002GHI', staffName: '李娜', type: 'attraction', itemName: '八达岭长城门票 × 1', quantity: 1, amount: 40, verifyTime: '2026-03-23 14:20:00', status: 'success' },
      { id: 4, orderNo: 'ORD20260322001', verifyCode: 'VX003JKL', staffName: '王强', type: 'restaurant', itemName: '全聚德烤鸭店套餐 × 3', quantity: 3, amount: 600, verifyTime: '2026-03-22 12:00:00', status: 'success' },
      { id: 5, orderNo: 'ORD20260321001', verifyCode: 'VX002MNO', staffName: '李娜', type: 'attraction', itemName: '八达岭长城门票 × 2', quantity: 2, amount: 80, verifyTime: '2026-03-21 09:30:00', status: 'refund' }
    ]);

    const loadData = async () => {
      loading.value = true;
      try {
        const res = await axios.get('/verify/logs', {
          params: {
            page: currentPage.value, pageSize: pageSize.value, keyword: keyword.value,
            type: filterType.value,
            startDate: dateRange.value[0] ? dateRange.value[0].toISOString().split('T')[0] : '',
            endDate: dateRange.value[1] ? dateRange.value[1].toISOString().split('T')[0] : ''
          }
        });
        if (res.code === 0) {
          tableData.value = res.data.list || [];
          total.value = res.data.total || 0;
        }
      } catch (error) {
        total.value = tableData.value.length;
      } finally {
        loading.value = false;
      }
    };

    const resetFilters = () => {
      keyword.value = '';
      filterType.value = '';
      dateRange.value = [];
      currentPage.value = 1;
      loadData();
    };

    onMounted(() => loadData());

    return { loading, keyword, filterType, dateRange, currentPage, pageSize, total, tableData, typeMap, loadData, resetFilters };
  }
};
</script>

<style scoped>
.filter-bar { margin-bottom: 20px; display: flex; gap: 10px; flex-wrap: wrap; }
</style>
