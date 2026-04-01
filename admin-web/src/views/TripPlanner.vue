<template>
  <div class="trip-planner">
    <!-- 顶部导航 -->
    <div class="planner-header">
      <h2>🗺️ AI智能旅行规划</h2>
      <p class="subtitle">输入您的旅行需求，AI自动生成完整行程</p>
    </div>

    <!-- 搜索表单 -->
    <div class="search-form">
      <el-card class="search-card">
        <el-form :model="form" label-width="100px">
          <el-row :gutter="20">
            <el-col :span="12">
              <el-form-item label="目的地">
                <el-input 
                  v-model="form.city" 
                  placeholder="例如: 杭州、北京、上海"
                  clearable
                >
                  <template #prefix>
                    <span>📍</span>
                  </template>
                </el-input>
              </el-form-item>
            </el-col>
            <el-col :span="6">
              <el-form-item label="旅行天数">
                <el-input-number 
                  v-model="form.days" 
                  :min="1" 
                  :max="7" 
                  placeholder="天数"
                />
              </el-form-item>
            </el-col>
            <el-col :span="6">
              <el-form-item label="出行人数">
                <el-input-number 
                  v-model="form.travelers" 
                  :min="1" 
                  :max="10" 
                  placeholder="人数"
                />
              </el-form-item>
            </el-col>
          </el-row>

          <el-row :gutter="20">
            <el-col :span="12">
              <el-form-item label="出发日期">
                <el-date-picker
                  v-model="form.startDate"
                  type="date"
                  placeholder="选择出发日期"
                  format="YYYY-MM-DD"
                  value-format="YYYY-MM-DD"
                  :disabled-date="disabledDate"
                  style="width: 100%"
                />
              </el-form-item>
            </el-col>
            <el-col :span="12">
              <el-form-item label="预算偏好">
                <el-select v-model="form.budget" placeholder="选择预算" style="width: 100%">
                  <el-option label="💰 经济实惠" value="economy" />
                  <el-option label="💵 适中舒适" value="moderate" />
                  <el-option label="💎 高端豪华" value="luxury" />
                </el-select>
              </el-form-item>
            </el-col>
          </el-row>

          <el-row :gutter="20">
            <el-col :span="24">
              <el-form-item label="特殊需求">
                <el-checkbox-group v-model="form.preferences">
                  <el-checkbox label="带老人">👴 带老人</el-checkbox>
                  <el-checkbox label="带儿童">👶 带儿童</el-checkbox>
                  <el-checkbox label="亲子游">👨‍👩‍👧 亲子游</el-checkbox>
                  <el-checkbox label="情侣出行">💑 情侣出行</el-checkbox>
                  <el-checkbox label="商务差旅">💼 商务差旅</el-checkbox>
                </el-checkbox-group>
              </el-form-item>
            </el-col>
          </el-row>

          <el-row>
            <el-col :span="24" class="submit-col">
              <el-button 
                type="primary" 
                size="large" 
                :loading="loading"
                @click="generatePlan"
              >
                🚀 开始AI规划
              </el-button>
            </el-col>
          </el-row>
        </el-form>
      </el-card>
    </div>

    <!-- 加载状态 -->
    <div v-if="loading" class="loading-section">
      <el-card class="loading-card">
        <div class="loading-animation">
          <el-icon class="is-loading"><Loading /></el-icon>
          <span>AI正在为您规划行程...</span>
        </div>
        <el-progress 
          :percentage="progress" 
          :format="formatProgress"
          :stroke-width="20"
        />
        <div class="progress-steps">
          <span :class="{ active: progress >= 20 }">🔍 分析需求</span>
          <span :class="{ active: progress >= 40 }">🏛️ 搜索景点</span>
          <span :class="{ active: progress >= 60 }">🌤️ 查询天气</span>
          <span :class="{ active: progress >= 80 }">🏨 推荐酒店</span>
          <span :class="{ active: progress >= 100 }">📋 生成行程</span>
        </div>
      </el-card>
    </div>

    <!-- 行程结果 -->
    <div v-if="tripPlan && !loading" class="result-section">
      <!-- 概览 -->
      <el-card class="overview-card">
        <template #header>
          <div class="card-header">
            <span>📍 {{ tripPlan.city }} {{ tripPlan.days }}日行程</span>
            <el-tag type="success">AI智能推荐</el-tag>
          </div>
        </template>
        
        <el-row :gutter="20">
          <el-col :span="8">
            <div class="stat-item">
              <div class="stat-icon">🌤️</div>
              <div class="stat-info">
                <div class="stat-label">天气</div>
                <div class="stat-value">{{ tripPlan.weather?.weather || '晴' }}</div>
              </div>
            </div>
          </el-col>
          <el-col :span="8">
            <div class="stat-item">
              <div class="stat-icon">🏨</div>
              <div class="stat-info">
                <div class="stat-label">推荐酒店</div>
                <div class="stat-value">{{ tripPlan.hotel?.name || '待定' }}</div>
              </div>
            </div>
          </el-col>
          <el-col :span="8">
            <div class="stat-item">
              <div class="stat-icon">💰</div>
              <div class="stat-info">
                <div class="stat-label">预算总计</div>
                <div class="stat-value">¥{{ tripPlan.budget?.total || 0 }}</div>
              </div>
            </div>
          </el-col>
        </el-row>
      </el-card>

      <!-- 每日行程 -->
      <el-card 
        v-for="day in tripPlan.itinerary" 
        :key="day.day"
        class="day-card"
      >
        <template #header>
          <div class="card-header">
            <span>📅 Day {{ day.day }} - {{ day.date }}</span>
            <el-tag>{{ day.description }}</el-tag>
          </div>
        </template>

        <el-timeline>
          <el-timeline-item 
            v-for="(event, idx) in day.events" 
            :key="idx"
            :icon="event.icon"
            :type="event.type"
          >
            <div class="event-content">
              <div class="event-time">{{ event.time }}</div>
              <div class="event-title">{{ event.title }}</div>
              <div v-if="event.desc" class="event-desc">{{ event.desc }}</div>
            </div>
          </el-timeline-item>
        </el-timeline>
      </el-card>

      <!-- 费用明细 -->
      <el-card class="budget-card">
        <template #header>
          <span>💰 费用明细</span>
        </template>
        <el-descriptions :column="2" border>
          <el-descriptions-item label="门票">{{ tripPlan.budget?.ticket || 0 }}元</el-descriptions-item>
          <el-descriptions-item label="餐饮">{{ tripPlan.budget?.meal || 0 }}元</el-descriptions-item>
          <el-descriptions-item label="住宿">{{ tripPlan.budget?.hotel || 0 }}元</el-descriptions-item>
          <el-descriptions-item label="交通">{{ tripPlan.budget?.traffic || 0 }}元</el-descriptions-item>
          <el-descriptions-item label="总计" class-name="total-price">
            <strong>¥{{ tripPlan.budget?.total || 0 }}</strong>
          </el-descriptions-item>
        </el-descriptions>
      </el-card>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import { ElMessage } from 'element-plus'
