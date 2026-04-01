<template>
  <div class="menus">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>菜单管理</span>
          <el-button type="primary" @click="handleAdd">
            <el-icon><Plus /></el-icon>添加菜单
          </el-button>
        </div>
      </template>

      <el-table :data="tableData" row-key="id" default-expand-all :tree-props="{ children: 'children' }">
        <el-table-column prop="name" label="菜单名称" min-width="200" />
        <el-table-column prop="path" label="路由路径" min-width="200" />
        <el-table-column prop="icon" label="图标" width="120">
          <template #default="{ row }">
            <el-icon :size="20"><component :is="row.icon" /></el-icon>
          </template>
        </el-table-column>
        <el-table-column prop="component" label="组件" min-width="150" />
        <el-table-column prop="sort" label="排序" width="80" />
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="row.status === 'active' ? 'success' : 'danger'">
              {{ row.status === 'active' ? '启用' : '禁用' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="200" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" @click="handleEdit(row)">编辑</el-button>
            <el-button link type="danger" @click="handleDelete(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
    </el-card>

    <el-dialog v-model="dialogVisible" :title="isEdit ? '编辑菜单' : '添加菜单'" width="600px">
      <el-form :model="form" :rules="rules" ref="formRef" label-width="100px">
        <el-form-item label="上级菜单" prop="parentId">
          <el-tree-select
            v-model="form.parentId"
            :data="menuOptions"
            :props="{ label: 'name', value: 'id' }"
            placeholder="选择上级菜单"
            clearable
            check-strictly
            style="width: 100%"
          />
        </el-form-item>
        <el-form-item label="菜单名称" prop="name">
          <el-input v-model="form.name" placeholder="请输入菜单名称" />
        </el-form-item>
        <el-form-item label="路由路径" prop="path">
          <el-input v-model="form.path" placeholder="请输入路由路径" />
        </el-form-item>
        <el-form-item label="组件路径" prop="component">
          <el-input v-model="form.component" placeholder="请输入组件路径" />
        </el-form-item>
        <el-form-item label="菜单图标" prop="icon">
          <el-input v-model="form.icon" placeholder="请输入图标名称" />
        </el-form-item>
        <el-form-item label="排序" prop="sort">
          <el-input-number v-model="form.sort" :min="0" />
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
  </div>
</template>

<script>
import { ref, reactive, computed, onMounted } from 'vue';
import { ElMessage, ElMessageBox } from 'element-plus';

export default {
  name: 'Menus',
  setup() {
    const dialogVisible = ref(false);
    const isEdit = ref(false);
    const formRef = ref(null);

    const form = reactive({
      id: null,
      parentId: null,
      name: '',
      path: '',
      component: '',
      icon: '',
      sort: 0,
      status: 'active'
    });

    const rules = {
      name: [{ required: true, message: '请输入菜单名称', trigger: 'blur' }],
      path: [{ required: true, message: '请输入路由路径', trigger: 'blur' }]
    };

    const tableData = ref([
      { id: 1, name: '数据概览', path: '/dashboard', icon: 'Odometer', component: 'Dashboard', sort: 1, status: 'active' },
      { id: 2, name: '内容管理', path: '', icon: 'Document', component: '', sort: 2, status: 'active',
        children: [
          { id: 21, name: '景点管理', path: '/attractions', icon: 'Location', component: 'Attractions', sort: 21, status: 'active' },
          { id: 22, name: '酒店管理', path: '/hotels', icon: 'House', component: 'Hotels', sort: 22, status: 'active' },
          { id: 23, name: '餐饮管理', path: '/restaurants', icon: 'Food', component: 'Restaurants', sort: 23, status: 'active' }
        ]
      },
      { id: 3, name: '订单管理', path: '/orders', icon: 'Tickets', component: 'Orders', sort: 3, status: 'active' },
      { id: 4, name: '用户管理', path: '/users', icon: 'User', component: 'Users', sort: 4, status: 'active' },
      { id: 5, name: '优惠券管理', path: '/coupons', icon: 'Tickets', component: 'Coupons', sort: 5, status: 'active' },
      { id: 6, name: '系统设置', path: '', icon: 'Setting', component: '', sort: 6, status: 'active',
        children: [
          { id: 61, name: '角色管理', path: '/roles', icon: 'UserFilled', component: 'Roles', sort: 61, status: 'active' },
          { id: 62, name: '菜单管理', path: '/menus', icon: 'Menu', component: 'Menus', sort: 62, status: 'active' },
          { id: 63, name: '操作日志', path: '/logs', icon: 'Document', component: 'Logs', sort: 63, status: 'active' }
        ]
      }
    ]);

    const menuOptions = computed(() => {
      const flatten = (arr, result = []) => {
        arr.forEach(item => {
          result.push({ id: item.id, name: item.name });
          if (item.children) flatten(item.children, result);
        });
        return result;
      };
      return flatten(tableData.value);
    });

    const handleAdd = () => {
      isEdit.value = false;
      Object.assign(form, { id: null, parentId: null, name: '', path: '', component: '', icon: '', sort: 0, status: 'active' });
      dialogVisible.value = true;
    };

    const handleEdit = (row) => {
      isEdit.value = true;
      Object.assign(form, { ...row });
      dialogVisible.value = true;
    };

    const handleDelete = async (row) => {
      await ElMessageBox.confirm('确定要删除该菜单吗？', '警告', { type: 'warning' });
      ElMessage.success('删除成功');
    };

    const handleSubmit = async () => {
      const valid = await formRef.value.validate().catch(() => false);
      if (!valid) return;
      ElMessage.success(isEdit.value ? '编辑成功' : '添加成功');
      dialogVisible.value = false;
    };

    return {
      dialogVisible, isEdit, formRef, form, rules, tableData, menuOptions,
      handleAdd, handleEdit, handleDelete, handleSubmit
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
