<template>
  <div class="image-management">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>图片管理</span>
          <el-button type="primary" @click="showUploadDialog = true">
            <el-icon><Upload /></el-icon>上传图片
          </el-button>
        </div>
      </template>

      <div class="filter-bar">
        <el-select v-model="filterType" placeholder="图片类型" clearable style="width: 150px" @change="loadImages">
          <el-option label="景点" value="attraction" />
          <el-option label="酒店" value="hotel" />
          <el-option label="餐厅" value="restaurant" />
          <el-option label="轮播图" value="banner" />
          <el-option label="其他" value="other" />
        </el-select>
        <el-button @click="loadImages">刷新</el-button>
      </div>

      <el-row :gutter="20" v-loading="loading">
        <el-col :span="6" v-for="img in images" :key="img.filename">
          <el-card class="image-card" shadow="hover">
            <div class="image-wrapper">
              <el-image 
                :src="baseUrl + img.url" 
                :preview-src-list="[baseUrl + img.url]"
                fit="cover"
                style="width: 100%; height: 150px"
              />
            </div>
            <div class="image-info">
              <div class="filename">{{ img.filename }}</div>
              <div class="size">{{ formatSize(img.size) }}</div>
              <div class="actions">
                <el-button size="small" type="primary" @click="copyUrl(img)">复制链接</el-button>
                <el-button size="small" type="danger" @click="handleDelete(img)">删除</el-button>
              </div>
            </div>
          </el-card>
        </el-col>
      </el-row>

      <el-empty v-if="!loading && images.length === 0" description="暂无图片" />

      <el-pagination
        v-if="total > 0"
        v-model:current-page="currentPage"
        v-model:page-size="pageSize"
        :total="total"
        :page-sizes="[12, 24, 48]"
        layout="total, sizes, prev, pager, next"
        style="margin-top: 20px"
        @size-change="loadImages"
        @current-change="loadImages"
      />
    </el-card>

    <el-dialog v-model="showUploadDialog" title="上传图片" width="500px">
      <el-upload
        ref="uploadRef"
        class="upload-demo"
        drag
        :action="uploadUrl"
        :headers="uploadHeaders"
        :on-success="handleUploadSuccess"
        :on-error="handleUploadError"
        :before-upload="handleBeforeUpload"
        :file-list="fileList"
        :data="{ type: uploadType }"
        name="image"
        multiple
        accept="image/jpeg,image/png,image/gif,image/webp"
      >
        <el-icon class="el-icon--upload"><upload-filled /></el-icon>
        <div class="el-upload__text">拖拽图片到此处或 <em>点击上传</em></div>
        <template #tip>
          <div class="el-upload__tip">支持 JPG、PNG、GIF、WebP 格式，单个文件不超过 5MB</div>
        </template>
      </el-upload>
      
      <div class="upload-tips">
        <el-form label-width="100px">
          <el-form-item label="图片类型">
            <el-select v-model="uploadType" style="width: 100%">
              <el-option label="景点图片" value="attraction" />
              <el-option label="酒店图片" value="hotel" />
              <el-option label="餐厅图片" value="restaurant" />
              <el-option label="轮播图" value="banner" />
              <el-option label="其他" value="other" />
            </el-select>
          </el-form-item>
        </el-form>
      </div>
      
      <template #footer>
        <el-button @click="showUploadDialog = false">关闭</el-button>
        <el-button type="primary" @click="showUploadDialog = false">完成</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script>
import { ref, reactive, onMounted, getCurrentInstance } from 'vue';
import { ElMessage, ElMessageBox } from 'element-plus';
import { UploadFilled } from '@element-plus/icons-vue';

