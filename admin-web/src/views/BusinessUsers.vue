<template>
  <div class="business-users">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>商家用户管理</span>
          <el-button type="primary" @click="handleAdd">
            <el-icon><Plus /></el-icon>添加商家用户
          </el-button>
        </div>
      </template>

      <!-- 筛选 -->
      <div class="filter-row">
        <el-select v-model="queryParams.type" placeholder="用户类型" clearable style="width: 150px; margin-right: 10px" @change="loadData">
          <el-option label="平台管理员" value="platform_admin" />
          <el-option label="景区管理员" value="scenic_spot" />
          <el-option label="酒店管理员" value="hotel" />
          <el-option label="餐厅管理员" value="restaurant" />
        </el-select>
        <el-input v-model="queryParams.keyword" placeholder="搜索用户名/姓名/商家" clearable style="width: 200px; margin-right: 10px" @change="loadData" />
        <el-button type="primary" @click="loadData">搜索</el-button>
      </div>

      <el-table :data="tableData" v-loading="loading" stripe style="margin-top: 15px">
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="username" label="用户名" width="150" />
        <el-table-column prop="realname" label="姓名" width="120" />
        <el-table-column prop="phone" label="手机号" width="130" />
        <el-table-column prop="type" label="类型" width="120">
          <template #default="{ row }">
            <el-tag :type="typeTag(row.type)">{{ typeText(row.type) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="business_name" label="所属商家" min-width="180" />
        <el-table-column prop="status" label="状态" width="80" align="center">
          <template #default="{ row }">
            <el-switch
              v-model="row.status"
              :active-value="1"
              :inactive-value="0"
              @change="handleStatusChange(row)"
            />
          </template>
        </el-table-column>
        <el-table-column prop="last_login_time" label="最后登录" width="160">
          <template #default="{ row }">{{ row.last_login_time || '从未登录' }}</template>
        </el-table-column>
        <el-table-column prop="create_time" label="创建时间" width="160" />
        <el-table-column label="操作" width="180" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" size="small" @click="handleEdit(row)">编辑</el-button>
            <el-button link type="danger" size="small" @click="handleDelete(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>

      <el-pagination
        v-if="total > 0"
        background
        layout="prev, pager, next, total"
        :total="total"
        :page-size="queryParams.pageSize"
        :current-page="queryParams.page"
        @current-change="handlePageChange"
        style="margin-top: 20px; justify-content: center"
      />
    </el-card>

    <!-- 新增/编辑弹窗 -->
    <el-dialog v-model="dialogVisible" :title="isEdit ? '编辑商家用户' : '添加商家用户'" width="550px">
      <el-form :model="form" :rules="rules" ref="formRef" label-width="100px">
        <el-form-item label="用户名" prop="username">
          <el-input v-model="form.username" :disabled="isEdit" placeholder="请输入用户名" />
        </el-form-item>
        <el-form-item label="密码" :prop="isEdit ? '' : 'password'">
          <el-input v-model="form.password" type="password" :placeholder="isEdit ? '留空则不修改密码' : '请输入密码'" show-password />
        </el-form-item>
        <el-form-item label="姓名" prop="realname">
          <el-input v-model="form.realname" placeholder="请输入真实姓名" />
        </el-form-item>
        <el-form-item label="手机号" prop="phone">
          <el-input v-model="form.phone" placeholder="请输入手机号" />
        </el-form-item>
        <el-form-item label="用户类型" prop="type">
          <el-select v-model="form.type" placeholder="请选择类型" style="width: 100%" @change="handleTypeChange">
            <el-option label="平台管理员" value="platform_admin" />
            <el-option label="景区管理员" value="scenic_spot" />
            <el-option label="酒店管理员" value="hotel" />
            <el-option label="餐厅管理员" value="restaurant" />
          </el-select>
        </el-form-item>
        <el-form-item v-if="form.type && form.type !== 'platform_admin'" label="关联商家" prop="businessId">
          <el-select v-model="form.businessId" placeholder="请选择关联商家" style="width: 100%" clearable>
            <el-option
              v-for="b in businessList"
              :key="b.id"
              :label="b.business_name"
              :value="b.id"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="状态">
          <el-switch v-model="form.status" :active-value="1" :inactive-value="0" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" :loading="submitting" @click="handleSubmit">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script>
import { ref, reactive, onMounted, getCurrentInstance } from 'vue';
import { ElMessage, ElMessageBox } from 'element-plus';

const typeTagMap = {
  platform_admin: '',
  scenic_spot: 'warning',
  hotel: 'primary',
  restaurant: 'success'
};

const typeTextMap = {
  platform_admin: '平台管理员',
  scenic_spot: '景区管理员',
  hotel: '酒店管理员',
  restaurant: '餐厅管理员'
};

export default {
  name: 'BusinessUsers',
  setup() {
    const { proxy } = getCurrentInstance();
    const loading = ref(false);
    const dialogVisible = ref(false);
    const isEdit = ref(false);
    const submitting = ref(false);
    const formRef = ref(null);
    const tableData = ref([]);
    const total = ref(0);
    const businessList = ref([]);

    const queryParams = reactive({
      type: '',
      keyword: '',
      page: 1,
      pageSize: 20
    });

    const form = reactive({
      id: null,
      username: '',
      password: '',
      realname: '',
      phone: '',
      type: '',
      businessId: null,
      businessName: '',
      status: 1
    });

    const rules = {
      username: [{ required: true, message: '请输入用户名', trigger: 'blur' }],
      password: [{ required: true, message: '请输入密码', trigger: 'blur', validator: (rule, value, callback) => {
        if (!isEdit.value && !value) callback(new Error('请输入密码'));
        else callback();
      }}],
      type: [{ required: true, message: '请选择用户类型', trigger: 'change' }]
    };

    const typeTag = (type) => typeTagMap[type] || '';
    const typeText = (type) => typeTextMap[type] || type;

    const loadData = async () => {
      loading.value = true;
      try {
        const params = new URLSearchParams({
          page: queryParams.page,
          pageSize: queryParams.pageSize,
          type: queryParams.type,
          keyword: queryParams.keyword
        });
        const res = await proxy.$axios.get(`/business/users?${params}`);
        if (res.code === 0) {
          tableData.value = res.data.list || [];
          total.value = res.data.total || 0;
        }
      } catch (e) {
        console.error('加载数据失败:', e);
      } finally {
        loading.value = false;
      }
    };

    const loadBusinessList = async (type) => {
      try {
        const res = await proxy.$axios.get(`/business/businesses?type=${type}`);
        if (res.code === 0) {
          businessList.value = res.data || [];
        }
      } catch (e) {
        businessList.value = [];
      }
    };

    const handleAdd = () => {
      isEdit.value = false;
      Object.assign(form, { id: null, username: '', password: '', realname: '', phone: '', type: '', businessId: null, businessName: '', status: 1 });
      dialogVisible.value = true;
    };

    const handleEdit = (row) => {
      isEdit.value = true;
      Object.assign(form, {
        id: row.id,
        username: row.username,
        password: '',
        realname: row.realname,
        phone: row.phone,
        type: row.type,
        businessId: row.business_id,
        businessName: row.business_name,
        status: row.status
      });
      dialogVisible.value = true;
      if (row.type && row.type !== 'platform_admin') {
        loadBusinessList(row.type);
      }
    };

    const handleTypeChange = (type) => {
      form.businessId = null;
      form.businessName = '';
      if (type && type !== 'platform_admin') {
        loadBusinessList(type);
      }
    };

    const handleDelete = async (row) => {
      await ElMessageBox.confirm('确定要删除该商家用户吗？', '警告', { type: 'warning' });
      try {
        const res = await proxy.$axios.delete(`/business/users/${row.id}`);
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

    const handleStatusChange = async (row) => {
      try {
        const res = await proxy.$axios.put(`/business/users/${row.id}`, {
          realname: row.realname,
          phone: row.phone,
          type: row.type,
          businessId: row.business_id,
          businessName: row.business_name,
          status: row.status
        });
        if (res.code === 0) {
          ElMessage.success('状态更新成功');
        } else {
          ElMessage.error(res.message || '更新失败');
        }
      } catch (e) {
        ElMessage.error('更新失败');
      }
    };

    const handleSubmit = async () => {
      const valid = await formRef.value.validate().catch(() => false);
      if (!valid) return;

      // 设置businessName
      if (form.businessId) {
        const b = businessList.value.find(item => String(item.id) === String(form.businessId));
        form.businessName = b ? b.business_name : '';
      }

      submitting.value = true;
      try {
        let res;
        if (isEdit.value) {
          res = await proxy.$axios.put(`/business/users/${form.id}`, form);
        } else {
          res = await proxy.$axios.post('/business/users', form);
        }
        if (res.code === 0) {
          ElMessage.success(isEdit.value ? '编辑成功' : '添加成功');
          dialogVisible.value = false;
          loadData();
        } else {
          ElMessage.error(res.message || '操作失败');
        }
      } catch (e) {
        ElMessage.error('操作失败');
      } finally {
        submitting.value = false;
      }
    };

    const handlePageChange = (page) => {
      queryParams.page = page;
      loadData();
    };

    onMounted(() => {
      loadData();
    });

    return {
      loading, dialogVisible, isEdit, submitting, formRef,
      tableData, total, queryParams, form, rules, businessList,
      typeTag, typeText,
      loadData, handleAdd, handleEdit, handleDelete, handleStatusChange,
      handleSubmit, handlePageChange, handleTypeChange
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

.filter-row {
  display: flex;
  align-items: center;
}
</style>
