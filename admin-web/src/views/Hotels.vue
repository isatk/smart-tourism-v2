<template>
  <div class="hotels">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>酒店管理</span>
          <el-button type="primary" @click="handleAdd">
            <el-icon><Plus /></el-icon>添加酒店
          </el-button>
        </div>
      </template>

      <div class="filter-bar">
        <el-input v-model="keyword" placeholder="搜索酒店名称" style="width: 300px" clearable @clear="loadData" />
        <el-button type="primary" @click="loadData">搜索</el-button>
      </div>

      <el-table :data="tableData" v-loading="loading" stripe>
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="name" label="酒店名称" min-width="150" />
        <el-table-column prop="star" label="星级" width="100">
          <template #default="{ row }">
            <span style="color: #ff9800">{{ '★'.repeat(row.star) }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="rating" label="评分" width="100">
          <template #default="{ row }">
            <el-rate :model-value="Number(row.rating) || 5" disabled text-color="#ff9900" />
          </template>
        </el-table-column>
        <el-table-column prop="price" label="最低价" width="120">
          <template #default="{ row }">¥{{ row.price }}</template>
        </el-table-column>
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="row.status === 'active' ? 'success' : 'info'">
              {{ row.status === 'active' ? '上架' : '下架' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="200" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" @click="handleView(row)">查看</el-button>
            <el-button link type="primary" @click="handleEdit(row)">编辑</el-button>
            <el-button link type="danger" @click="handleDelete(row)">删除</el-button>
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
  </div>
</template>

<script>
import { ref, onMounted, getCurrentInstance } from 'vue';
import { ElMessage, ElMessageBox } from 'element-plus';

export default {
  name: 'Hotels',
  setup() {
    const { proxy } = getCurrentInstance();
    const axios = proxy.$axios;
    const loading = ref(false);
    const keyword = ref('');
    const currentPage = ref(1);
    const pageSize = ref(10);
    const total = ref(0);

    const tableData = ref([]);

    const loadData = async () => {
      loading.value = true;
      try {
        const res = await axios.get('/hotels', {
          params: { page: currentPage.value, pageSize: pageSize.value, keyword: keyword.value }
        });
        if (res.code === 0) {
          tableData.value = res.data.list || [];
          total.value = res.data.total || 0;
        }
      } catch (error) {
        ElMessage.error('加载数据失败');
      } finally {
        loading.value = false;
      }
    };

    const handleAdd = () => {
      router.push('/hotel-detail?new=1');
    };

    const handleView = (row) => {
      router.push(`/hotel-detail?id=${row.id}`);
    };

    const handleEdit = (row) => {
      router.push(`/hotel-detail?id=${row.id}&edit=1`);
    };

    const handleDelete = async (row) => {
      try {
        await ElMessageBox.confirm('确定要删除该酒店吗？', '警告', { type: 'warning' });
        await axios.delete(`/hotels/${row.id}`);
        loadData();
        ElMessage.success('删除成功');
      } catch (error) {
        if (error !== 'cancel') ElMessage.error('删除失败');
      }
    };

    onMounted(() => loadData());

    return {
      loading,
      tableData, keyword, currentPage, pageSize, total,
      loadData, handleAdd, handleView, handleEdit, handleDelete
    };
  }
};
</script>

<style scoped>
.card-header { display: flex; justify-content: space-between; align-items: center; }
.filter-bar { margin-bottom: 20px; display: flex; gap: 10px; }
</style>
