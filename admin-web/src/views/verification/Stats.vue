<template>
  <div class="verification-stats">
    <el-card>
      <template #header>
        <span>核销统计</span>
      </template>

      <el-row :gutter="20" style="margin-bottom: 20px">
        <el-col :span="6">
          <el-statistic title="今日核销笔数" :value="stats.todayCount">
            <template #suffix>笔</template>
          </el-statistic>
        </el-col>
        <el-col :span="6">
          <el-statistic title="今日核销金额" :value="stats.todayAmount">
            <template #suffix>元</template>
          </el-statistic>
        </el-col>
        <el-col :span="6">
          <el-statistic title="本月核销笔数" :value="stats.monthCount">
            <template #suffix>笔</template>
          </el-statistic>
        </el-col>
        <el-col :span="6">
          <el-statistic title="本月核销金额" :value="stats.monthAmount">
            <template #suffix>元</template>
          </el-statistic>
        </el-col>
      </el-row>

      <el-row :gutter="20">
        <el-col :span="12">
          <el-card>
            <template #header><span>近7天核销趋势</span></template>
            <div ref="trendChartRef" style="width: 100%; height: 300px"></div>
          </el-card>
        </el-col>
        <el-col :span="12">
          <el-card>
            <template #header><span>核销类型分布</span></template>
            <div ref="pieChartRef" style="width: 100%; height: 300px"></div>
          </el-card>
        </el-col>
      </el-row>

      <el-row :gutter="20" style="margin-top: 20px">
        <el-col :span="12">
          <el-card>
            <template #header><span>各景点核销排行</span></template>
            <el-table :data="attractionRanking" stripe>
              <el-table-column prop="rank" label="排名" width="80" type="index" />
              <el-table-column prop="name" label="景点名称" min-width="150" />
              <el-table-column prop="count" label="核销次数" width="120" />
              <el-table-column prop="amount" label="核销金额" width="120">
                <template #default="{ row }">
                  <span style="color: #F56C6C; font-weight: bold">¥{{ row.amount }}</span>
                </template>
              </el-table-column>
            </el-table>
          </el-card>
        </el-col>
        <el-col :span="12">
          <el-card>
            <template #header><span>核销员TOP 5</span></template>
            <el-table :data="staffRanking" stripe>
              <el-table-column prop="rank" label="排名" width="80" type="index" />
              <el-table-column prop="name" label="核销员" width="120" />
              <el-table-column prop="attractionName" label="所属景点" min-width="150" />
              <el-table-column prop="count" label="核销次数" width="120" />
              <el-table-column prop="todayCount" label="今日" width="80" />
            </el-table>
          </el-card>
        </el-col>
      </el-row>
    </el-card>
  </div>
</template>

<script>
import { ref, reactive, onMounted, onUnmounted } from 'vue';

export default {
  name: 'VerificationStats',
  setup() {
    const trendChartRef = ref(null);
    const pieChartRef = ref(null);
    let trendChart = null;
    let pieChart = null;

    const stats = reactive({
      todayCount: 128, todayAmount: 18650,
      monthCount: 3856, monthAmount: 568200
    });

    const attractionRanking = ref([
      { name: '故宫博物院', count: 1256, amount: 75360 },
      { name: '八达岭长城', count: 980, amount: 39200 },
      { name: '颐和园', count: 756, amount: 22680 },
      { name: '天坛公园', count: 520, amount: 7800 },
      { name: '圆明园', count: 344, amount: 3440 }
    ]);

    const staffRanking = ref([
      { name: '张伟', attractionName: '故宫博物院', count: 156, todayCount: 12 },
      { name: '李娜', attractionName: '八达岭长城', count: 98, todayCount: 8 },
      { name: '王强', attractionName: '颐和园', count: 75, todayCount: 5 },
      { name: '赵丽', attractionName: '天坛公园', count: 45, todayCount: 3 },
      { name: '孙鹏', attractionName: '圆明园', count: 32, todayCount: 2 }
    ]);

    const initCharts = () => {
      const echarts = require('echarts');

      trendChart = echarts.init(trendChartRef.value);
      trendChart.setOption({
        tooltip: { trigger: 'axis' },
        legend: { data: ['核销笔数', '核销金额'] },
        grid: { left: '3%', right: '4%', bottom: '3%', containLabel: true },
        xAxis: {
          type: 'category',
          data: ['03-18', '03-19', '03-20', '03-21', '03-22', '03-23', '03-24']
        },
        yAxis: [
          { type: 'value', name: '笔数' },
          { type: 'value', name: '金额', position: 'right' }
        ],
        series: [
          {
            name: '核销笔数', type: 'bar',
            data: [98, 105, 120, 110, 130, 145, 128],
            itemStyle: { color: '#409EFF', borderRadius: [4, 4, 0, 0] }
          },
          {
            name: '核销金额', type: 'line', yAxisIndex: 1, smooth: true,
            data: [12000, 13500, 15000, 14200, 16800, 18500, 18650],
            itemStyle: { color: '#67C23A' }
          }
        ]
      });

      pieChart = echarts.init(pieChartRef.value);
      pieChart.setOption({
        tooltip: { trigger: 'item', formatter: '{b}: {c} ({d}%)' },
        legend: { bottom: '5%', left: 'center' },
        series: [{
          type: 'pie', radius: ['40%', '70%'],
          avoidLabelOverlap: false,
          itemStyle: { borderRadius: 10, borderColor: '#fff', borderWidth: 2 },
          label: { show: false, position: 'center' },
          emphasis: { label: { show: true, fontSize: 18, fontWeight: 'bold' } },
          labelLine: { show: false },
          data: [
            { value: 580, name: '景点门票', itemStyle: { color: '#409EFF' } },
            { value: 320, name: '酒店预订', itemStyle: { color: '#67C23A' } },
            { value: 200, name: '餐饮消费', itemStyle: { color: '#E6A23C' } }
          ]
        }]
      });
    };

    const handleResize = () => {
      trendChart?.resize();
      pieChart?.resize();
    };

    onMounted(() => {
      setTimeout(initCharts, 100);
      window.addEventListener('resize', handleResize);
    });

    onUnmounted(() => {
      window.removeEventListener('resize', handleResize);
      trendChart?.dispose();
      pieChart?.dispose();
    });

    return { stats, attractionRanking, staffRanking, trendChartRef, pieChartRef };
  }
};
</script>

<style scoped>
</style>
