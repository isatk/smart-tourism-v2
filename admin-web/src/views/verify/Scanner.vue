<template>
  <div class="scanner-page">
    <el-row :gutter="20">
      <!-- 左侧：扫码核销 -->
      <el-col :span="12">
        <el-card class="scan-card">
          <template #header>
            <div class="card-header">
              <span>🔍 扫码核销</span>
            </div>
          </template>

          <!-- 输入核销码 -->
          <div class="verify-input-section">
            <el-input
              v-model="verifyCode"
              placeholder="请输入或扫描核销码"
              size="large"
              clearable
              @keyup.enter="handleVerify"
            >
              <template #prefix>
                <span>📋</span>
              </template>
            </el-input>
            <el-button type="primary" size="large" @click="handleVerify" :loading="verifying">
              核销验证
            </el-button>
          </div>
        </el-card>

        <!-- 订单信息 -->
        <el-card v-if="orderInfo" class="order-card" :class="orderInfo.status">
          <template #header>
            <div class="order-header">
              <span>📋 订单信息</span>
              <el-tag :type="getStatusType(orderInfo.status)">
                {{ getStatusText(orderInfo.status) }}
              </el-tag>
            </div>
          </template>

          <div class="order-detail">
            <el-descriptions :column="2" border>
              <el-descriptions-item label="订单号">
                <span class="order-no">{{ orderInfo.order_no }}</span>
              </el-descriptions-item>
              <el-descriptions-item label="类型">
                <el-tag size="small">{{ getTypeText(orderInfo.type) }}</el-tag>
              </el-descriptions-item>
              <el-descriptions-item label="商品" :span="2">
                {{ orderInfo.item_name }}
              </el-descriptions-item>
              <el-descriptions-item label="数量">× {{ orderInfo.quantity }}</el-descriptions-item>
              <el-descriptions-item label="实付">
                <span class="price">¥{{ orderInfo.actual_price }}</span>
              </el-descriptions-item>
              <el-descriptions-item label="联系人">{{ orderInfo.contact_name }}</el-descriptions-item>
              <el-descriptions-item label="电话">{{ orderInfo.contact_phone }}</el-descriptions-item>
            </el-descriptions>
          </div>

          <!-- 操作 -->
          <div class="order-actions">
            <el-button v-if="orderInfo.status === 'paid'" type="success" size="large" @click="handleConfirmVerify">
              ✅ 确认核销
            </el-button>
            <el-button v-else-if="orderInfo.status === 'used'" type="info" size="large" disabled>
              ⏰ 已核销
            </el-button>
            <el-button v-else-if="orderInfo.status === 'pending'" type="warning" size="large" disabled>
              ⏳ 待支付
            </el-button>
          </div>
        </el-card>
      </el-col>

      <!-- 右侧：今日统计 -->
      <el-col :span="12">
        <el-row :gutter="16" class="stats-row">
          <el-col :span="12">
            <div class="stat-box success">
              <div class="stat-icon">✅</div>
              <div class="stat-content">
                <div class="stat-value">{{ todayStats.success }}</div>
                <div class="stat-label">今日核销</div>
              </div>
            </div>
          </el-col>
          <el-col :span="12">
            <div class="stat-box danger">
              <div class="stat-icon">❌</div>
              <div class="stat-content">
                <div class="stat-value">{{ todayStats.failed }}</div>
                <div class="stat-label">核销失败</div>
              </div>
            </div>
          </el-col>
        </el-row>

        <!-- 今日记录 -->
        <el-card>
          <template #header>
            <div class="card-header">
              <span>📜 今日核销记录</span>
              <el-button link type="primary" @click="loadTodayLogs">刷新</el-button>
            </div>
          </template>

          <el-table :data="todayLogs" v-loading="loadingLogs" stripe max-height="400">
            <el-table-column prop="order_no" label="订单号" width="140">
              <template #default="{ row }">
                <span class="order-no">{{ row.order_no }}</span>
              </template>
            </el-table-column>
            <el-table-column prop="item_name" label="商品" min-width="100" />
            <el-table-column prop="verify_code" label="核销码" width="100">
              <template #default="{ row }">
                <span class="verify-code">{{ row.verify_code }}</span>
              </template>
            </el-table-column>
            <el-table-column prop="result" label="结果" width="70">
              <template #default="{ row }">
                <el-tag :type="row.result === 'success' ? 'success' : 'danger'" size="small">
                  {{ row.result === 'success' ? '成功' : '失败' }}
                </el-tag>
              </template>
            </el-table-column>
            <el-table-column prop="create_time" label="时间" width="150" />
          </el-table>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script>
