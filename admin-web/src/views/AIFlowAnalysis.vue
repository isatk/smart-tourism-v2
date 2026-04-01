<template>
  <div class="flow-analysis">
    <el-card class="header-card">
      <template #header>
        <div class="card-header">
          <span>📊 AI客流分析</span>
          <div class="header-actions">
            <el-date-picker
              v-model="dateRange"
              type="daterange"
              range-separator="至"
              start-placeholder="开始日期"
              end-placeholder="结束日期"
              value-format="YYYY-MM-DD"
              @change="fetchData"
            />
            <el-button type="primary" @click="refreshData">
              <el-icon><Refresh /></el-icon>
              刷新
            </el-button>
          </div>
        </div>
      </template>

      <el-row :gutter="20">
        <el-col :span="6">
          <div class="stat-card">
            <div class="stat-icon blue">👥</div>
            <div class="stat-info">
              <div class="stat-label">今日客流</div>
              <div class="stat-value">{{ stats.today }}</div>
              <div class="stat-change" :class="stats.todayTrend > 0 ? 'up' : 'down'">
                {{ stats.todayTrend > 0 ? '↑' : '↓' }}{{ Math.abs(stats.todayTrend) }}%
              </div>
            </div>
          </div>
        </el-col>
        <el-col :span="6">
          <div class="stat-card">
            <div class="stat-icon green">⏱️</div>
            <div class="stat-info">
              <div class="stat-label">平均停留</div>
              <div class="stat-value">{{ stats.avgStay }}</div>
              <div class="stat-change up">↑ 12%</div>
            </div>
          </div>
        </el-col>
        <el-col :span="6">
          <div class="stat-card">
            <div class="stat-icon orange">🔄</div>
            <div class="stat-info">
              <div class="stat-label">今日转化</div>
              <div class="stat-value">{{ stats.conversion }}%</div>
              <div class="stat-change down">↓ 3%</div>
            </div>
          </div>
        </el-col>
        <el-col :span="6">
          <div class="stat-card">
            <div class="stat-icon purple">💰</div>
            <div class="stat-info">
              <div class="stat-label">客单价</div>
              <div class="stat-value">¥{{ stats.perCustomer }}</div>
              <div class="stat-change up">↑ 8%</div>
            </div>
          </div>
        </el-col>
      </el-row>
    </el-card>

    <el-row :gutter="20" class="charts-row">
      <el-col :span="16">
        <el-card class="chart-card">
          <template #header>
            <span>📈 24小时客流趋势</span>
          </template>
          <div ref="hourlyChartRef" class="chart-container"></div>
        </el-card>
      </el-col>
      <el-col :span="8">
        <el-card class="chart-card">
          <template #header>
            <span>🗺️ 区域分布</span>
          </template>
          <div ref="areaChartRef" class="chart-container"></div>
        </el-card>
      </el-col>
    </el-row>

    <el-row :gutter="20" class="charts-row">
      <el-col :span="12">
        <el-card class="chart-card">
          <template #header>
            <span>👥 客流类型分布</span>
          </template>
          <div ref="typeChartRef" class="chart-container"></div>
        </el-card>
      </el-col>
      <el-col :span="12">
        <el-card class="chart-card">
          <template #header>
            <span>🔥 实时热点区域</span>
          </template>
          <div class="hotspot-list">
            <div v-for="(spot, idx) in hotspots" :key="idx" class="hotspot-item">
              <span class="hotspot-rank" :class="'rank' + (idx + 1)">{{ idx + 1 }}</span>
              <div class="hotspot-info">
                <span class="hotspot-name">{{ spot.name }}</span>
                <span class="hotspot-count">{{ spot.count }}人</span>
              </div>
              <el-progress
                :percentage="spot.percentage"
                :stroke-width="10"
                :color="spot.color"
              />
            </div>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <!-- AI分析建议 -->
    <el-card class="ai-suggestions">
      <template #header>
        <span>🤖 AI智能分析建议</span>
      </template>
      <el-row :gutter="20">
        <el-col :span="8" v-for="(suggestion, idx) in suggestions" :key="idx">
          <div class="suggestion-card" :class="suggestion.type">
            <div class="suggestion-icon">{{ suggestion.icon }}</div>
            <div class="suggestion-content">
              <div class="suggestion-title">{{ suggestion.title }}</div>
              <div class="suggestion-desc">{{ suggestion.desc }}</div>
            </div>
          </div>
        </el-col>
      </el-row>
    </el-card>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted, onUnmounted } from 'vue'
