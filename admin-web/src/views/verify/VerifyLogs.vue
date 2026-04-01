<template>
  <div class="verify-logs">
    <el-card>
      <template #header>
        <span>核销记录查询</span>
      </template>

      <div class="filter-bar">
        <el-input v-model="keyword" placeholder="订单号/核销码" style="width: 200px" clearable />
        <el-input v-model="operatorName" placeholder="核销员" style="width: 150px" clearable />
        <el-select v-model="result" placeholder="结果" style="width: 120px" clearable>
          <el-option label="全部" value="" />
          <el-option label="成功" value="success" />
          <el-option label="失败" value="fail" />
        </el-select>
        <el-date-picker v-model="dateRange" type="daterange" range-separator="至"
          start-placeholder="开始日期" end-placeholder="结束日期" style="width: 260px" />
        <el-button type="primary" @click="loadData">查询</el-button>
        <el-button @click="resetFilters">重置</el-button>
      </div>

      <el-table :data="tableData" v-loading="loading" stripe>
        <el-table-column prop="id" label="ID" width="70" />
        <el-table-column prop="order_no" label="订单号" width="170">
          <template #default="{ row }">
            <span style="font-family: monospace; font-size: 12px">{{ row.order_no }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="verify_code" label="核销码" width="170">
          <template #default="{ row }">
            <span style="font-family: monospace; font-weight: bold; color: #409EFF; font-size: 11px">
              {{ row.verify_code }}
            </span>
          </template>
        </el-table-column>
        <el-table-column prop="item_name" label="核销内容" min-width="150">
          <template #default="{ row }">
            {{ row.item_name || '-' }}
          </template>
        </el-table-column>
        <el-table-column prop="actual_price" label="金额" width="90">
          <template #default="{ row }">
            <span v-if="row.actual_price" style="color: #F56C6C; font-weight: bold">¥{{ row.actual_price }}</span>
            <span v-else>-</span>
          </template>
        </el-table-column>
        <el-table-column prop="operator_name" label="核销员" width="100" />
        <el-table-column prop="result" label="结果" width="90">
          <template #default="{ row }">
            <el-tag :type="row.result === 'success' ? 'success' : 'danger'" size="small">
              {{ row.result === 'success' ? '成功' : '失败' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="fail_reason" label="失败原因" width="140">
          <template #default="{ row }">
            <span style="color: #F56C6C; font-size: 12px">{{ row.fail_reason || '-' }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="create_time" label="核销时间" width="160" />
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
import { ref, onMounted } from 'vue';

export default {
  name: 'VerifyLogs',
  setup() {
    const loading = ref(false);
    const keyword = ref('');
    const operatorName = ref('');
    const result = ref('');
    const dateRange = ref([]);
    const currentPage = ref(1);
    const pageSize = ref(20);
    const total = ref(0);
    const tableData = ref([]);

    const loadData = async () => {
      loading.value = true;
      try {
        const params = {
          page: currentPage.value,
          pageSize: pageSize.value,
          orderNo: keyword.value,
          operatorName: operatorName.value,
          result: result.value
        };
        if (dateRange.value && dateRange.value.length === 2) {
          params.startDate = dateRange.value[0].toISOString().slice(0, 10);
          params.endDate = dateRange.value[1].toISOString().slice(0, 10);
        }
        const res = await this.$axios.get('/verify/logs', { params });
        if (res.code === 0) {
          tableData.value = res.data.list || [];
          total.value = res.data.total || 0;
        }
      } catch (e) {
        console.error(e);
      } finally {
        loading.value = false;
      }
    };

    const resetFilters = () => {
      keyword.value = '';
      operatorName.value = '';
      result.value = '';
      dateRange.value = [];
      currentPage.value = 1;
      loadData();
    };

    onMounted(() => loadData());

    return {
      loading, keyword, operatorName, result, dateRange,
      currentPage, pageSize, total, tableData,
      loadData, resetFilters
    };
  }
};
</script>

<style scoped>
.filter-bar { margin-bottom: 16px; display: flex; gap: 10px; flex-wrap: wrap; }
</style>
