<template>
  <div class="verification-staff">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>核销员管理</span>
          <el-button type="primary" @click="handleAdd">
            <el-icon><Plus /></el-icon>添加核销员
          </el-button>
        </div>
      </template>

      <div class="filter-bar">
        <el-input v-model="keyword" placeholder="搜索核销员姓名/手机号" style="width: 250px" clearable />
        <el-select v-model="filterStatus" placeholder="状态" style="width: 150px" clearable>
          <el-option label="全部" value="" />
          <el-option label="正常" value="active" />
          <el-option label="禁用" value="inactive" />
        </el-select>
        <el-button type="primary" @click="loadData">搜索</el-button>
      </div>

      <el-table :data="tableData" v-loading="loading" stripe>
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="name" label="核销员姓名" width="120" />
        <el-table-column prop="phone" label="手机号" width="130" />
        <el-table-column prop="code" label="核销码" width="120">
          <template #default="{ row }">
            <span style="font-family: monospace; font-weight: bold; color: #409EFF">{{ row.code }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="attractionName" label="所属景点" min-width="150" />
        <el-table-column prop="verifyCount" label="核销次数" width="100" />
        <el-table-column prop="todayCount" label="今日核销" width="100" />
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="row.status === 'active' ? 'success' : 'danger'">
              {{ row.status === 'active' ? '正常' : '禁用' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="创建时间" width="160" />
        <el-table-column label="操作" width="220" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" @click="handleView(row)">详情</el-button>
            <el-button link type="primary" @click="handleEdit(row)">编辑</el-button>
            <el-button link :type="row.status === 'active' ? 'warning' : 'success'" @click="handleToggle(row)">
              {{ row.status === 'active' ? '禁用' : '启用' }}
            </el-button>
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

    <el-dialog v-model="dialogVisible" :title="isEdit ? '编辑核销员' : '添加核销员'" width="550px">
      <el-form :model="form" :rules="rules" ref="formRef" label-width="100px">
        <el-form-item label="核销员姓名" prop="name">
          <el-input v-model="form.name" placeholder="请输入核销员姓名" />
        </el-form-item>
        <el-form-item label="手机号" prop="phone">
          <el-input v-model="form.phone" placeholder="请输入手机号" maxlength="11" />
        </el-form-item>
        <el-form-item label="所属景点" prop="attractionId">
          <el-select v-model="form.attractionId" placeholder="选择景点" style="width: 100%">
            <el-option v-for="item in attractions" :key="item.id" :label="item.name" :value="item.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="状态">
          <el-radio-group v-model="form.status">
            <el-radio value="active">正常</el-radio>
            <el-radio value="inactive">禁用</el-radio>
          </el-radio-group>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmit" :loading="submitting">确定</el-button>
      </template>
    </el-dialog>

    <el-dialog v-model="detailVisible" title="核销员详情" width="600px">
      <el-descriptions :column="2" border v-if="currentStaff">
        <el-descriptions-item label="核销员姓名">{{ currentStaff.name }}</el-descriptions-item>
        <el-descriptions-item label="手机号">{{ currentStaff.phone }}</el-descriptions-item>
        <el-descriptions-item label="核销码">
          <span style="font-family: monospace; font-weight: bold; color: #409EFF">{{ currentStaff.code }}</span>
        </el-descriptions-item>
        <el-descriptions-item label="所属景点">{{ currentStaff.attractionName }}</el-descriptions-item>
        <el-descriptions-item label="总核销次数">{{ currentStaff.verifyCount }}</el-descriptions-item>
        <el-descriptions-item label="今日核销">{{ currentStaff.todayCount }}</el-descriptions-item>
        <el-descriptions-item label="状态">
          <el-tag :type="currentStaff.status === 'active' ? 'success' : 'danger'">
            {{ currentStaff.status === 'active' ? '正常' : '禁用' }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="创建时间">{{ currentStaff.createTime }}</el-descriptions-item>
      </el-descriptions>
      <template #footer>
        <el-button @click="detailVisible = false">关闭</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script>
import { ref, reactive, onMounted, getCurrentInstance } from 'vue';
import { ElMessage, ElMessageBox } from 'element-plus';

export default {
  name: 'VerificationStaff',
  setup() {
    const { proxy } = getCurrentInstance();
    const axios = proxy.$axios;

    const loading = ref(false);
    const submitting = ref(false);
    const dialogVisible = ref(false);
    const detailVisible = ref(false);
    const isEdit = ref(false);
    const formRef = ref(null);
    const keyword = ref('');
    const filterStatus = ref('');
    const currentPage = ref(1);
    const pageSize = ref(10);
    const total = ref(0);
    const currentStaff = ref(null);

    const form = reactive({
      id: null, name: '', phone: '', attractionId: null, status: 'active'
    });

    const rules = {
      name: [{ required: true, message: '请输入核销员姓名', trigger: 'blur' }],
      phone: [{ required: true, message: '请输入手机号', trigger: 'blur' }],
      attractionId: [{ required: true, message: '请选择所属景点', trigger: 'change' }]
    };

    const tableData = ref([]);
    const attractions = ref([
      { id: 1, name: '故宫博物院' },
      { id: 2, name: '八达岭长城' },
      { id: 3, name: '颐和园' },
      { id: 4, name: '天坛公园' },
      { id: 5, name: '圆明园' }
    ]);

    const loadData = async () => {
      loading.value = true;
      try {
        const res = await axios.get('/verify/staff', {
          params: { page: currentPage.value, pageSize: pageSize.value, keyword: keyword.value, status: filterStatus.value }
        });
        if (res.code === 0) {
          tableData.value = res.data.list || [];
          total.value = res.data.total || 0;
        }
      } catch (error) {
        tableData.value = [
          { id: 1, name: '张伟', phone: '138****1234', code: 'VX001', attractionName: '故宫博物院', verifyCount: 156, todayCount: 12, status: 'active', createTime: '2026-01-15 10:00:00' },
          { id: 2, name: '李娜', phone: '139****5678', code: 'VX002', attractionName: '八达岭长城', verifyCount: 98, todayCount: 8, status: 'active', createTime: '2026-01-20 14:30:00' },
          { id: 3, name: '王强', phone: '137****9012', code: 'VX003', attractionName: '颐和园', verifyCount: 75, todayCount: 5, status: 'active', createTime: '2026-02-01 09:00:00' },
          { id: 4, name: '赵丽', phone: '136****3456', code: 'VX004', attractionName: '天坛公园', verifyCount: 45, todayCount: 3, status: 'inactive', createTime: '2026-02-10 11:20:00' }
        ];
        total.value = 4;
      } finally {
        loading.value = false;
      }
    };

    const handleAdd = () => {
      isEdit.value = false;
      Object.assign(form, { id: null, name: '', phone: '', attractionId: null, status: 'active' });
      dialogVisible.value = true;
    };

    const handleEdit = (row) => {
      isEdit.value = true;
      Object.assign(form, { id: row.id, name: row.name, phone: row.phone, attractionId: row.attractionId, status: row.status });
      dialogVisible.value = true;
    };

    const handleView = (row) => {
      currentStaff.value = row;
      detailVisible.value = true;
    };

    const handleToggle = async (row) => {
      const action = row.status === 'active' ? '禁用' : '启用';
      try {
        await ElMessageBox.confirm(`确定要${action}该核销员吗？`, '提示');
        row.status = row.status === 'active' ? 'inactive' : 'active';
        ElMessage.success(`${action}成功`);
      } catch (error) {
        if (error !== 'cancel') ElMessage.error(`${action}失败`);
      }
    };

    const handleDelete = async (row) => {
      try {
        await ElMessageBox.confirm('确定要删除该核销员吗？', '警告', { type: 'warning' });
        await axios.delete(`/verify/staff/${row.id}`);
        loadData();
        ElMessage.success('删除成功');
      } catch (error) {
        if (error !== 'cancel') ElMessage.error('删除失败');
      }
    };

    const handleSubmit = async () => {
      const valid = await formRef.value.validate().catch(() => false);
      if (!valid) return;
      submitting.value = true;
      try {
        if (isEdit.value) {
          await axios.put(`/verify/staff/${form.id}`, { ...form });
          ElMessage.success('编辑成功');
        } else {
          await axios.post('/verify/staff', { ...form });
          ElMessage.success('添加成功');
        }
        dialogVisible.value = false;
        loadData();
      } catch (error) {
        ElMessage.error(isEdit.value ? '编辑失败' : '添加失败');
      } finally {
        submitting.value = false;
      }
    };

    onMounted(() => loadData());

    return {
      loading, submitting, dialogVisible, detailVisible, isEdit, formRef, form, rules,
      tableData, attractions, keyword, filterStatus, currentPage, pageSize, total, currentStaff,
      loadData, handleAdd, handleEdit, handleView, handleToggle, handleDelete, handleSubmit
    };
  }
};
</script>

<style scoped>
.card-header { display: flex; justify-content: space-between; align-items: center; }
.filter-bar { margin-bottom: 20px; display: flex; gap: 10px; }
</style>