import { ref, reactive, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'

export default {
  name: 'ScannerVerify',
  setup() {
    const verifyCode = ref('')
    const verifying = ref(false)
    const orderInfo = ref(null)
    const todayLogs = ref([])
    const todayStats = reactive({ success: 0, failed: 0 })
    const loadingLogs = ref(false)

    const typeMap = { attraction: '景点', hotel: '酒店', restaurant: '餐饮' }
    const statusMap = { pending: '待支付', paid: '已支付', used: '已核销', refund: '已退款' }

    const getTypeText = (type) => typeMap[type] || type
    const getStatusText = (status) => statusMap[status] || status
    const getStatusType = (status) => {
      const map = { pending: 'warning', paid: 'success', used: 'info', refund: 'danger' }
      return map[status] || ''
    }

    const handleVerify = async () => {
      if (!verifyCode.value.trim()) {
        ElMessage.warning('请输入核销码')
        return
      }

      verifying.value = true
      try {
        const res = await fetch(`/api/verify/code`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ verifyCode: verifyCode.value.trim() })
        }).then(r => r.json())

        if (res.code === 0) {
          orderInfo.value = res.data
          ElMessage.success('验证成功')
        } else {
          ElMessage.error(res.message || '验证失败')
        }
      } catch (e) {
        ElMessage.error('验证失败')
      } finally {
        verifying.value = false
      }
    }

    const handleConfirmVerify = async () => {
      if (!orderInfo.value) return

      try {
        await ElMessageBox.confirm(
          `确认核销此订单?\n订单号: ${orderInfo.value.order_no}\n商品: ${orderInfo.value.item_name}`,
          '确认核销',
          { confirmButtonText: '确认', cancelButtonText: '取消', type: 'warning' }
        )

        const token = localStorage.getItem('token') || localStorage.getItem('admin_token')
        const res = await fetch(`/api/verify/execute`, {
          method: 'POST',
          headers: { 
            'Content-Type': 'application/json',
            'Authorization': token ? `Bearer ${token}` : ''
          },
          body: JSON.stringify({
            verifyCode: orderInfo.value.verify_code,
            operatorId: 1,
            operatorName: '商家'
          })
        }).then(r => r.json())

        if (res.code === 0) {
          ElMessage.success('核销成功!')
          orderInfo.value.status = 'used'
          todayStats.success++
          loadTodayLogs()
        } else {
          ElMessage.error(res.message || '核销失败')
          todayStats.failed++
        }
      } catch (e) {
        if (e !== 'cancel') {
          ElMessage.error('核销失败')
          todayStats.failed++
        }
      }
    }

    const loadTodayLogs = async () => {
      loadingLogs.value = true
      try {
        const today = new Date().toISOString().slice(0, 10)
        const res = await fetch(`/api/verify/logs?startDate=${today}&endDate=${today}`).then(r => r.json())
        if (res.code === 0) {
          todayLogs.value = res.data?.list || []
          todayStats.success = todayLogs.value.filter(l => l.result === 'success').length
          todayStats.failed = todayLogs.value.filter(l => l.result !== 'success').length
        }
      } catch (e) {
        console.error(e)
      } finally {
        loadingLogs.value = false
      }
    }

    onMounted(() => {
      loadTodayLogs()
    })

    return {
      verifyCode, verifying, orderInfo, todayLogs, todayStats, loadingLogs,
      getTypeText, getStatusText, getStatusType,
      handleVerify, handleConfirmVerify, loadTodayLogs
    }
  }
}
</script>

<style scoped>
.scanner-page {
  padding: 20px;
}

.scan-card {
  margin-bottom: 20px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.verify-input-section {
  display: flex;
  gap: 12px;
}

.verify-input-section .el-input {
  flex: 1;
}

.order-card {
  margin-bottom: 20px;
  border-top: 4px solid #409eff;
}

.order-card.paid {
  border-top-color: #67c23a;
}

.order-card.used {
  border-top-color: #909399;
}

.order-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.order-no {
  font-family: monospace;
  color: #409eff;
}

.verify-code {
  font-family: monospace;
  font-weight: bold;
  color: #409eff;
}

.price {
  color: #f56c6c;
  font-weight: bold;
}

.order-actions {
  margin-top: 20px;
  text-align: center;
}

.stats-row {
  margin-bottom: 20px;
}

.stat-box {
  display: flex;
  align-items: center;
  padding: 20px;
  border-radius: 12px;
  gap: 16px;
}

.stat-box.success {
  background: linear-gradient(135deg, #67c23a, #95d475);
  color: #fff;
}

.stat-box.danger {
  background: linear-gradient(135deg, #f56c6c, #f78989);
  color: #fff;
}

.stat-icon {
  font-size: 36px;
}

.stat-value {
  font-size: 28px;
  font-weight: bold;
}

.stat-label {
  font-size: 13px;
  opacity: 0.9;
}
</style>
