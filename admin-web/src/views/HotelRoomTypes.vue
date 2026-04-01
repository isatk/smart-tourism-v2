<template>
  <div class="hotel-room-types">
    <el-alert type="warning" :closable="false" style="margin-bottom: 16px">
      ⚠️ 房型管理功能待后端API开发完成后即可使用，当前数据为模拟数据。
    </el-alert>
    <el-card>
      <template #header>
        <div class="card-header">
          <span>房型管理</span>
          <el-button type="primary" @click="handleAdd">
            <el-icon><Plus /></el-icon>添加房型
          </el-button>
        </div>
      </template>

      <div class="filter-bar">
        <el-select v-model="filterHotel" placeholder="选择酒店" style="width: 220px" clearable>
          <el-option v-for="item in hotels" :key="item.id" :label="item.name" :value="item.id" />
        </el-select>
        <el-button type="primary" @click="loadData">搜索</el-button>
      </div>

      <el-table :data="tableData" v-loading="loading" stripe>
        <el-table-column prop="id" label="ID" width="70" />
        <el-table-column prop="name" label="房型名称" min-width="150" />
        <el-table-column prop="hotelName" label="所属酒店" width="150" />
        <el-table-column prop="bedType" label="床型" width="120" />
        <el-table-column prop="maxGuest" label="入住人数" width="100">
          <template #default="{ row }">最多{{ row.maxGuest }}人</template>
        </el-table-column>
        <el-table-column prop="area" label="面积" width="100">
          <template #default="{ row }">{{ row.area }}㎡</template>
        </el-table-column>
        <el-table-column prop="price" label="价格" width="120">
          <template #default="{ row }">
            <span style="color: #F56C6C; font-weight: bold">¥{{ row.price }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="stock" label="库存" width="100">
          <template #default="{ row }">
            <span :style="{ color: row.stock < 5 ? '#F56C6C' : '#67C23A' }">{{ row.stock }}</span>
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

    <el-dialog v-model="dialogVisible" :title="isEdit ? '编辑房型' : '添加房型'" width="650px">
      <el-form :model="form" :rules="rules" ref="formRef" label-width="100px">
        <el-form-item label="所属酒店" prop="hotelId">
          <el-select v-model="form.hotelId" placeholder="选择酒店" style="width: 100%">
            <el-option v-for="item in hotels" :key="item.id" :label="item.name" :value="item.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="房型名称" prop="name">
          <el-input v-model="form.name" placeholder="如：豪华大床房、商务标准间" />
        </el-form-item>
        <el-row :gutter="20">
          <el-col :span="12">
            <el-form-item label="床型" prop="bedType">
              <el-select v-model="form.bedType" style="width: 100%">
                <el-option label="大床（1.8m）" value="大床（1.8m）" />
                <el-option label="双床（1.2m×2）" value="双床（1.2m×2）" />
                <el-option label="单人床（1.0m）" value="单人床（1.0m）" />
                <el-option label="大床+小床" value="大床+小床" />
                <el-option label="套房" value="套房" />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="入住人数">
              <el-input-number v-model="form.maxGuest" :min="1" :max="10" style="width: 100%" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row :gutter="20">
          <el-col :span="12">
            <el-form-item label="房间面积">
              <el-input-number v-model="form.area" :min="10" :precision="1" style="width: 100%" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="库存数量">
              <el-input-number v-model="form.stock" :min="0" style="width: 100%" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-form-item label="基础价格" prop="price">
          <el-input-number v-model="form.price" :min="0" :precision="2" style="width: 100%" />
        </el-form-item>
        <el-form-item label="房型介绍">
          <el-input v-model="form.description" type="textarea" :rows="3" placeholder="请输入房型介绍" />
        </el-form-item>
        <el-form-item label="设施">
          <el-select v-model="form.facilities" multiple style="width: 100%">
            <el-option label="WiFi" value="WiFi" />
            <el-option label="独立卫浴" value="独立卫浴" />
            <el-option label="空调" value="空调" />
            <el-option label="电视" value="电视" />
            <el-option label="冰箱" value="冰箱" />
            <el-option label="阳台" value="阳台" />
            <el-option label="海景" value="海景" />
            <el-option label="电脑" value="电脑" />
          </el-select>
        </el-form-item>
        <el-form-item label="封面图片">
          <div class="cover-upload">
            <div v-if="form.cover" class="cover-preview">
              <el-image :src="imageBaseUrl + form.cover" fit="cover" style="width: 200px; height: 120px; border-radius: 8px;" />
              <el-button size="small" type="danger" @click="form.cover = ''">删除</el-button>
            </div>
            <el-upload v-else class="cover-uploader" :action="uploadUrl" :headers="uploadHeaders" :show-file-list="false" :on-success="handleCoverSuccess" accept="image/*" name="image">
              <el-button type="primary">上传封面图</el-button>
            </el-upload>
          </div>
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
  name: 'HotelRoomTypes',
  setup() {
    const { proxy } = getCurrentInstance();
    const axios = proxy.$axios;

    const loading = ref(false);
    const submitting = ref(false);
    const dialogVisible = ref(false);
    const isEdit = ref(false);
    const formRef = ref(null);
    const filterHotel = ref('');
    const currentPage = ref(1);
    const pageSize = ref(10);
    const total = ref(0);
    const imageBaseUrl = 'http://localhost:3000';
    const uploadUrl = imageBaseUrl + '/api/upload/upload';
    const uploadHeaders = { Authorization: `Bearer ${localStorage.getItem('token')}` };

    const form = reactive({
      id: null, hotelId: null, name: '', bedType: '', maxGuest: 2, area: 30, price: 0, stock: 10, description: '', facilities: [], cover: '', status: 'active'
    });

    const rules = {
      hotelId: [{ required: true, message: '请选择酒店', trigger: 'change' }],
      name: [{ required: true, message: '请输入房型名称', trigger: 'blur' }],
      bedType: [{ required: true, message: '请选择床型', trigger: 'change' }],
      price: [{ required: true, message: '请输入价格', trigger: 'blur' }]
    };

    const hotels = ref([
      { id: 1, name: '王府半岛酒店' },
      { id: 2, name: '北京国际饭店' },
      { id: 3, name: '希尔顿酒店' }
    ]);

    const tableData = ref([
      { id: 1, name: '豪华大床房', hotelId: 1, hotelName: '王府半岛酒店', bedType: '大床（1.8m）', maxGuest: 2, area: 45, price: 2580, stock: 8, facilities: ['WiFi', '独立卫浴', '空调', '电视'], status: 'active', description: '宽敞舒适的大床房' },
      { id: 2, name: '商务标准间', hotelId: 1, hotelName: '王府半岛酒店', bedType: '双床（1.2m×2）', maxGuest: 2, area: 40, price: 2280, stock: 5, facilities: ['WiFi', '独立卫浴', '空调', '电视', '冰箱'], status: 'active', description: '商务出差首选' },
      { id: 3, name: '海景套房', hotelId: 1, hotelName: '王府半岛酒店', bedType: '套房', maxGuest: 4, area: 80, price: 5880, stock: 3, facilities: ['WiFi', '独立卫浴', '空调', '电视', '冰箱', '阳台', '海景'], status: 'active', description: '海景套房，视野开阔' },
      { id: 4, name: '标准间', hotelId: 2, hotelName: '北京国际饭店', bedType: '双床（1.2m×2）', maxGuest: 2, area: 35, price: 680, stock: 12, facilities: ['WiFi', '独立卫浴', '空调', '电视'], status: 'active', description: '经济实惠' },
      { id: 5, name: '大床房', hotelId: 2, hotelName: '北京国际饭店', bedType: '大床（1.8m）', maxGuest: 2, area: 35, price: 720, stock: 10, facilities: ['WiFi', '独立卫浴', '空调', '电视'], status: 'active', description: '舒适大床' }
    ]);

    const loadData = () => {
      loading.value = true;
      setTimeout(() => { loading.value = false; }, 300);
    };

    const handleAdd = () => {
      isEdit.value = false;
      Object.assign(form, { id: null, hotelId: null, name: '', bedType: '', maxGuest: 2, area: 30, price: 0, stock: 10, description: '', facilities: [], cover: '', status: 'active' });
      dialogVisible.value = true;
    };

    const handleEdit = (row) => {
      isEdit.value = true;
      Object.assign(form, { id: row.id, hotelId: row.hotelId, name: row.name, bedType: row.bedType, maxGuest: row.maxGuest, area: row.area, price: row.price, stock: row.stock, description: row.description || '', facilities: row.facilities || [], cover: row.cover || '', status: row.status });
      dialogVisible.value = true;
    };

    const handleToggle = async (row) => {
      const action = row.status === 'active' ? '下架' : '上架';
      try {
        await ElMessageBox.confirm(`确定要${action}该房型吗？`, '提示');
        row.status = row.status === 'active' ? 'inactive' : 'active';
        ElMessage.success(`${action}成功`);
      } catch (error) {
        if (error !== 'cancel') ElMessage.error(`${action}失败`);
      }
    };

    const handleDelete = async (row) => {
      try {
        await ElMessageBox.confirm('确定要删除该房型吗？', '警告', { type: 'warning' });
        tableData.value = tableData.value.filter(item => item.id !== row.id);
        ElMessage.success('删除成功');
      } catch (error) {
        if (error !== 'cancel') ElMessage.error('删除失败');
      }
    };

    const handleCoverSuccess = (res) => {
      if (res && res.code === 0) form.cover = res.data.url;
      else ElMessage.error('上传失败');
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

    return { loading, submitting, dialogVisible, isEdit, formRef, form, rules, tableData, hotels, filterHotel, currentPage, pageSize, total, imageBaseUrl, uploadUrl, uploadHeaders, loadData, handleAdd, handleEdit, handleToggle, handleDelete, handleCoverSuccess, handleSubmit };
  }
};
</script>

<style scoped>
.card-header { display: flex; justify-content: space-between; align-items: center; }
.filter-bar { margin-bottom: 20px; display: flex; gap: 10px; }
.cover-upload { display: flex; flex-direction: column; gap: 10px; }
.cover-preview { display: flex; flex-direction: column; gap: 8px; }
.cover-uploader { display: flex; align-items: center; }
</style>