import { Refresh } from '@element-plus/icons-vue'
import * as echarts from 'echarts'

// 日期范围
const dateRange = ref([])

// 统计数据
const stats = reactive({
  today: 12580,
  todayTrend: 15.3,
  avgStay: '3.5h',
  conversion: 68,
  perCustomer: 286
})

// 热点区域
const hotspots = ref([
  { name: '太和殿', count: 1850, percentage: 95, color: '#f56c6c' },
  { name: '乾清宫', count: 1620, percentage: 83, color: '#e6a23c' },
  { name: '御花园', count: 1380, percentage: 71, color: '#409eff' },
  { name: '钟表馆', count: 1050, percentage: 54, color: '#67c23a' },
  { name: '珍宝馆', count: 820, percentage: 42, color: '#909399' }
])

// AI建议
const suggestions = ref([
  {
    icon: '⏰',
    title: '错峰建议',
    desc: '10:00-12:00为高峰时段，建议提前提醒游客或开放临时通道',
    type: 'warning'
  },
  {
    icon: '🎯',
    title: '精准营销',
    desc: '下午14:00后客流下降15%，可推送限时优惠活动吸引游客',
    type: 'success'
  },
  {
    icon: '🚶',
    title: '疏导建议',
    desc: '太和殿区域密度过高，建议增加引导标识至周边低密度景区',
    type: 'info'
  }
])

// 图表refs
const hourlyChartRef = ref(null)
const areaChartRef = ref(null)
const typeChartRef = ref(null)

// 图表实例
let hourlyChart = null
let areaChart = null
let typeChart = null

// 获取数据
const fetchData = () => {
  // 模拟数据请求
  console.log('Fetching data for:', dateRange.value)
}

// 刷新数据
const refreshData = () => {
  fetchData()
}

// 初始化24小时趋势图
const initHourlyChart = () => {
  if (!hourlyChartRef.value) return
  
  hourlyChart = echarts.init(hourlyChartRef.value)
  
  const hours = Array.from({ length: 24 }, (_, i) => `${i}:00`)
  const data = [120, 80, 65, 50, 40, 35, 100, 280, 450, 620, 850, 920, 780, 650, 720, 850, 780, 620, 480, 350, 280, 220, 180, 140]

  const option = {
    tooltip: {
      trigger: 'axis'
    },
    xAxis: {
      type: 'category',
      data: hours,
      boundaryGap: false
    },
    yAxis: {
      type: 'value',
      name: '人次'
    },
    series: [
      {
        name: '客流',
        type: 'line',
        smooth: true,
        areaStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: 'rgba(64, 158, 255, 0.5)' },
            { offset: 1, color: 'rgba(64, 158, 255, 0.1)' }
          ])
        },
        lineStyle: {
          color: '#409eff',
          width: 3
        },
        itemStyle: {
          color: '#409eff'
        },
        data
      }
    ],
    grid: {
      left: 50,
      right: 20,
      top: 40,
      bottom: 30
    }
  }
  
  hourlyChart.setOption(option)
}

// 初始化区域分布图
const initAreaChart = () => {
  if (!areaChartRef.value) return
  
  areaChart = echarts.init(areaChartRef.value)
  
  const option = {
    tooltip: {
      trigger: 'item',
      formatter: '{b}: {c}人 ({d}%)'
    },
    series: [
      {
        type: 'pie',
        radius: ['40%', '70%'],
        center: ['50%', '50%'],
        data: [
          { value: 3500, name: '前殿区', itemStyle: { color: '#409eff' } },
          { value: 2800, name: '中殿区', itemStyle: { color: '#67c23a' } },
          { value: 2200, name: '后殿区', itemStyle: { color: '#e6a23c' } },
          { value: 1800, name: '侧殿区', itemStyle: { color: '#f56c6c' } },
          { value: 2280, name: '外围区', itemStyle: { color: '#909399' } }
        ],
        label: {
          formatter: '{b}\n{d}%'
        }
      }
    ]
  }
  
  areaChart.setOption(option)
}

