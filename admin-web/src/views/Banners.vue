<template>
  <div class="banners">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>轮播图管理</span>
          <el-button type="primary" @click="handleAdd">
            <el-icon><Plus /></el-icon>添加轮播图
          </el-button>
        </div>
      </template>

      <el-table :data="tableData" v-loading="loading" stripe>
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column label="图片" width="200">
          <template #default="{ row }">
            <el-image 
              :src="imageBaseUrl + row.image" 
              fit="cover"
              style="width: 150px; height: 80px"
              :preview-src-list="[imageBaseUrl + row.image]"
            />
          </template>
        </el-table-column>
        <el-table-column prop="title" label="标题" min-width="150" />
        <el-table-column label="链接类型" width="120">
          <template #default="{ row }">
            <el-tag>{{ getLinkTypeName(row.link_type) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="sort" label="排序" width="80" />
        <el-table-column label="状态" width="80">
          <template #default="{ row }">
            <el-tag :type="row.status === 1 ? 'success' : 'info'">
              {{ row.status === 1 ? '启用' : '禁用' }}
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

    <el-dialog v-model="dialogVisible" :title="isEdit ? '编辑轮播图' : '添加轮播图'" width="600px">
      <el-form :model="form" ref="formRef" label-width="100px" label-position="left">
        <el-form-item label="轮播图标题" prop="title">
          <el-input v-model="form.title" placeholder="请输入标题" />
        </el-form-item>
        
        <el-form-item label="链接类型">
          <el-select v-model="form.link_type" style="width: 100%">
            <el-option label="景点" value="attraction" />
            <el-option label="酒店" value="hotel" />
            <el-option label="餐厅" value="restaurant" />
            <el-option label="无链接" value="" />
          </el-select>
        </el-form-item>
        
        <el-form-item label="链接ID" v-if="form.link_type">
          <el-input-number v-model="form.link_value" :min="1" style="width: 100%" />
        </el-form-item>
        
        <el-form-item label="排序">
          <el-input-number v-model="form.sort" :min="0" style="width: 100%" />
        </el-form-item>
        
        <el-form-item label="状态">
          <el-radio-group v-model="form.status">
            <el-radio :value="1">启用</el-radio>
            <el-radio :value="0">禁用</el-radio>
          </el-radio-group>
        </el-form-item>
        
        <el-form-item label="轮播图片">
          <div class="banner-upload">
            <div v-if="form.image" class="banner-preview">
              <el-image :src="imageBaseUrl + form.image" fit="cover" style="width: 300px; height: 150px" />
              <el-button type="danger" size="small" @click="form.image = ''">删除</el-button>
            </div>
            <el-upload
              v-else
              class="banner-uploader"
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
              <el-progress v-if="uploading" type="circle" :percentage="uploadPercentage" :width="80" />
              <el-button v-else type="primary">上传轮播图</el-button>
            </el-upload>
            <div class="upload-tip">建议尺寸：750x400 像素，支持 JPG、PNG 格式</div>
          </div>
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
  name: 'Banners',
  setup() {
    const { proxy } = getCurrentInstance();
    const axios = proxy.$axios;
    const loading = ref(false);
    const submitting = ref(false);
    const dialogVisible = ref(false);
    const isEdit = ref(false);
    const formRef = ref(null);
    const uploading = ref(false);
    const uploadPercentage = ref(0);

    const imageBaseUrl = 'http://localhost:3000';
    const uploadUrl = imageBaseUrl + '/api/upload/upload';
    const token = localStorage.getItem('token');
    const uploadHeaders = { Authorization: `Bearer ${token}` };

    const tableData = ref([]);
    const form = reactive({
      id: null,
      title: '',
      image: '',
      link_type: '',
      link_value: null,
      sort: 0,
      status: 1
    });

    const linkTypes = [
      { value: 'attraction', name: '景点' },
      { value: 'hotel', name: '酒店' },
      { value: 'restaurant', name: '餐厅' }
    ];

    const getLinkTypeName = (type) => {
      const item = linkTypes.find(t => t.value === type);
      return item ? item.name : '无链接';
    };

    const loadData = async () => {
      loading.value = true;
      try {
        const res = await axios.get('/banners');
        if (res.code === 0) {
          tableData.value = res.data.list || res.data || [];
        }
      } catch (error) {
        console.error('加载数据失败:', error);
      } finally {
        loading.value = false;
      }
    };

    const handleAdd = () => {
      isEdit.value = false;
      Object.assign(form, {
        id: null,
        title: '',
        image: '',
        link_type: '',
        link_value: null,
        sort: 0,
        status: 1
      });
      dialogVisible.value = true;
    };

    const handleEdit = (row) => {
      isEdit.value = true;
      Object.assign(form, {
        id: row.id,
        title: row.title || '',
        image: row.image || '',
        link_type: row.link_type || '',
        link_value: row.link_value ? parseInt(row.link_value) : null,
        sort: row.sort || 0,
        status: row.status
      });
      dialogVisible.value = true;
    };

    const handleDelete = async (row) => {
      try {
        await ElMessageBox.confirm('确定要删除该轮播图吗？', '警告', { type: 'warning' });
        await axios.delete(`/banners/${row.id}`);
        ElMessage.success('删除成功');
        loadData();
      } catch (error) {
        if (error !== 'cancel') ElMessage.error('删除失败');
      }
    };

    const handleImageSuccess = (res) => {
      uploading.value = false;
      uploadPercentage.value = 0;
      if (res && res.code === 0) {
        form.image = res.data.url;
        ElMessage.success('图片上传成功');
      } else {
        ElMessage.error((res && res.message) || '图片上传失败');
      }
    };

    const handleImageError = () => {
      uploading.value = false;
      uploadPercentage.value = 0;
      ElMessage.error('图片上传失败');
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

    const handleSubmit = async () => {
      if (!form.title) {
        ElMessage.warning('请输入轮播图标题');
        return;
      }
      if (!form.image) {
        ElMessage.warning('请上传轮播图片');
        return;
      }

      submitting.value = true;
      try {
        const submitData = {
          title: form.title,
          image: form.image,
          link_type: form.link_type,
          link_value: form.link_value,
          sort: form.sort,
          status: form.status
        };

        if (isEdit.value) {
          await axios.put(`/banners/${form.id}`, submitData);
          ElMessage.success('编辑成功');
        } else {
          await axios.post('/banners', submitData);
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

    onMounted(() => {
      loadData();
    });

    return {
      loading,
      submitting,
      dialogVisible,
      isEdit,
      formRef,
      form,
      tableData,
      uploading,
      uploadPercentage,
      imageBaseUrl,
      uploadUrl,
      uploadHeaders,
      getLinkTypeName,
      loadData,
      handleAdd,
      handleEdit,
      handleDelete,
      handleImageSuccess,
      handleImageError,
      handleImageProgress,
      beforeImageUpload,
      handleSubmit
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

.banner-upload {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.banner-preview {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.banner-uploader {
  border: 1px dashed #ccc;
  padding: 40px;
  text-align: center;
  border-radius: 8px;
}

.upload-tip {
  font-size: 12px;
  color: #999;
}
</style>
