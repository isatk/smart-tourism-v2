<template>
  <div class="restaurants">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>餐厅管理</span>
          <el-button type="primary" @click="handleAdd">
            <el-icon><Plus /></el-icon>添加餐厅
          </el-button>
        </div>
      </template>

      <div class="filter-bar">
        <el-input v-model="keyword" placeholder="搜索餐厅名称" style="width: 300px" clearable @clear="loadData" />
        <el-button type="primary" @click="loadData">搜索</el-button>
      </div>

      <el-table :data="tableData" v-loading="loading" stripe>
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="name" label="餐厅名称" min-width="150" />
        <el-table-column prop="cuisine" label="菜系" width="100" />
        <el-table-column prop="rating" label="评分" width="100">
          <template #default="{ row }">
            <el-rate :model-value="Number(row.rating) || 5" disabled text-color="#ff9900" />
          </template>
        </el-table-column>
        <el-table-column prop="price" label="人均" width="100">
          <template #default="{ row }">¥{{ row.price }}</template>
        </el-table-column>
        <el-table-column prop="open_time" label="营业时间" width="120" />
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="row.status === 'active' ? 'success' : 'info'">
              {{ row.status === 'active' ? '上架' : '下架' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="240" fixed="right">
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

    <el-dialog v-model="dialogVisible" :title="isEdit ? '编辑餐厅' : '添加餐厅'" width="700px">
      <el-form :model="form" ref="formRef" label-width="100px" label-position="left">
        <el-row :gutter="20">
          <el-col :span="12">
            <el-form-item label="餐厅名称" prop="name">
              <el-input v-model="form.name" placeholder="请输入餐厅名称" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="菜系">
              <el-input v-model="form.cuisine" placeholder="如：川菜、粤菜" />
            </el-form-item>
          </el-col>
        </el-row>
        
        <el-form-item label="餐厅位置">
          <el-input v-model="form.location" placeholder="请输入餐厅位置" />
        </el-form-item>
        
        <el-row :gutter="20">
          <el-col :span="12">
            <el-form-item label="人均价格">
              <el-input-number v-model="form.price" :min="0" :precision="2" style="width: 100%" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="营业时间">
              <el-input v-model="form.open_time" placeholder="如：10:00-22:00" />
            </el-form-item>
          </el-col>
        </el-row>
        
        <el-form-item label="餐厅介绍">
          <el-input v-model="form.description" type="textarea" :rows="3" />
        </el-form-item>
        
        <el-form-item label="特色服务">
          <el-select v-model="form.features" multiple style="width: 100%">
            <el-option label="景观餐厅" value="景观餐厅" />
            <el-option label="包厢" value="包厢" />
            <el-option label="可刷卡" value="可刷卡" />
            <el-option label="有外卖" value="有外卖" />
            <el-option label="可外带" value="可外带" />
          </el-select>
        </el-form-item>
        
        <el-form-item label="标签">
          <el-select v-model="form.tags" multiple style="width: 100%">
            <el-option label="老字号" value="老字号" />
            <el-option label="网红餐厅" value="网红餐厅" />
            <el-option label="必吃榜" value="必吃榜" />
            <el-option label="米其林" value="米其林" />
          </el-select>
        </el-form-item>
        
        <el-form-item label="封面图片">
          <div class="cover-upload">
            <div v-if="form.cover" class="cover-preview">
              <el-image :src="imageBaseUrl + form.cover" fit="cover" style="width: 200px; height: 120px; border-radius: 8px;" />
              <div class="cover-actions">
                <el-button size="small" type="danger" @click="form.cover = ''">删除</el-button>
              </div>
            </div>
            <el-upload
              v-else
              class="cover-uploader"
              :action="uploadUrl"
              :headers="uploadHeaders"
              :show-file-list="false"
              :on-success="handleCoverSuccess"
              :on-error="handleCoverError"
              :on-progress="handleCoverProgress"
              :before-upload="beforeCoverUpload"
              accept="image/*"
              name="image"
            >
              <el-progress v-if="coverUploading" type="circle" :percentage="coverPercentage" :width="60" />
              <el-button v-else type="primary">上传封面图</el-button>
            </el-upload>
            <div class="upload-tip">建议尺寸：750x400 像素，用于列表页展示</div>
          </div>
        </el-form-item>
        
        <el-form-item label="详情图片">
          <div class="image-upload">
            <div class="image-list">
              <div v-for="(img, index) in form.images" :key="index" class="image-item">
                <el-image :src="imageBaseUrl + img" fit="cover" />
                <div class="image-actions">
                  <el-button size="small" type="danger" @click="removeImage(index)">删除</el-button>
                </div>
              </div>
              <el-upload
                class="image-uploader"
                :action="uploadUrl"
                :headers="uploadHeaders"
                :show-file-list="false"
                :on-success="handleImageSuccess"
                :on-error="handleImageError"
                :on-progress="handleImageProgress"
                :before-upload="beforeImageUpload"
                accept="image/*"
                name="image"
              >
                <el-progress v-if="uploading" type="circle" :percentage="uploadPercentage" :width="60" />
                <el-button v-else size="small" type="primary">上传图片</el-button>
              </el-upload>
            </div>
            <div class="upload-tip">建议尺寸：宽度750像素，可多张，用于详情页展示</div>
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
  name: 'Restaurants',
  setup() {
    const { proxy } = getCurrentInstance();
    const axios = proxy.$axios;
    const loading = ref(false);
    const submitting = ref(false);
    const dialogVisible = ref(false);
    const isEdit = ref(false);
    const formRef = ref(null);
    const keyword = ref('');
    const currentPage = ref(1);
    const pageSize = ref(10);
    const total = ref(0);
    const uploading = ref(false);
    const uploadPercentage = ref(0);
    const coverUploading = ref(false);
    const coverPercentage = ref(0);

    const form = reactive({
      id: null, name: '', cuisine: '', location: '', price: 0, open_time: '',
      latitude: undefined, longitude: undefined, description: '', features: [], tags: [], cover: '', images: [], status: 'active'
    });

    const imageBaseUrl = 'http://localhost:3000';
    const uploadUrl = imageBaseUrl + '/api/upload/upload';
    const token = localStorage.getItem('token');
    const uploadHeaders = { Authorization: `Bearer ${token}` };

    const tableData = ref([]);

    const loadData = async () => {
      loading.value = true;
      try {
        const res = await axios.get('/restaurants', {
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
      router.push('/restaurant-detail?new=1');
    };

    const handleView = (row) => {
      router.push(`/restaurant-detail?id=${row.id}`);
    };

    const handleEdit = (row) => {
      router.push(`/restaurant-detail?id=${row.id}&edit=1`);
    };

    const handleDelete = async (row) => {
      try {
        await ElMessageBox.confirm('确定要删除该餐厅吗？', '警告', { type: 'warning' });
        await axios.delete(`/restaurants/${row.id}`);
        loadData();
        ElMessage.success('删除成功');
      } catch (error) {
        if (error !== 'cancel') ElMessage.error('删除失败');
      }
    };

    const handleImageSuccess = (res) => {
      uploading.value = false;
      uploadPercentage.value = 0;
      if (res && res.code === 0) {
        form.images.push(res.data.url);
        ElMessage.success('图片上传成功');
      } else {
        ElMessage.error((res && res.message) || '图片上传失败');
      }
    };

    const handleImageError = (err) => {
      uploading.value = false;
      uploadPercentage.value = 0;
      console.error('上传失败:', err);
      ElMessage.error('上传失败，请重试');
    };

    const handleImageProgress = (event) => {
      uploading.value = true;
      uploadPercentage.value = Math.round(event.percent || 0);
    };

    const beforeImageUpload = (file) => {
      const isImage = file.type.startsWith('image/');
      const isLt5M = file.size / 1024 / 1024 < 5;
      if (!isImage) {
        ElMessage.error('只能上传图片文件');
        return false;
      }
      if (!isLt5M) {
        ElMessage.error('图片大小不能超过5MB');
        return false;
      }
      uploading.value = true;
      return true;
    };

    const removeImage = (index) => {
      form.images.splice(index, 1);
    };

    const handleCoverSuccess = (res) => {
      coverUploading.value = false;
      coverPercentage.value = 0;
      if (res && res.code === 0) {
        form.cover = res.data.url;
        ElMessage.success('封面图片上传成功');
      } else {
        ElMessage.error((res && res.message) || '封面图片上传失败');
      }
    };

    const handleCoverError = (err) => {
      coverUploading.value = false;
      coverPercentage.value = 0;
      console.error('封面上传失败:', err);
      ElMessage.error('封面上传失败，请重试');
    };

    const handleCoverProgress = (event) => {
      coverUploading.value = true;
      coverPercentage.value = Math.round(event.percent || 0);
    };

    const beforeCoverUpload = (file) => {
      const isImage = file.type.startsWith('image/');
      const isLt5M = file.size / 1024 / 1024 < 5;
      if (!isImage) {
        ElMessage.error('只能上传图片文件');
        return false;
      }
      if (!isLt5M) {
        ElMessage.error('图片大小不能超过5MB');
        return false;
      }
      coverUploading.value = true;
      return true;
    };

    const handleSubmit = async () => {
      submitting.value = true;
      try {
        const submitData = {
          name: form.name,
          cuisine: form.cuisine,
          location: form.location,
          latitude: form.latitude || null,
          longitude: form.longitude || null,
          price: form.price || 0,
          open_time: form.open_time,
          description: form.description,
          features: Array.isArray(form.features) ? form.features : [],
          tags: Array.isArray(form.tags) ? form.tags : [],
          cover: form.cover,
          images: Array.isArray(form.images) ? form.images : [],
          status: form.status
        };
        if (isEdit.value) {
          await axios.put(`/restaurants/${form.id}`, submitData);
          ElMessage.success('编辑成功');
        } else {
          await axios.post('/restaurants', submitData);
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

    return { loading, tableData, keyword, currentPage, pageSize, total, imageBaseUrl, loadData, handleAdd, handleView, handleEdit, handleDelete };
  }
};
</script>

<style scoped>
.card-header { display: flex; justify-content: space-between; align-items: center; }
.filter-bar { margin-bottom: 20px; display: flex; gap: 10px; }
.image-upload .image-list { display: flex; flex-wrap: wrap; gap: 10px; }
.image-upload .image-item { width: 100px; height: 100px; border: 1px dashed #ccc; border-radius: 4px; overflow: hidden; position: relative; }
.image-upload .image-item .el-image { width: 100%; height: 80px; }
.image-upload .image-item .image-actions { text-align: center; padding: 2px; }
.image-upload .image-uploader { width: 100px; height: 100px; display: flex; align-items: center; justify-content: center; border: 1px dashed #ccc; border-radius: 4px; }
.cover-upload { display: flex; flex-direction: column; gap: 10px; }
.cover-preview { display: flex; flex-direction: column; gap: 10px; }
.cover-uploader { width: 200px; height: 120px; display: flex; align-items: center; justify-content: center; border: 1px dashed #ccc; border-radius: 8px; background: #fafafa; }
.upload-tip { font-size: 12px; color: #999; }
</style>