// 初始化客流类型图
const initTypeChart = () => {
  if (!typeChartRef.value) return
  
  typeChart = echarts.init(typeChartRef.value)
  
  const option = {
    tooltip: {
      trigger: 'axis'
    },
    legend: {
      data: ['散客', '团队', 'VIP'],
      bottom: 0
    },
    xAxis: {
      type: 'category',
      data: ['周一', '周二', '周三', '周四', '周五', '周六', '周日']
    },
    yAxis: {
      type: 'value'
    },
    series: [
      {
        name: '散客',
        type: 'bar',
        stack: '总量',
        data: [3200, 3500, 3800, 3600, 4200, 5800, 5200],
        itemStyle: { color: '#409eff' }
      },
      {
        name: '团队',
        type: 'bar',
        stack: '总量',
        data: [1200, 1400, 1600, 1500, 1800, 2500, 2200],
        itemStyle: { color: '#67c23a' }
      },
      {
        name: 'VIP',
        type: 'bar',
        stack: '总量',
        data: [600, 800, 900, 850, 1000, 1500, 1200],
        itemStyle: { color: '#f56c6c' }
      }
    ],
    grid: {
      left: 50,
      right: 20,
      top: 20,
      bottom: 40
    }
  }
  
  typeChart.setOption(option)
}

// 窗口大小变化时重绘图表
const handleResize = () => {
  hourlyChart?.resize()
  areaChart?.resize()
  typeChart?.resize()
}

onMounted(() => {
  initHourlyChart()
  initAreaChart()
  initTypeChart()
  window.addEventListener('resize', handleResize)
})

onUnmounted(() => {
  window.removeEventListener('resize', handleResize)
  hourlyChart?.dispose()
  areaChart?.dispose()
  typeChart?.dispose()
})
</script>

<style scoped>
.flow-analysis {
  padding: 20px;
}

.header-card {
  margin-bottom: 20px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.header-actions {
  display: flex;
  gap: 10px;
}

.stat-card {
  display: flex;
  align-items: center;
  gap: 15px;
  padding: 20px;
  background: #f5f7fa;
  border-radius: 8px;
}

.stat-icon {
  width: 50px;
  height: 50px;
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 24px;
}

.stat-icon.blue { background: rgba(64, 158, 255, 0.2); }
.stat-icon.green { background: rgba(103, 194, 58, 0.2); }
.stat-icon.orange { background: rgba(230, 162, 60, 0.2); }
.stat-icon.purple { background: rgba(245, 108, 108, 0.2); }

.stat-info {
  flex: 1;
}

.stat-label {
  font-size: 12px;
  color: #909399;
}

.stat-value {
  font-size: 24px;
  font-weight: bold;
  margin: 4px 0;
}

.stat-change {
  font-size: 12px;
}

.stat-change.up { color: #67c23a; }
.stat-change.down { color: #f56c6c; }

.charts-row {
  margin-bottom: 20px;
}

.chart-card {
  height: 350px;
}

.chart-container {
  width: 100%;
  height: 280px;
}

.hotspot-list {
  padding: 10px 0;
}

.hotspot-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 10px 0;
  border-bottom: 1px solid #ebeef5;
}

.hotspot-item:last-child {
  border-bottom: none;
}

.hotspot-rank {
  width: 24px;
  height: 24px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 12px;
  font-weight: bold;
  color: #fff;
}

.rank1 { background: #f56c6c; }
.rank2 { background: #e6a23c; }
.rank3 { background: #909399; }
.rank4, .rank5 { background: #dcdfe6; color: #606266; }

.hotspot-info {
  flex: 1;
  display: flex;
  flex-direction: column;
}

.hotspot-name {
  font-weight: bold;
}

.hotspot-count {
  font-size: 12px;
  color: #909399;
}

.suggestion-card {
  display: flex;
  gap: 15px;
  padding: 15px;
  border-radius: 8px;
  margin-bottom: 15px;
}

.suggestion-card.warning {
  background: rgba(230, 162, 60, 0.1);
  border-left: 4px solid #e6a23c;
}

.suggestion-card.success {
  background: rgba(103, 194, 58, 0.1);
  border-left: 4px solid #67c23a;
}

.suggestion-card.info {
  background: rgba(64, 158, 255, 0.1);
  border-left: 4px solid #409eff;
}

.suggestion-icon {
  font-size: 28px;
}

.suggestion-title {
  font-weight: bold;
  margin-bottom: 4px;
}

.suggestion-desc {
  font-size: 12px;
  color: #606266;
}
</style>
