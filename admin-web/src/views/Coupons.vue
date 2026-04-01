<template>
  <div class="coupons">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>优惠券管理</span>
          <el-button type="primary" @click="handleAdd">
            <el-icon><Plus /></el-icon>添加优惠券
          </el-button>
        </div>
      </template>

      <el-table :data="tableData" v-loading="loading" stripe>
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="name" label="优惠券名称" min-width="150" />
        <el-table-column prop="amount" label="优惠金额" width="120">
          <template #default="{ row }">
            <span style="color: #F56C6C; font-weight: bold">¥{{ row.amount }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="condition" label="使用条件" width="150" />
        <el-table-column prop="type" label="适用范围" width="120">
          <template #default="{ row }">
            {{ typeMap[row.type] }}
          </template>
        </el-table-column>
        <el-table-column prop="total" label="发放数量" width="100" />
        <el-table-column prop="used" label="已使用" width="100" />
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="row.status === 'active' ? 'success' : 'info'">
              {{ row.status === 'active' ? '进行中' : '已结束' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="endTime" label="有效期" width="120" />
        <el-table-column label="操作" width="200" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" @click="handleEdit(row)">编辑</el-button>
            <el-button link type="danger" @click="handleDelete(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>

      <el-pagination
        v-model:current-page="currentPage"
        v-model:page-size="pageSize"
        :total="total"
        layout="total, prev, pager, next"
        style="margin-top: 20px"
      />
    </el-card>

    <el-dialog v-model="dialogVisible" :title="isEdit ? '编辑优惠券' : '添加优惠券'" width="500px">
      <el-form :model="form" :rules="rules" ref="formRef" label-width="100px">
        <el-form-item label="优惠券名称" prop="name">
          <el-input v-model="form.name" placeholder="请输入优惠券名称" />
        </el-form-item>
        <el-form-item label="优惠金额" prop="amount">
          <el-input-number v-model="form.amount" :min="1" :precision="0" />
        </el-form-item>
        <el-form-item label="使用条件" prop="condition">
          <el-input v-model="form.condition" placeholder="如：满50可用" />
        </el-form-item>
        <el-form-item label="适用范围" prop="type">
          <el-select v-model="form.type" placeholder="选择适用范围" style="width: 100%">
            <el-option label="全场通用" value="all" />
            <el-option label="景点门票" value="attraction" />
            <el-option label="酒店预订" value="hotel" />
            <el-option label="餐饮消费" value="restaurant" />
          </el-select>
        </el-form-item>
        <el-form-item label="发放数量" prop="total">
          <el-input-number v-model="form.total" :min="1" />
        </el-form-item>
        <el-form-item label="有效期" prop="endTime">
          <el-date-picker v-model="form.endTime" type="date" placeholder="选择有效期" style="width: 100%" />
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
import { ref, reactive, onMounted, getCurrentInstance } from 'vue';
import { ElMessage, ElMessageBox } from 'element-plus';

export default {
  name: 'Coupons',
  setup() {
    const { proxy } = getCurrentInstance();
    const axios = proxy.$axios;

    const loading = ref(false);
    const dialogVisible = ref(false);
    const isEdit = ref(false);
    const formRef = ref(null);
    const currentPage = ref(1);
    const pageSize = ref(10);
    const total = ref(0);

    const typeMap = { all: '全场', attraction: '景点', hotel: '酒店', restaurant: '餐饮' };

    const form = reactive({
      id: null,
      name: '',
      amount: 10,
      condition: '',
      type: 'all',
      total: 100,
      endTime: ''
    });

    const rules = {
      name: [{ required: true, message: '请输入优惠券名称', trigger: 'blur' }],
      amount: [{ required: true, message: '请输入优惠金额', trigger: 'blur' }]
    };

    const tableData = ref([]);

    const loadData = async () => {
      loading.value = true;
      try {
        const res = await axios.get('/api/coupons', {
          params: { page: currentPage.value, pageSize: pageSize.value }
        });
        if (res.code === 0) {
          tableData.value = (res.data.list || []).map(item => ({
            id: item.id,
            name: item.name,
            amount: item.amount,
            condition: item.min_amount > 0 ? `满${item.min_amount}可用` : '无门槛',
            type: item.type,
            total: item.total_count,
            used: (item.total_count || 0) - (item.remain_count || 0),
            status: item.status === 1 ? 'active' : 'inactive',
            endTime: item.end_time || '',
            remainCount: item.remain_count,
            minAmount: item.min_amount,
            validDays: item.valid_days
          }));
          total.value = res.data.total || 0;
        }
      } catch (error) {
        ElMessage.error('加载优惠券数据失败');
      } finally {
        loading.value = false;
      }
    };

    const handleAdd = () => {
      isEdit.value = false;
      Object.assign(form, { id: null, name: '', amount: 10, condition: '', type: 'all', total: 100, endTime: '' });
      dialogVisible.value = true;
    };

    const handleEdit = (row) => {
      isEdit.value = true;
      Object.assign(form, {
        id: row.id,
        name: row.name,
        amount: row.amount,
        condition: row.condition,
        type: row.type,
        total: row.total,
        endTime: row.endTime
      });
      dialogVisible.value = true;
    };

    const handleDelete = async (row) => {
      try {
        await ElMessageBox.confirm('确定要删除该优惠券吗？', '警告', { type: 'warning' });
        await axios.delete(`/api/coupons/${row.id}`);
        ElMessage.success('删除成功');
        loadData();
      } catch (error) {
        if (error !== 'cancel') ElMessage.error('删除失败');
      }
    };

    const handleSubmit = async () => {
      const valid = await formRef.value.validate().catch(() => false);
      if (!valid) return;
      loading.value = true;
      try {
        // 解析 condition 中的门槛金额
        const minAmountMatch = String(form.condition).match(/满(\d+)/);
        const min_amount = minAmountMatch ? parseInt(minAmountMatch[1]) : 0;

        // 计算有效天数（如果填了日期）
        let valid_days = form.validDays || 30;
        if (form.endTime) {
          const endDate = new Date(form.endTime);
          const today = new Date();
          valid_days = Math.ceil((endDate - today) / (1000 * 60 * 60 * 24));
        }

        const payload = {
          name: form.name,
          type: form.type,
          amount: form.amount,
          min_amount,
          valid_days,
          total_count: form.total,
          status: 1
        };

        if (isEdit.value) {
          await axios.put(`/api/coupons/${form.id}`, payload);
          ElMessage.success('编辑成功');
        } else {
          await axios.post('/api/coupons', payload);
          ElMessage.success('添加成功');
        }
        dialogVisible.value = false;
        loadData();
      } catch (error) {
        ElMessage.error(isEdit.value ? '编辑失败' : '添加失败');
      } finally {
        loading.value = false;
      }
    };

    onMounted(() => loadData());

    return {
      loading, dialogVisible, isEdit, formRef, form, rules, tableData, typeMap,
      currentPage, pageSize, total, loadData, handleAdd, handleEdit, handleDelete, handleSubmit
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