export default {
  name: 'ImageManagement',
  components: { UploadFilled },
  setup() {
    const { proxy } = getCurrentInstance();
    const axios = proxy.$axios;
    const loading = ref(false);
    const showUploadDialog = ref(false);
    const uploadRef = ref(null);
    const fileList = ref([]);
    
    const baseUrl = window.location.hostname === 'localhost' || window.location.hostname === '127.0.0.1' 
      ? 'http://localhost:3000' 
      : `http://${window.location.hostname}:3000`;
    const uploadUrl = baseUrl + '/api/upload/upload';
    const token = localStorage.getItem('token');
    const uploadHeaders = { Authorization: `Bearer ${token}` };
    
    const images = ref([]);
    const currentPage = ref(1);
    const pageSize = ref(12);
    const total = ref(0);
    const filterType = ref('');

    const loadImages = async () => {
      loading.value = true;
      try {
        const res = await axios.get('/upload/list', {
          params: {
            type: filterType.value,
            page: currentPage.value,
            pageSize: pageSize.value
          }
        });
        if (res.code === 0) {
          images.value = res.data.list || [];
          total.value = res.data.total || 0;
        }
      } catch (error) {
        console.error('加载图片失败:', error);
      } finally {
        loading.value = false;
      }
    };

    const handleUploadSuccess = (res) => {
      if (res && res.code === 0) {
        ElMessage.success('上传成功');
        fileList.value = [];
        loadImages();
      } else {
        ElMessage.error((res && res.message) || '上传失败');
      }
    };

    const handleUploadError = (err, file, fileList) => {
      console.error('上传失败:', err);
      let errorMsg = '上传失败';
      if (err && err.status === 401) {
        errorMsg = '请重新登录后再上传';
      } else if (err && err.message) {
        errorMsg = err.message;
      }
      ElMessage.error(errorMsg);
    };

    const handleBeforeUpload = (file) => {
      const isImage = ['image/jpeg', 'image/png', 'image/gif', 'image/webp'].includes(file.type);
      const isLt5M = file.size / 1024 / 1024 < 5;
      
      if (!isImage) {
        ElMessage.error('只能上传 JPG、PNG、GIF、WebP 格式图片');
        return false;
      }
      if (!isLt5M) {
        ElMessage.error('图片大小不能超过 5MB');
        return false;
      }
      return true;
    };

    const handleDelete = async (img) => {
      try {
        await ElMessageBox.confirm('确定要删除该图片吗？', '警告', { type: 'warning' });
        await axios.delete(`/upload/${img.filename}`);
        ElMessage.success('删除成功');
        loadImages();
      } catch (error) {
        if (error !== 'cancel') {
          ElMessage.error('删除失败');
        }
      }
    };

    const copyUrl = (img) => {
      const url = baseUrl + img.url;
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(url).then(() => {
          ElMessage.success('链接已复制到剪贴板');
        }).catch(() => {
          ElMessage.error('复制失败，请手动复制: ' + url);
        });
      } else {
        ElMessage.error('浏览器不支持复制功能，请手动复制: ' + url);
      }
    };

    const formatSize = (bytes) => {
      if (bytes < 1024) return bytes + ' B';
      if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(1) + ' KB';
      return (bytes / 1024 / 1024).toFixed(1) + ' MB';
    };

    const uploadType = ref('other');

    onMounted(() => {
      loadImages();
    });

    return {
      loading,
      showUploadDialog,
      uploadRef,
      fileList,
      baseUrl,
      uploadUrl,
      uploadHeaders,
      uploadType,
      images,
      currentPage,
      pageSize,
      total,
      filterType,
      loadImages,
      handleUploadSuccess,
      handleUploadError,
      handleBeforeUpload,
      handleDelete,
      copyUrl,
      formatSize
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

.filter-bar {
  margin-bottom: 20px;
  display: flex;
  gap: 10px;
}

.image-card {
  margin-bottom: 20px;
}

.image-wrapper {
  background: #f5f7fa;
  border-radius: 4px;
  overflow: hidden;
}

.image-info {
  padding: 10px 0;
}

.filename {
  font-size: 12px;
  color: #666;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  margin-bottom: 5px;
}

.size {
  font-size: 12px;
  color: #999;
  margin-bottom: 10px;
}

.actions {
  display: flex;
  gap: 5px;
}

.upload-demo {
  text-align: center;
}

.upload-tips {
  margin-top: 20px;
}
</style>
