<template>
  <div class="finance-income">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>收入报表</span>
          <div class="header-actions">
            <el-date-picker v-model="dateRange" type="daterange" range-separator="至" start-placeholder="开始日期" end-placeholder="结束日期" style="width: 260px" />
            <el-button type="primary" @click="loadData">查询</el-button>
            <el-button type="success" @click="handleExport">
              <el-icon><Download /></el-icon>导出
            </el-button>
          </div>
        </div>
      </template>

      <el-row :gutter="20" style="margin-bottom: 20px">
        <el-col :span="6">
          <el-statistic title="总收入" :value="summary.totalIncome" :precision="2">
            <template #suffix>元</template>
          </el-statistic>
        </el-col>
        <el-col :span="6">
          <el-statistic title="景点门票收入" :value="summary.attractionIncome" :precision="2">
            <template #suffix>元</template>
          </el-statistic>
        </el-col>
        <el-col :span="6">
          <el-statistic title="酒店预订收入" :value="summary.hotelIncome" :precision="2">
            <template #suffix>元</template>
          </el-statistic>
        </el-col>
        <el-col :span="6">
          <el-statistic title="餐饮消费收入" :value="summary.restaurantIncome" :precision="2">
            <template #suffix>元</template>
          </el-statistic>
        </el-col>
      </el-row>

      <el-row :gutter="20" style="margin-bottom: 20px">
        <el-col :span="6">
          <el-statistic title="退款总额" :value="summary.refundTotal" :precision="2">
            <template #suffix>元</template>
          </el-statistic>
        </el-col>
        <el-col :span="6">
          <el-statistic title="净收入" :value="summary.netIncome" :precision="2">
            <template #suffix>元</template>
          </el-statistic>
        </el-col>
        <el-col :span="6">
          <el-statistic title="订单总数" :value="summary.orderCount">
            <template #suffix>笔</template>
          </el-statistic>
        </el-col>
        <el-col :span="6">
          <el-statistic title="客单价" :value="summary.avgOrderAmount" :precision="2">
            <template #suffix>元</template>
          </el-statistic>
        </el-col>
      </el-row>

      <el-card style="margin-bottom: 20px">
        <template #header><span>收入趋势</span></template>
        <div ref="trendChartRef" style="width: 100%; height: 350px"></div>
      </el-card>

      <el-card>
        <template #header>
          <div class="card-header">
            <span>收入明细</span>
            <el-radio-group v-model="groupBy" size="small">
              <el-radio-button label="daily">按日</el-radio-button>
              <el-radio-button label="monthly">按月</el-radio-button>
              <el-radio-button label="type">按类型</el-radio-button>
            </el-radio-group>
          </div>
        </template>
        <el-table :data="tableData" border stripe>
          <el-table-column v-if="groupBy !== 'type'" prop="date" label="日期" width="120" />
          <el-table-column v-if="groupBy === 'type'" prop="type" label="类型" width="120">
            <template #default="{ row }">
              <el-tag>{{ typeMap[row.type] }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column prop="orderCount" label="订单数" width="100" />
          <el-table-column prop="attractionAmount" label="门票收入" width="130">
            <template #default="{ row }">
              <span style="color: #409EFF">¥{{ row.attractionAmount }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="hotelAmount" label="酒店收入" width="130">
            <template #default="{ row }">
              <span style="color: #67C23A">¥{{ row.hotelAmount }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="restaurantAmount" label="餐饮收入" width="130">
            <template #default="{ row }">
              <span style="color: #E6A23C">¥{{ row.restaurantAmount }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="totalAmount" label="总收入" width="130">
            <template #default="{ row }">
              <span style="color: #F56C6C; font-weight: bold">¥{{ row.totalAmount }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="refundAmount" label="退款" width="120">
            <template #default="{ row }">
              <span style="color: #909399">¥{{ row.refundAmount }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="netAmount" label="净收入" width="130">
            <template #default="{ row }">
              <span style="color: #67C23A; font-weight: bold">¥{{ row.netAmount }}</span>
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
    </el-card>
  </div>
</template>

<script>
import { ref, reactive, onMounted, onUnmounted, watch } from 'vue';
import { ElMessage, ElMessageBox } from 'element-plus';

export default {
  name: 'FinanceIncome',
  setup() {
    const dateRange = ref([]);
    const groupBy = ref('daily');
    const currentPage = ref(1);
    const pageSize = ref(10);
    const total = ref(0);
    const trendChartRef = ref(null);
    const typeMap = { attraction: '景点门票', hotel: '酒店', restaurant: '餐饮' };
    let trendChart = null;

    const summary = reactive({
      totalIncome: 568200, attractionIncome: 268000, hotelIncome: 198000, restaurantIncome: 102200,
      refundTotal: 15600, netIncome: 552600, orderCount: 3856, avgOrderAmount: 147.35
    });

    const tableData = ref([
      { date: '2026-03-24', orderCount: 210, attractionAmount: 38500, hotelAmount: 52000, restaurantAmount: 18200, totalAmount: 108700, refundAmount: 720, netAmount: 107980 },
      { date: '2026-03-23', orderCount: 195, attractionAmount: 35200, hotelAmount: 48000, restaurantAmount: 16500, totalAmount: 99700, refundAmount: 680, netAmount: 99020 },
      { date: '2026-03-22', orderCount: 168, attractionAmount: 30500, hotelAmount: 42000, restaurantAmount: 14200, totalAmount: 86700, refundAmount: 520, netAmount: 86180 },
      { date: '2026-03-21', orderCount: 182, attractionAmount: 32800, hotelAmount: 45000, restaurantAmount: 15500, totalAmount: 93300, refundAmount: 600, netAmount: 92700 },
      { date: '2026-03-20', orderCount: 156, attractionAmount: 28600, hotelAmount: 38000, restaurantAmount: 12800, totalAmount: 79400, refundAmount: 480, netAmount: 78920 }
    ]);

    const initChart = () => {
      if (!trendChartRef.value) return;
      const echarts = require('echarts');
      trendChart = echarts.init(trendChartRef.value);
      trendChart.setOption({
        tooltip: { trigger: 'axis' },
        legend: { data: ['门票收入', '酒店收入', '餐饮收入', '总收入'] },
        grid: { left: '3%', right: '4%', bottom: '3%', containLabel: true },
        xAxis: {
          type: 'category',
          data: ['03-18', '03-19', '03-20', '03-21', '03-22', '03-23', '03-24']
        },
        yAxis: { type: 'value' },
        series: [
          { name: '门票收入', type: 'bar', stack: 'total', data: [25000, 28000, 28600, 32800, 30500, 35200, 38500] },
          { name: '酒店收入', type: 'bar', stack: 'total', data: [35000, 38000, 38000, 45000, 42000, 48000, 52000] },
          { name: '餐饮收入', type: 'bar', stack: 'total', data: [12000, 13000, 12800, 15500, 14200, 16500, 18200] },
          { name: '总收入', type: 'line', data: [72000, 79000, 79400, 93300, 86700, 99700, 108700], smooth: true }
        ]
      });
    };

    const loadData = async () => {
      total.value = tableData.value.length;
    };

    const handleExport = async () => {
      await ElMessageBox.confirm('确定要导出收入报表吗？', '提示');
      ElMessage.success('导出成功');
    };

    watch(groupBy, loadData);

    const handleResize = () => trendChart?.resize();

    onMounted(() => {
      setTimeout(initChart, 100);
      window.addEventListener('resize', handleResize);
    });

    onUnmounted(() => {
      window.removeEventListener('resize', handleResize);
      trendChart?.dispose();
    });

    return { dateRange, groupBy, currentPage, pageSize, total, summary, tableData, typeMap, trendChartRef, loadData, handleExport };
  }
};
</script>

<style scoped>
.card-header { display: flex; justify-content: space-between; align-items: center; }
.header-actions { display: flex; gap: 10px; align-items: center; }
</style>
