<template>
  <div class="hotel-price-settings">
    <el-alert type="warning" :closable="false" style="margin-bottom: 16px">
      ⚠️ 酒店价格设置功能待后端API开发完成后即可使用，当前数据为模拟数据。
    </el-alert>
    <el-card>
      <template #header>
        <div class="card-header">
          <span>酒店价格设置</span>
          <el-button type="primary" @click="handleAddPrice">
            <el-icon><Plus /></el-icon>添加价格方案
          </el-button>
        </div>
      </template>

      <el-alert type="info" :closable="false" style="margin-bottom: 16px">
        设置各酒店房型的平日价、周末价、节假日价格，支持批量管理和生效日期配置
      </el-alert>

      <div class="filter-bar">
        <el-select v-model="filterHotel" placeholder="选择酒店" style="width: 200px" clearable>
          <el-option v-for="item in hotels" :key="item.id" :label="item.name" :value="item.id" />
        </el-select>
        <el-select v-model="filterStatus" placeholder="状态" style="width: 140px" clearable>
          <el-option label="全部" value="" />
          <el-option label="生效中" value="active" />
          <el-option label="待生效" value="pending" />
          <el-option label="已过期" value="expired" />
        </el-select>
        <el-button type="primary" @click="loadData">搜索</el-button>
      </div>

      <el-table :data="tableData" v-loading="loading" stripe>
        <el-table-column prop="id" label="ID" width="70" />
        <el-table-column prop="hotelName" label="酒店" width="150" />
        <el-table-column prop="roomTypeName" label="房型" min-width="150" />
        <el-table-column prop="weekdayPrice" label="平日价" width="110">
          <template #default="{ row }">
            <span style="color: #F56C6C; font-weight: bold">¥{{ row.weekdayPrice }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="weekendPrice" label="周末价" width="110">
          <template #default="{ row }">
            <span style="color: #E6A23C; font-weight: bold">¥{{ row.weekendPrice }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="holidayPrice" label="节假日价" width="120">
          <template #default="{ row }">
            <span style="color: #F56C6C; font-weight: bold">¥{{ row.holidayPrice }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="startDate" label="生效日期" width="120" />
        <el-table-column prop="endDate" label="结束日期" width="120" />
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="statusTag[row.status]">{{ statusText[row.status] }}</el-tag>
          </template>
        </el-table-column>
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
        :page-sizes="[10, 20, 50]"
        layout="total, sizes, prev, pager, next"
        style="margin-top: 20px"
        @size-change="loadData"
        @current-change="loadData"
      />
    </el-card>

    <el-dialog v-model="dialogVisible" :title="isEdit ? '编辑价格方案' : '添加价格方案'" width="600px">
      <el-form :model="form" :rules="rules" ref="formRef" label-width="100px">
        <el-form-item label="酒店" prop="hotelId">
          <el-select v-model="form.hotelId" placeholder="选择酒店" style="width: 100%" @change="onHotelChange">
            <el-option v-for="item in hotels" :key="item.id" :label="item.name" :value="item.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="房型" prop="roomTypeId">
          <el-select v-model="form.roomTypeId" placeholder="选择房型" style="width: 100%">
            <el-option v-for="item in filteredRoomTypes" :key="item.id" :label="item.name" :value="item.id" />
          </el-select>
        </el-form-item>
        <el-row :gutter="20">
          <el-col :span="8">
            <el-form-item label="平日价" prop="weekdayPrice">
              <el-input-number v-model="form.weekdayPrice" :min="0" :precision="2" style="width: 100%" />
            </el-form-item>
          </el-col>
          <el-col :span="8">
            <el-form-item label="周末价" prop="weekendPrice">
              <el-input-number v-model="form.weekendPrice" :min="0" :precision="2" style="width: 100%" />
            </el-form-item>
          </el-col>
          <el-col :span="8">
            <el-form-item label="节假日价" prop="holidayPrice">
              <el-input-number v-model="form.holidayPrice" :min="0" :precision="2" style="width: 100%" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row :gutter="20">
          <el-col :span="12">
            <el-form-item label="生效日期" prop="startDate">
              <el-date-picker v-model="form.startDate" type="date" placeholder="选择日期" style="width: 100%" value-format="YYYY-MM-DD" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="结束日期" prop="endDate">
              <el-date-picker v-model="form.endDate" type="date" placeholder="选择日期" style="width: 100%" value-format="YYYY-MM-DD" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-form-item label="备注">
          <el-input v-model="form.remark" placeholder="备注信息" />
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
import { ref, reactive, computed, onMounted } from 'vue';
import { ElMessage, ElMessageBox } from 'element-plus';

export default {
  name: 'HotelPriceSettings',
  setup() {
    const loading = ref(false);
    const submitting = ref(false);
    const dialogVisible = ref(false);
    const isEdit = ref(false);
    const formRef = ref(null);
    const filterHotel = ref('');
    const filterStatus = ref('');
    const currentPage = ref(1);
    const pageSize = ref(10);
    const total = ref(0);

    const form = reactive({
      id: null, hotelId: null, roomTypeId: null, weekdayPrice: 0, weekendPrice: 0, holidayPrice: 0, startDate: '', endDate: '', remark: ''
    });

    const rules = {
      hotelId: [{ required: true, message: '请选择酒店', trigger: 'change' }],
      roomTypeId: [{ required: true, message: '请选择房型', trigger: 'change' }],
      weekdayPrice: [{ required: true, message: '请输入平日价', trigger: 'blur' }],
      weekendPrice: [{ required: true, message: '请输入周末价', trigger: 'blur' }],
      holidayPrice: [{ required: true, message: '请输入节假日价', trigger: 'blur' }],
      startDate: [{ required: true, message: '请选择生效日期', trigger: 'change' }],
      endDate: [{ required: true, message: '请选择结束日期', trigger: 'change' }]
    };

    const hotels = ref([
      { id: 1, name: '王府半岛酒店' },
      { id: 2, name: '北京国际饭店' },
      { id: 3, name: '希尔顿酒店' }
    ]);

    const allRoomTypes = ref([
      { id: 1, name: '豪华大床房', hotelId: 1 },
      { id: 2, name: '商务标准间', hotelId: 1 },
      { id: 3, name: '海景套房', hotelId: 1 },
      { id: 4, name: '标准间', hotelId: 2 },
      { id: 5, name: '大床房', hotelId: 2 }
    ]);

    const filteredRoomTypes = computed(() => {
      if (!form.hotelId) return allRoomTypes.value;
      return allRoomTypes.value.filter(item => item.hotelId === form.hotelId);
    });

    const tableData = ref([
      { id: 1, hotelId: 1, hotelName: '王府半岛酒店', roomTypeId: 1, roomTypeName: '豪华大床房', weekdayPrice: 2580, weekendPrice: 2980, holidayPrice: 3580, startDate: '2026-03-01', endDate: '2026-12-31', status: 'active', remark: '' },
      { id: 2, hotelId: 1, hotelName: '王府半岛酒店', roomTypeId: 2, roomTypeName: '商务标准间', weekdayPrice: 2280, weekendPrice: 2680, holidayPrice: 3280, startDate: '2026-03-01', endDate: '2026-12-31', status: 'active', remark: '' },
      { id: 3, hotelId: 1, hotelName: '王府半岛酒店', roomTypeId: 3, roomTypeName: '海景套房', weekdayPrice: 5880, weekendPrice: 6880, holidayPrice: 8880, startDate: '2026-03-01', endDate: '2026-12-31', status: 'active', remark: '节假日需提前7天预订' },
      { id: 4, hotelId: 2, hotelName: '北京国际饭店', roomTypeId: 4, roomTypeName: '标准间', weekdayPrice: 680, weekendPrice: 780, holidayPrice: 980, startDate: '2026-03-01', endDate: '2026-12-31', status: 'active', remark: '' },
      { id: 5, hotelId: 2, hotelName: '北京国际饭店', roomTypeId: 5, roomTypeName: '大床房', weekdayPrice: 720, weekendPrice: 820, holidayPrice: 1020, startDate: '2026-03-01', endDate: '2026-12-31', status: 'active', remark: '' }
    ]);

    const statusText = { active: '生效中', pending: '待生效', expired: '已过期' };
    const statusTag = { active: 'success', pending: 'warning', expired: 'info' };

    const loadData = () => {
      loading.value = true;
      setTimeout(() => { loading.value = false; total.value = tableData.value.length; }, 300);
    };

    const onHotelChange = () => {
      form.roomTypeId = null;
    };

    const handleAddPrice = () => {
      isEdit.value = false;
      Object.assign(form, { id: null, hotelId: null, roomTypeId: null, weekdayPrice: 0, weekendPrice: 0, holidayPrice: 0, startDate: '', endDate: '', remark: '' });
      dialogVisible.value = true;
    };

    const handleEdit = (row) => {
      isEdit.value = true;
      Object.assign(form, { ...row });
      dialogVisible.value = true;
    };

    const handleDelete = async (row) => {
      try {
        await ElMessageBox.confirm('确定要删除该价格方案吗？', '警告', { type: 'warning' });
        tableData.value = tableData.value.filter(item => item.id !== row.id);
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
        ElMessage.success(isEdit.value ? '编辑成功' : '添加成功');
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
      loading, submitting, dialogVisible, isEdit, formRef, form, rules, tableData, hotels, filteredRoomTypes,
      filterHotel, filterStatus, currentPage, pageSize, total, statusText, statusTag,
      loadData, onHotelChange, handleAddPrice, handleEdit, handleDelete, handleSubmit
    };
  }
};
</script>

<style scoped>
.card-header { display: flex; justify-content: space-between; align-items: center; }
.filter-bar { margin-bottom: 20px; display: flex; gap: 10px; }
</style>
