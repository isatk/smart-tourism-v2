<template>
  <div class="ticket-types">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>票种管理</span>
          <el-button type="primary" @click="handleAdd">
            <el-icon><Plus /></el-icon>添加票种
          </el-button>
        </div>
      </template>

      <div class="filter-bar">
        <el-select v-model="filterAttraction" placeholder="选择景点" style="width: 220px" clearable>
          <el-option v-for="item in attractions" :key="item.id" :label="item.name" :value="item.id" />
        </el-select>
        <el-button type="primary" @click="loadData">搜索</el-button>
      </div>

      <el-table :data="tableData" v-loading="loading" stripe>
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="name" label="票种名称" min-width="150" />
        <el-table-column prop="attractionName" label="所属景点" width="150" />
        <el-table-column prop="price" label="价格" width="120">
          <template #default="{ row }">
            <span style="color: #F56C6C; font-weight: bold">¥{{ row.price }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="stock" label="库存" width="100">
          <template #default="{ row }">
            <span :style="{ color: row.stock < 10 ? '#F56C6C' : '#67C23A' }">{{ row.stock }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="validityDays" label="有效期" width="100">
          <template #default="{ row }">
            {{ row.validityDays }}天
          </template>
        </el-table-column>
        <el-table-column prop="refundable" label="支持退款" width="100">
          <template #default="{ row }">
            <el-tag :type="row.refundable ? 'success' : 'info'" size="small">
              {{ row.refundable ? '是' : '否' }}
            </el-tag>
          </template>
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
            <el-button link type="primary" @click="handleEdit(row)">编辑</el-button>
            <el-button link :type="row.status === 'active' ? 'warning' : 'success'" @click="handleToggle(row)">
              {{ row.status === 'active' ? '下架' : '上架' }}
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

    <el-dialog v-model="dialogVisible" :title="isEdit ? '编辑票种' : '添加票种'" width="600px">
      <el-form :model="form" :rules="rules" ref="formRef" label-width="100px">
        <el-form-item label="所属景点" prop="attractionId">
          <el-select v-model="form.attractionId" placeholder="选择景点" style="width: 100%">
            <el-option v-for="item in attractions" :key="item.id" :label="item.name" :value="item.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="票种名称" prop="name">
          <el-input v-model="form.name" placeholder="如：成人票、儿童票、优惠票" />
        </el-form-item>
        <el-row :gutter="20">
          <el-col :span="12">
            <el-form-item label="价格" prop="price">
              <el-input-number v-model="form.price" :min="0" :precision="2" style="width: 100%" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="库存数量">
              <el-input-number v-model="form.stock" :min="0" style="width: 100%" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row :gutter="20">
          <el-col :span="12">
            <el-form-item label="有效期">
              <el-input-number v-model="form.validityDays" :min="1" style="width: 100%" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="支持退款">
              <el-switch v-model="form.refundable" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-form-item label="使用说明">
          <el-input v-model="form.description" type="textarea" :rows="3" placeholder="请输入使用说明" />
        </el-form-item>
        <el-form-item label="状态">
          <el-radio-group v-model="form.status">
            <el-radio value="active">上架</el-radio>
            <el-radio value="inactive">下架</el-radio>
          </el-radio-group>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmit" :loading="submitting">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script>
import { ref, reactive, onMounted, getCurrentInstance } from 'vue';
import { ElMessage, ElMessageBox } from 'element-plus';

export default {
  name: 'TicketTypes',
  setup() {
    const { proxy } = getCurrentInstance();
    const axios = proxy.$axios;

    const loading = ref(false);
    const submitting = ref(false);
    const dialogVisible = ref(false);
    const isEdit = ref(false);
    const formRef = ref(null);
    const filterAttraction = ref('');
    const currentPage = ref(1);
    const pageSize = ref(10);
    const total = ref(0);

    const form = reactive({
      id: null, attractionId: null, name: '', price: 0, stock: 100, validityDays: 1, refundable: true, description: '', status: 'active'
    });

    const rules = {
      attractionId: [{ required: true, message: '请选择景点', trigger: 'change' }],
      name: [{ required: true, message: '请输入票种名称', trigger: 'blur' }],
      price: [{ required: true, message: '请输入价格', trigger: 'blur' }]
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
        const res = await axios.get('/api/attraction-tickets', {
          params: {
            page: currentPage.value,
            pageSize: pageSize.value,
            attraction_id: filterAttraction.value || undefined
          }
        });
        if (res.code === 0) {
          tableData.value = (res.data.list || []).map(item => ({
            id: item.id,
            name: item.name,
            attractionId: item.attraction_id,
            attractionName: item.attractionName || '',
            price: item.price,
            stock: item.stock,
            validityDays: item.valid_days,
            refundable: true,
            description: item.description || '',
            status: item.status === 1 ? 'active' : 'inactive',
            originalPrice: item.original_price
          }));
          total.value = res.data.total || 0;
        }
      } catch (error) {
        ElMessage.error('加载票种数据失败');
      } finally {
        loading.value = false;
      }
    };

    const handleAdd = () => {
      isEdit.value = false;
      Object.assign(form, { id: null, attractionId: null, name: '', price: 0, stock: 100, validityDays: 1, refundable: true, description: '', status: 'active' });
      dialogVisible.value = true;
    };

    const handleEdit = (row) => {
      isEdit.value = true;
      Object.assign(form, {
        id: row.id,
        attractionId: row.attractionId,
        name: row.name,
        price: row.price,
        stock: row.stock,
        validityDays: row.validityDays,
        refundable: row.refundable,
        description: row.description || '',
        status: row.status
      });
      dialogVisible.value = true;
    };

    const handleToggle = async (row) => {
      const newStatus = row.status === 'active' ? 0 : 1;
      const action = newStatus === 1 ? '上架' : '下架';
      try {
        await ElMessageBox.confirm(`确定要${action}该票种吗？`, '提示');
        await axios.put(`/api/attraction-tickets/${row.id}`, {
          attraction_id: row.attractionId,
          name: row.name,
          price: row.price,
          original_price: row.originalPrice,
          stock: row.stock,
          valid_days: row.validityDays,
          description: row.description,
          status: newStatus
        });
        row.status = newStatus === 1 ? 'active' : 'inactive';
        ElMessage.success(`${action}成功`);
      } catch (error) {
        if (error !== 'cancel') ElMessage.error(`${action}失败`);
      }
    };

    const handleDelete = async (row) => {
      try {
        await ElMessageBox.confirm('确定要删除该票种吗？', '警告', { type: 'warning' });
        await axios.delete(`/api/attraction-tickets/${row.id}`);
        ElMessage.success('删除成功');
        loadData();
      } catch (error) {
        if (error !== 'cancel') ElMessage.error('删除失败');
      }
    };

    const handleSubmit = async () => {
      const valid = await formRef.value.validate().catch(() => false);
      if (!valid) return;
      submitting.value = true;
      try {
        const payload = {
          attraction_id: form.attractionId,
          name: form.name,
          price: form.price,
          original_price: form.price,
          stock: form.stock,
          valid_days: form.validityDays,
          description: form.description,
          status: form.status === 'active' ? 1 : 0
        };
        if (isEdit.value) {
          await axios.put(`/api/attraction-tickets/${form.id}`, payload);
          ElMessage.success('编辑成功');
        } else {
          await axios.post('/api/attraction-tickets', payload);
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

    return { loading, submitting, dialogVisible, isEdit, formRef, form, rules, tableData, attractions, filterAttraction, currentPage, pageSize, total, loadData, handleAdd, handleEdit, handleToggle, handleDelete, handleSubmit };
  }
};
</script>

<style scoped>
.card-header { display: flex; justify-content: space-between; align-items: center; }
.filter-bar { margin-bottom: 20px; display: flex; gap: 10px; }
</style>
