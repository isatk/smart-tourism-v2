<template>
  <div class="logs">
    <el-card>
      <template #header>
        <span>操作日志</span>
      </template>

      <div class="filter-bar">
        <el-select v-model="filterForm.action" placeholder="操作类型" style="width: 150px" clearable>
          <el-option label="登录" value="login" />
          <el-option label="新增" value="create" />
          <el-option label="编辑" value="update" />
          <el-option label="删除" value="delete" />
        </el-select>
        <el-select v-model="filterForm.userId" placeholder="操作人" style="width: 150px" clearable>
          <el-option label="管理员" value="1" />
          <el-option label="运营" value="2" />
        </el-select>
        <el-date-picker
          v-model="filterForm.dateRange"
          type="daterange"
          range-separator="至"
          start-placeholder="开始日期"
          end-placeholder="结束日期"
          style="width: 300px"
        />
        <el-button type="primary" @click="loadData">搜索</el-button>
        <el-button @click="resetFilters">重置</el-button>
        <el-button type="success" @click="handleExport">
          <el-icon><Download /></el-icon>导出
        </el-button>
      </div>

      <el-table :data="tableData" v-loading="loading" stripe>
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="userName" label="操作人" width="120" />
        <el-table-column prop="action" label="操作类型" width="120">
          <template #default="{ row }">
            <el-tag :type="getActionType(row.action)">{{ getActionText(row.action) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="module" label="模块" width="120" />
        <el-table-column prop="description" label="操作描述" min-width="250" />
        <el-table-column prop="ip" label="IP地址" width="140" />
        <el-table-column prop="userAgent" label="User-Agent" min-width="200" show-overflow-tooltip />
        <el-table-column prop="createTime" label="操作时间" width="180" />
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
import { ref, reactive, onMounted } from 'vue';
import { ElMessage } from 'element-plus';

export default {
  name: 'Logs',
  setup() {
    const loading = ref(false);
    const currentPage = ref(1);
    const pageSize = ref(10);
    const total = ref(0);

    const filterForm = reactive({
      action: '',
      userId: '',
      dateRange: []
    });

    const tableData = ref([
      { id: 1, userName: 'admin', action: 'login', module: '系统', description: '用户登录系统', ip: '192.168.1.100', userAgent: 'Mozilla/5.0 Windows NT 10.0', createTime: '2026-03-24 10:30:00' },
      { id: 2, userName: 'admin', action: 'create', module: '景点', description: '添加景点：故宫博物院', ip: '192.168.1.100', userAgent: 'Mozilla/5.0 Windows NT 10.0', createTime: '2026-03-24 10:32:00' },
      { id: 3, userName: 'admin', action: 'update', module: '酒店', description: '编辑酒店信息：北京王府半岛酒店', ip: '192.168.1.100', userAgent: 'Mozilla/5.0 Windows NT 10.0', createTime: '2026-03-24 10:35:00' },
      { id: 4, userName: 'operator', action: 'update', module: '订单', description: '处理订单退款：ORD20260320001', ip: '192.168.1.101', userAgent: 'Mozilla/5.0 Windows NT 10.0', createTime: '2026-03-24 10:40:00' },
      { id: 5, userName: 'admin', action: 'delete', module: '优惠券', description: '删除优惠券：限时特惠券', ip: '192.168.1.100', userAgent: 'Mozilla/5.0 Windows NT 10.0', createTime: '2026-03-24 11:00:00' },
      { id: 6, userName: 'operator', action: 'create', module: '景点', description: '添加景点：天安门广场', ip: '192.168.1.101', userAgent: 'Mozilla/5.0 Windows NT 10.0', createTime: '2026-03-24 11:15:00' },
      { id: 7, userName: 'admin', action: 'login', module: '系统', description: '用户退出登录', ip: '192.168.1.100', userAgent: 'Mozilla/5.0 Windows NT 10.0', createTime: '2026-03-24 12:00:00' }
    ]);

    const getActionType = (action) => {
      const types = { login: 'success', create: 'primary', update: 'warning', delete: 'danger' };
      return types[action] || 'info';
    };

    const getActionText = (action) => {
      const texts = { login: '登录', create: '新增', update: '编辑', delete: '删除' };
      return texts[action] || action;
    };

    const loadData = () => {
      loading.value = true;
      setTimeout(() => {
        total.value = tableData.value.length;
        loading.value = false;
      }, 500);
    };

    const resetFilters = () => {
      Object.assign(filterForm, { action: '', userId: '', dateRange: [] });
      loadData();
    };

    const handleExport = () => {
      ElMessage.success('导出成功');
    };

    onMounted(() => loadData());

    return {
      loading, currentPage, pageSize, total, filterForm, tableData,
      loadData, resetFilters, handleExport, getActionType, getActionText
    };
  }
};
</script>

<style scoped>
.filter-bar {
  display: flex;
  gap: 10px;
  margin-bottom: 20px;
  flex-wrap: wrap;
}
</style>
