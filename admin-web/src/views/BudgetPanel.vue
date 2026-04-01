<template>
  <el-card class="budget-panel">
    <template #header>
      <div class="panel-header">
        <span>💰 费用明细</span>
        <el-tag type="success" size="small">AI智能计算</el-tag>
      </div>
    </template>

    <!-- 费用概览 -->
    <div class="budget-overview">
      <div class="total-amount">
        <span class="label">预算总计</span>
        <span class="amount">¥{{ totalAmount }}</span>
      </div>
      <div class="per-person" v-if="perPerson">
        <span class="label">人均</span>
        <span class="amount">¥{{ perPerson }} /人</span>
      </div>
    </div>

    <!-- 费用明细 -->
    <div class="budget-details">
      <div 
        v-for="item in budgetItems" 
        :key="item.name"
        class="budget-item"
      >
        <div class="item-left">
          <span class="item-icon">{{ item.icon }}</span>
          <span class="item-name">{{ item.name }}</span>
        </div>
        <div class="item-right">
          <span class="item-amount">¥{{ item.amount }}</span>
          <el-progress 
            :percentage="item.percentage" 
            :stroke-width="8"
            :show-text="false"
            :color="item.color"
          />
        </div>
      </div>
    </div>

    <!-- 费用图表 -->
    <div class="budget-chart">
      <div ref="chartContainer" class="chart-container"></div>
    </div>

    <!-- 节省建议 -->
    <div v-if="savingsTips.length" class="savings-tips">
      <div class="tips-header">
        <span>💡 节省建议</span>
      </div>
      <ul class="tips-list">
        <li v-for="(tip, idx) in savingsTips" :key="idx">
          {{ tip }}
        </li>
      </ul>
    </div>

    <!-- 导出按钮 -->
    <div class="export-actions">
      <el-button size="small" @click="exportBudget">
        📥 导出预算清单
      </el-button>
      <el-button size="small" type="primary" @click="shareBudget">
        🔗 分享行程
      </el-button>
    </div>
  </el-card>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import * as echarts from 'echarts'

const props = defineProps({
  budget: {
    type: Object,
    default: () => ({
      ticket: 0,
      meal: 0,
      hotel: 0,
      traffic: 0,
      other: 0
    })
  },
  travelers: {
    type: Number,
    default: 1
  }
})

// 计算总金额
const totalAmount = computed(() => {
  return Object.values(props.budget).reduce((sum, val) => sum + val, 0)
})

// 计算人均
const perPerson = computed(() => {
  return Math.ceil(totalAmount.value / props.travelers)
})

// 费用项目
const budgetItems = computed(() => {
  const total = totalAmount.value
  const items = [
    { name: '门票', icon: '🎫', amount: props.budget.ticket || 0, color: '#409eff' },
    { name: '餐饮', icon: '🍜', amount: props.budget.meal || 0, color: '#67c23a' },
    { name: '住宿', icon: '🏨', amount: props.budget.hotel || 0, color: '#e6a23c' },
    { name: '交通', icon: '🚗', amount: props.budget.traffic || 0, color: '#f56c6c' }
  ]
  
  return items.map(item => ({
    ...item,
    percentage: total > 0 ? Math.round((item.amount / total) * 100) : 0
  }))
})

// 节省建议
const savingsTips = computed(() => {
  const tips = []
  
  if (props.budget.hotel > 500) {
    tips.push('选择淡季出行，酒店价格可降低30-50%')
  }
  if (props.budget.ticket > 300) {
    tips.push('提前在网上购票，可享受9折优惠')
  }
  if (props.budget.traffic > 200) {
    tips.push('使用公共交通代替打车，可节省约40%交通费')
  }
  if (props.budget.meal > 200) {
    tips.push('选择当地人常去的餐厅，性价比更高')
  }
  
  return tips
})

// 图表容器
const chartContainer = ref(null)
let chart = null

