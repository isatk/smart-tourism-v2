<template>
  <div class="users">
    <el-card>
      <template #header>
        <span>用户管理</span>
      </template>

      <div class="filter-bar">
        <el-input v-model="keyword" placeholder="搜索用户名/手机号" style="width: 250px" clearable @clear="loadData" />
        <el-select v-model="filterStatus" placeholder="状态" style="width: 140px" clearable>
          <el-option label="全部" value="" />
          <el-option label="正常" value="active" />
          <el-option label="禁用" value="disabled" />
        </el-select>
        <el-button type="primary" @click="loadData">搜索</el-button>
      </div>

      <el-table :data="tableData" v-loading="loading" stripe>
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="username" label="用户名" width="120" />
        <el-table-column prop="phone" label="手机号" width="130" />
        <el-table-column prop="email" label="邮箱" min-width="180" />
        <el-table-column prop="orders" label="订单数" width="100" />
        <el-table-column prop="balance" label="余额" width="100">
          <template #default="{ row }">
            ¥{{ row.balance }}
          </template>
        </el-table-column>
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="row.status === 'active' ? 'success' : 'danger'">
              {{ row.status === 'active' ? '正常' : '禁用' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="注册时间" width="160" />
        <el-table-column label="操作" width="200" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" @click="handleView(row)">详情</el-button>
            <el-button link :type="row.status === 'active' ? 'danger' : 'success'" @click="handleToggle(row)">
              {{ row.status === 'active' ? '禁用' : '启用' }}
            </el-button>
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

    <el-dialog v-model="detailVisible" title="用户详情" width="750px">
      <el-tabs v-if="currentUser" v-model="activeTab">
        <el-tab-pane label="基本信息" name="info">
          <el-descriptions :column="2" border>
            <el-descriptions-item label="用户ID">{{ currentUser.id }}</el-descriptions-item>
            <el-descriptions-item label="用户名">{{ currentUser.username }}</el-descriptions-item>
            <el-descriptions-item label="手机号">{{ currentUser.phone }}</el-descriptions-item>
            <el-descriptions-item label="邮箱">{{ currentUser.email }}</el-descriptions-item>
            <el-descriptions-item label="余额">
              <span style="color: #F56C6C; font-weight: bold">¥{{ currentUser.balance }}</span>
            </el-descriptions-item>
            <el-descriptions-item label="订单数">{{ currentUser.orders }}</el-descriptions-item>
            <el-descriptions-item label="状态">
              <el-tag :type="currentUser.status === 'active' ? 'success' : 'danger'">
                {{ currentUser.status === 'active' ? '正常' : '禁用' }}
              </el-tag>
            </el-descriptions-item>
            <el-descriptions-item label="注册时间">{{ currentUser.createTime }}</el-descriptions-item>
            <el-descriptions-item label="最近登录" :span="2">{{ currentUser.lastLoginTime }}</el-descriptions-item>
          </el-descriptions>
        </el-tab-pane>
        <el-tab-pane label="订单记录" name="orders">
          <el-table :data="userOrders" stripe size="small" max-height="300">
            <el-table-column prop="orderNo" label="订单号" width="180" />
            <el-table-column prop="type" label="类型" width="100">
              <template #default="{ row }">
                <el-tag size="small">{{ typeMap[row.type] }}</el-tag>
              </template>
            </el-table-column>
            <el-table-column prop="itemName" label="内容" min-width="150" />
            <el-table-column prop="amount" label="金额" width="100">
              <template #default="{ row }">
                <span style="color: #F56C6C; font-weight: bold">¥{{ row.amount }}</span>
              </template>
            </el-table-column>
            <el-table-column prop="status" label="状态" width="100">
              <template #default="{ row }">
                <el-tag :type="statusType[row.status]" size="small">{{ statusMap[row.status] }}</el-tag>
              </template>
            </el-table-column>
            <el-table-column prop="createTime" label="时间" width="160" />
          </el-table>
        </el-tab-pane>
        <el-tab-pane label="账户变动" name="balance">
          <el-table :data="balanceRecords" stripe size="small" max-height="300">
            <el-table-column prop="time" label="时间" width="160" />
            <el-table-column prop="type" label="类型" width="100">
              <template #default="{ row }">
                <el-tag :type="row.type === 'income' ? 'success' : 'warning'" size="small">
                  {{ row.type === 'income' ? '充值' : '消费' }}
                </el-tag>
              </template>
            </el-table-column>
            <el-table-column prop="amount" label="金额" width="120">
              <template #default="{ row }">
                <span :style="{ color: row.type === 'income' ? '#67C23A' : '#F56C6C', fontWeight: 'bold' }">
                  {{ row.type === 'income' ? '+' : '-' }}¥{{ row.amount }}
                </span>
              </template>
            </el-table-column>
            <el-table-column prop="balance" label="余额" width="120">¥{{ '' }}</el-table-column>
            <el-table-column prop="remark" label="备注" min-width="150" />
          </el-table>
        </el-tab-pane>
      </el-tabs>
      <template #footer>
        <el-button @click="detailVisible = false">关闭</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script>
import { ref, reactive, onMounted, getCurrentInstance } from 'vue';
import { useRouter } from 'vue-router';
import { ElMessage, ElMessageBox } from 'element-plus';

export default {
  name: 'Users',
  setup() {
    const { proxy } = getCurrentInstance();
    const router = useRouter();
    const axios = proxy.$axios;

    const loading = ref(false);
    const keyword = ref('');
    const filterStatus = ref('');
    const currentPage = ref(1);
    const pageSize = ref(10);
    const total = ref(0);
    const detailVisible = ref(false);
    const currentUser = ref(null);
    const activeTab = ref('info');

    const typeMap = { attraction: '景点', hotel: '酒店', restaurant: '餐饮' };
    const statusMap = { pending: '待支付', paid: '已支付', used: '已完成', refund: '已退款' };
    const statusType = { pending: 'warning', paid: 'success', used: 'info', refund: 'danger' };

    const tableData = ref([]);
    const userOrders = ref([]);
    const balanceRecords = ref([
      { time: '2026-03-24 10:30:00', type: 'income', amount: 500, balance: 500, remark: '余额充值' },
      { time: '2026-03-24 11:00:00', type: 'expense', amount: 120, balance: 380, remark: '购买故宫门票' },
      { time: '2026-03-23 15:20:00', type: 'expense', amount: 2580, balance: 500, remark: '预订酒店' },
      { time: '2026-03-20 09:00:00', type: 'income', amount: 1000, balance: 3080, remark: '余额充值' }
    ]);

    const loadData = async () => {
      loading.value = true;
      try {
        const res = await axios.get('/users', {
          params: { page: currentPage.value, pageSize: pageSize.value, keyword: keyword.value, status: filterStatus.value }
        });
        if (res.code === 0) {
          tableData.value = res.data.list || [];
          total.value = res.data.total || 0;
        }
      } catch (error) {
        tableData.value = [
          { id: 1, username: '张三', phone: '138****8888', email: 'zhangsan@example.com', orders: 12, balance: 500, status: 'active', createTime: '2026-01-15 10:30:00', lastLoginTime: '2026-03-24 10:30:00' },
          { id: 2, username: '李四', phone: '139****9999', email: 'lisi@example.com', orders: 8, balance: 200, status: 'active', createTime: '2026-02-20 14:20:00', lastLoginTime: '2026-03-23 15:00:00' },
          { id: 3, username: '王五', phone: '137****7777', email: 'wangwu@example.com', orders: 5, balance: 0, status: 'active', createTime: '2026-03-01 09:15:00', lastLoginTime: '2026-03-22 11:00:00' },
          { id: 4, username: '赵六', phone: '136****6666', email: 'zhaoliu@example.com', orders: 3, balance: 100, status: 'disabled', createTime: '2026-03-10 16:45:00', lastLoginTime: '2026-03-21 09:00:00' }
        ];
        total.value = 4;
      } finally {
        loading.value = false;
      }
    };

    const handleView = (row) => {
      router.push(`/user-detail?id=${row.id}`);
    };

    const handleToggle = async (row) => {
      const action = row.status === 'active' ? '禁用' : '启用';
      try {
        await ElMessageBox.confirm(`确定要${action}该用户吗？`, '提示');
        await axios.put(`/users/${row.id}/status`, { status: row.status === 'active' ? 'disabled' : 'active' });
        row.status = row.status === 'active' ? 'disabled' : 'active';
        ElMessage.success(`${action}成功`);
      } catch (error) {
        if (error !== 'cancel') ElMessage.error(`${action}失败`);
      }
    };

    onMounted(() => loadData());

    return {
      loading, keyword, filterStatus, currentPage, pageSize, total,
      tableData, detailVisible, currentUser, activeTab,
      userOrders, balanceRecords, typeMap, statusMap, statusType,
      loadData, handleView, handleToggle
    };
  }
};
</script>

<style scoped>
.filter-bar { margin-bottom: 20px; display: flex; gap: 10px; }
</style>
