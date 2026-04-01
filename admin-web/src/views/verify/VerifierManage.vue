<template>
  <div class="verifier-manage">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>核销员管理</span>
          <el-button type="primary" @click="handleAdd">
            <el-icon><Plus /></el-icon>添加核销员
          </el-button>
        </div>
      </template>

      <el-table :data="tableData" v-loading="loading" stripe>
        <el-table-column prop="id" label="ID" width="70" />
        <el-table-column prop="name" label="姓名" width="120" />
        <el-table-column prop="phone" label="手机号" width="140" />
        <el-table-column prop="code" label="工号" width="120">
          <template #default="{ row }">
            <span style="font-family: monospace; color: #409EFF">{{ row.code || '-' }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="status" label="状态" width="90">
          <template #default="{ row }">
            <el-tag :type="row.status === 1 ? 'success' : 'danger'" size="small">
              {{ row.status === 1 ? '正常' : '禁用' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="create_time" label="创建时间" width="160" />
        <el-table-column label="操作" width="200" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" @click="handleEdit(row)">编辑</el-button>
            <el-button link :type="row.status === 1 ? 'warning' : 'success'" @click="handleToggle(row)">
              {{ row.status === 1 ? '禁用' : '启用' }}
            </el-button>
            <el-button link type="danger" @click="handleDelete(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
    </el-card>

    <!-- 添加/编辑弹窗 -->
    <el-dialog v-model="dialogVisible" :title="dialogTitle" width="420px" align-center>
      <el-form :model="form" :rules="rules" ref="formRef" label-width="80px">
        <el-form-item label="姓名" prop="name">
          <el-input v-model="form.name" placeholder="请输入核销员姓名" />
        </el-form-item>
        <el-form-item label="手机号" prop="phone">
          <el-input v-model="form.phone" placeholder="请输入手机号" />
        </el-form-item>
        <el-form-item label="工号" prop="code">
          <el-input v-model="form.code" placeholder="可选，核销员工号" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSave" :loading="saving">保存</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script>
import { ref, reactive, onMounted } from 'vue';
import { ElMessage, ElMessageBox } from 'element-plus';
import { Plus } from '@element-plus/icons-vue';

export default {
  name: 'VerifierManage',
  components: { Plus },
  setup() {
    const loading = ref(false);
    const saving = ref(false);
    const dialogVisible = ref(false);
    const dialogTitle = ref('添加核销员');
    const formRef = ref(null);
    const tableData = ref([]);
    const form = reactive({ id: null, name: '', phone: '', code: '' });

    const rules = {
      name: [{ required: true, message: '请输入姓名', trigger: 'blur' }],
      phone: [
        { required: true, message: '请输入手机号', trigger: 'blur' },
        { pattern: /^1[3-9]\d{9}$/, message: '手机号格式不正确', trigger: 'blur' }
      ]
    };

    const loadData = async () => {
      loading.value = true;
      try {
        const res = await this.$axios.get('/verify/staff');
        if (res.code === 0) tableData.value = res.data || [];
      } catch (e) {
        console.error(e);
      } finally {
        loading.value = false;
      }
    };

    const handleAdd = () => {
      dialogTitle.value = '添加核销员';
      Object.assign(form, { id: null, name: '', phone: '', code: '' });
      dialogVisible.value = true;
    };

    const handleEdit = (row) => {
      dialogTitle.value = '编辑核销员';
      Object.assign(form, { id: row.id, name: row.name, phone: row.phone, code: row.code || '' });
      dialogVisible.value = true;
    };

    const handleSave = async () => {
      const valid = await formRef.value.validate().catch(() => false);
      if (!valid) return;
      saving.value = true;
      try {
        let res;
        if (form.id) {
          res = await this.$axios.put(`/verify/staff/${form.id}`, { name: form.name, phone: form.phone, code: form.code });
        } else {
          res = await this.$axios.post('/verify/staff', { name: form.name, phone: form.phone, code: form.code });
        }
        if (res.code === 0) {
          ElMessage.success('保存成功');
          dialogVisible.value = false;
          loadData();
        } else {
          ElMessage.error(res.message || '保存失败');
        }
      } catch (e) {
        ElMessage.error('保存失败');
      } finally {
        saving.value = false;
      }
    };

    const handleToggle = async (row) => {
      const action = row.status === 1 ? '禁用' : '启用';
      await ElMessageBox.confirm(`确定要${action}该核销员吗？`, '提示');
      try {
        const res = await this.$axios.put(`/verify/staff/${row.id}`, { status: row.status === 1 ? 0 : 1 });
        if (res.code === 0) {
          ElMessage.success(`${action}成功`);
          loadData();
        } else {
          ElMessage.error(res.message || '操作失败');
        }
      } catch (e) {
        ElMessage.error('操作失败');
      }
    };

    const handleDelete = async (row) => {
      await ElMessageBox.confirm('确定要删除该核销员吗？', '警告', { type: 'warning' });
      try {
        const res = await this.$axios.delete(`/verify/staff/${row.id}`);
        if (res.code === 0) {
          ElMessage.success('删除成功');
          loadData();
        } else {
          ElMessage.error(res.message || '删除失败');
        }
      } catch (e) {
        ElMessage.error('删除失败');
      }
    };

    onMounted(() => loadData());

    return {
      loading, saving, dialogVisible, dialogTitle, formRef,
      tableData, form, rules,
      loadData, handleAdd, handleEdit, handleSave, handleToggle, handleDelete
    };
  }
};
</script>

<style scoped>
.card-header { display: flex; justify-content: space-between; align-items: center; }
</style>
