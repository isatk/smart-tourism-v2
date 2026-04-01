<template>
  <div class="roles">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>角色管理</span>
          <el-button type="primary" @click="handleAdd">
            <el-icon><Plus /></el-icon>添加角色
          </el-button>
        </div>
      </template>

      <el-table :data="tableData" v-loading="loading" stripe>
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="name" label="角色名称" width="150" />
        <el-table-column prop="code" label="角色代码" width="150" />
        <el-table-column prop="description" label="描述" min-width="200" />
        <el-table-column prop="userCount" label="用户数" width="100" />
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="row.status === 'active' ? 'success' : 'danger'">
              {{ row.status === 'active' ? '启用' : '禁用' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="创建时间" width="180" />
        <el-table-column label="操作" width="200" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" @click="handleEdit(row)">编辑</el-button>
            <el-button link type="primary" @click="handlePermission(row)">权限</el-button>
            <el-button link type="danger" @click="handleDelete(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
    </el-card>

    <el-dialog v-model="dialogVisible" :title="isEdit ? '编辑角色' : '添加角色'" width="500px">
      <el-form :model="form" :rules="rules" ref="formRef" label-width="100px">
        <el-form-item label="角色名称" prop="name">
          <el-input v-model="form.name" placeholder="请输入角色名称" />
        </el-form-item>
        <el-form-item label="角色代码" prop="code">
          <el-input v-model="form.code" placeholder="请输入角色代码" :disabled="isEdit" />
        </el-form-item>
        <el-form-item label="描述" prop="description">
          <el-input v-model="form.description" type="textarea" :rows="3" />
        </el-form-item>
        <el-form-item label="状态" prop="status">
          <el-radio-group v-model="form.status">
            <el-radio value="active">启用</el-radio>
            <el-radio value="inactive">禁用</el-radio>
          </el-radio-group>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmit">确定</el-button>
      </template>
    </el-dialog>

    <el-dialog v-model="permissionVisible" title="分配权限" width="600px">
      <el-tree
        ref="treeRef"
        :data="menuTree"
        :props="{ label: 'name', children: 'children' }"
        node-key="id"
        :default-expand-all="true"
        show-checkbox
        :default-checked-keys="checkedMenus"
      />
      <template #footer>
        <el-button @click="permissionVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSavePermission">保存</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script>
import { ref, reactive, onMounted } from 'vue';
import { ElMessage, ElMessageBox } from 'element-plus';

export default {
  name: 'Roles',
  setup() {
    const loading = ref(false);
    const dialogVisible = ref(false);
    const permissionVisible = ref(false);
    const isEdit = ref(false);
    const formRef = ref(null);
    const treeRef = ref(null);
    const currentRole = ref(null);
    const checkedMenus = ref([]);

    const form = reactive({
      id: null,
      name: '',
      code: '',
      description: '',
      status: 'active'
    });

    const rules = {
      name: [{ required: true, message: '请输入角色名称', trigger: 'blur' }],
      code: [{ required: true, message: '请输入角色代码', trigger: 'blur' }]
    };

    const tableData = ref([
      { id: 1, name: '超级管理员', code: 'super_admin', description: '拥有系统所有权限', userCount: 1, status: 'active', createTime: '2026-01-01' },
      { id: 2, name: '运营管理员', code: 'operator', description: '负责日常运营管理', userCount: 3, status: 'active', createTime: '2026-01-05' },
      { id: 3, name: '财务管理员', code: 'finance', description: '负责财务相关操作', userCount: 2, status: 'active', createTime: '2026-01-10' },
      { id: 4, name: '内容编辑', code: 'editor', description: '负责内容编辑和发布', userCount: 5, status: 'active', createTime: '2026-02-01' }
    ]);

    const menuTree = ref([
      {
        id: 1,
        name: '数据概览',
        children: [
          { id: 11, name: '查看数据' },
          { id: 12, name: '导出报表' }
        ]
      },
      {
        id: 2,
        name: '内容管理',
        children: [
          { id: 21, name: '景点管理' },
          { id: 22, name: '酒店管理' },
          { id: 23, name: '餐饮管理' }
        ]
      },
      {
        id: 3,
        name: '订单管理',
        children: [
          { id: 31, name: '查看订单' },
          { id: 32, name: '处理退款' }
        ]
      },
      {
        id: 4,
        name: '用户管理',
        children: [
          { id: 41, name: '查看用户' },
          { id: 42, name: '禁用用户' }
        ]
      },
      {
        id: 5,
        name: '优惠券管理',
        children: [
          { id: 51, name: '查看优惠券' },
          { id: 52, name: '发放优惠券' }
        ]
      },
      {
        id: 6,
        name: '系统设置',
        children: [
          { id: 61, name: '角色管理' },
          { id: 62, name: '菜单管理' },
          { id: 63, name: '操作日志' }
        ]
      }
    ]);

    const handleAdd = () => {
      isEdit.value = false;
      Object.assign(form, { id: null, name: '', code: '', description: '', status: 'active' });
      dialogVisible.value = true;
    };

    const handleEdit = (row) => {
      isEdit.value = true;
      Object.assign(form, { ...row });
      dialogVisible.value = true;
    };

    const handleDelete = async (row) => {
      await ElMessageBox.confirm('确定要删除该角色吗？', '警告', { type: 'warning' });
      tableData.value = tableData.value.filter(item => item.id !== row.id);
      ElMessage.success('删除成功');
    };

    const handleSubmit = async () => {
      const valid = await formRef.value.validate().catch(() => false);
      if (!valid) return;

      if (isEdit.value) {
        const index = tableData.value.findIndex(item => item.id === form.id);
        if (index !== -1) tableData.value[index] = { ...form };
        ElMessage.success('编辑成功');
      } else {
        form.id = Math.max(...tableData.value.map(item => item.id)) + 1;
        tableData.value.push({ ...form, userCount: 0, createTime: new Date().toISOString().split('T')[0] });
        ElMessage.success('添加成功');
      }
      dialogVisible.value = false;
    };

    const handlePermission = (row) => {
      currentRole.value = row;
      checkedMenus.value = [11, 21, 22, 23, 31];
      permissionVisible.value = true;
    };

    const handleSavePermission = () => {
      const checkedKeys = treeRef.value.getCheckedKeys();
      ElMessage.success('权限保存成功');
      permissionVisible.value = false;
    };

    onMounted(() => {
      loading.value = true;
      setTimeout(() => {
        loading.value = false;
      }, 500);
    });

    return {
      loading, dialogVisible, permissionVisible, isEdit, formRef, treeRef,
      form, rules, tableData, menuTree, checkedMenus,
      handleAdd, handleEdit, handleDelete, handleSubmit, handlePermission, handleSavePermission
    };
  }
};
</script>

<style scoped>
.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}
</style>