import { Loading } from '@element-plus/icons-vue'
import axios from 'axios'

// 表单数据
const form = reactive({
  city: '',
  days: 3,
  travelers: 2,
  startDate: '',
  budget: 'moderate',
  preferences: []
})

// 状态
const loading = ref(false)
const progress = ref(0)
const tripPlan = ref(null)

// 禁用过去日期
const disabledDate = (date) => {
  return date < new Date()
}

// 格式化进度
const formatProgress = (percentage) => {
  return `${percentage}%`
}

// 生成行程
const generatePlan = async () => {
  if (!form.city) {
    ElMessage.warning('请输入目的地')
    return
  }

  loading.value = true
  progress.value = 0
  tripPlan.value = null

  // 模拟进度
  const progressTimer = setInterval(() => {
    if (progress.value < 90) {
      progress.value += Math.random() * 15
    }
  }, 500)

  try {
    const response = await axios.post('/api/tripstar/generate', {
      city: form.city,
      days: form.days,
      travelers: form.travelers,
      budget: form.budget,
      startDate: form.startDate,
      query: `${form.city}旅行，${form.days}天，${form.travelers}人`
    })

    clearInterval(progressTimer)
    progress.value = 100

    if (response.data.code === 0) {
      tripPlan.value = response.data.data
      ElMessage.success('行程规划完成！')
    } else {
      ElMessage.error(response.data.message || '生成失败')
    }
  } catch (error) {
    clearInterval(progressTimer)
    ElMessage.error('请求失败: ' + error.message)
  } finally {
    setTimeout(() => {
      loading.value = false
    }, 500)
  }
}
</script>

<style scoped>
.trip-planner {
  padding: 20px;
}

.planner-header {
  margin-bottom: 20px;
}

.planner-header h2 {
  margin: 0 0 8px 0;
  font-size: 24px;
}

.subtitle {
  color: #909399;
  margin: 0;
}

.search-card {
  margin-bottom: 20px;
}

.submit-col {
  text-align: center;
  margin-top: 20px;
}

.loading-section {
  margin-top: 20px;
}

.loading-card {
  text-align: center;
  padding: 40px;
}

.loading-animation {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
  font-size: 18px;
  margin-bottom: 30px;
}

.progress-steps {
  display: flex;
  justify-content: space-between;
  margin-top: 20px;
  color: #909399;
}

.progress-steps span.active {
  color: #409eff;
  font-weight: bold;
}

.result-section {
  margin-top: 20px;
}

.overview-card {
  margin-bottom: 20px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.stat-item {
  display: flex;
  align-items: center;
  gap: 12px;
}

.stat-icon {
  font-size: 32px;
}

.stat-info {
  text-align: left;
}

.stat-label {
  color: #909399;
  font-size: 12px;
}

.stat-value {
  font-size: 16px;
  font-weight: bold;
}

.day-card {
  margin-bottom: 20px;
}

.event-content {
  padding: 8px 0;
}

.event-time {
  color: #409eff;
  font-size: 12px;
  margin-bottom: 4px;
}

.event-title {
  font-size: 16px;
  font-weight: bold;
}

.event-desc {
  color: #606266;
  font-size: 14px;
  margin-top: 4px;
}

.budget-card {
  margin-top: 20px;
}

.total-price {
  color: #f56c6c;
  font-size: 18px;
}
</style>