// 初始化图表
const initChart = () => {
  if (!chartContainer.value) return
  
  chart = echarts.init(chartContainer.value)
  
  const option = {
    tooltip: {
      trigger: 'item',
      formatter: '{b}: ¥{c} ({d}%)'
    },
    legend: {
      orient: 'vertical',
      right: 10,
      top: 'center',
      textStyle: {
        fontSize: 12
      }
    },
    series: [
      {
        type: 'pie',
        radius: ['40%', '70%'],
        center: ['35%', '50%'],
        avoidLabelOverlap: false,
        itemStyle: {
          borderRadius: 10,
          borderColor: '#fff',
          borderWidth: 2
        },
        label: {
          show: false
        },
        emphasis: {
          label: {
            show: true,
            fontSize: 14,
            fontWeight: 'bold'
          }
        },
        data: budgetItems.value.map(item => ({
          value: item.amount,
          name: item.icon + ' ' + item.name,
          itemStyle: { color: item.color }
        }))
      }
    ]
  }
  
  chart.setOption(option)
}

// 导出预算清单
const exportBudget = () => {
  const content = `
旅行费用预算清单
================

门票: ¥${props.budget.ticket}
餐饮: ¥${props.budget.meal}
住宿: ¥${props.budget.hotel}
交通: ¥${props.budget.traffic}

总计: ¥${totalAmount.value}
人均: ¥${perPerson.value}

生成时间: ${new Date().toLocaleString()}
`.trim()

  const blob = new Blob([content], { type: 'text/plain' })
  const url = URL.createObjectURL(blob)
  const a = document.createElement('a')
  a.href = url
  a.download = '旅行预算清单.txt'
  a.click()
  URL.revokeObjectURL(url)
}

// 分享行程
const shareBudget = async () => {
  const text = `我的${props.travelers}人旅行预算：
总计 ¥${totalAmount.value} | 人均 ¥${perPerson.value}

🎫 门票: ¥${props.budget.ticket}
🍜 餐饮: ¥${props.budget.meal}
🏨 住宿: ¥${props.budget.hotel}
🚗 交通: ¥${props.budget.traffic}`

  if (navigator.share) {
    try {
      await navigator.share({ text })
    } catch (e) {
      // 用户取消分享
    }
  } else {
    await navigator.clipboard.writeText(text)
    ElMessage.success('预算已复制到剪贴板')
  }
}

import { ElMessage } from 'element-plus'

// 监听数据变化更新图表
watch(() => props.budget, () => {
  if (chart) {
    initChart()
  }
}, { deep: true })

onMounted(() => {
  initChart()
  
  // 响应窗口大小变化
  window.addEventListener('resize', () => {
    chart?.resize()
  })
})
</script>

<style scoped>
.budget-panel {
  width: 100%;
}

.panel-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.budget-overview {
  padding: 15px 0;
  border-bottom: 1px solid #ebeef5;
}

.total-amount {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 8px;
}

.total-amount .label {
  font-size: 14px;
  color: #606266;
}

.total-amount .amount {
  font-size: 28px;
  font-weight: bold;
  color: #f56c6c;
}

.per-person {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.per-person .label {
  font-size: 12px;
  color: #909399;
}

.per-person .amount {
  font-size: 14px;
  color: #409eff;
}

.budget-details {
  padding: 15px 0;
}

.budget-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 10px 0;
}

.item-left {
  display: flex;
  align-items: center;
  gap: 8px;
}

.item-icon {
  font-size: 18px;
}

.item-name {
  font-size: 14px;
  color: #606266;
}

.item-right {
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  gap: 4px;
  width: 120px;
}

.item-amount {
  font-size: 14px;
  font-weight: bold;
}

.budget-chart {
  padding: 15px 0;
  border-top: 1px solid #ebeef5;
}

.chart-container {
  width: 100%;
  height: 200px;
}

.savings-tips {
  padding: 15px;
  background: #f0f9eb;
  border-radius: 8px;
  margin-top: 15px;
}

.tips-header {
  font-size: 14px;
  font-weight: bold;
  color: #67c23a;
  margin-bottom: 8px;
}

.tips-list {
  margin: 0;
  padding-left: 20px;
  font-size: 12px;
  color: #606266;
}

.tips-list li {
  margin-bottom: 4px;
}

.export-actions {
  display: flex;
  gap: 10px;
  margin-top: 15px;
  justify-content: center;
}
</style>
