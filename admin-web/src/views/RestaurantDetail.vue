<template>
  <div class="restaurant-detail-page">
    <!-- 面包屑 -->
    <div class="breadcrumb">
      <router-link to="/dashboard"><el-icon><House /></el-icon> 首页</router-link>
      <el-icon><DArrowRight /></el-icon>
      <router-link to="/restaurants">餐饮管理</router-link>
      <el-icon><DArrowRight /></el-icon>
      <span class="current">{{ pageTitle }}</span>
    </div>

    <!-- 页面标题栏 -->
    <div class="detail-header">
      <div>
        <h1>{{ isNew ? '新增餐厅' : (restaurantData.name || '加载中...') }}</h1>
        <p v-if="!isNew" style="color: var(--text-muted); margin-top: 8px;">
          <span>ID: {{ restaurantData.id || '-' }}</span>
        </p>
      </div>
      <div class="detail-actions">
        <el-button @click="$router.push('/restaurants')">
          <el-icon><ArrowLeft /></el-icon> 返回列表
        </el-button>
        <el-button type="primary" @click="toggleEditMode">
          <el-icon><component :is="isEditMode ? 'Close' : 'Edit'" /></el-icon>
          {{ isEditMode ? '取消' : '编辑' }}
        </el-button>
      </div>
    </div>

    <!-- 加载状态 -->
    <div v-if="loading" class="loading-state">
      <el-icon class="is-loading"><Loading /></el-icon>
      <p>加载中...</p>
    </div>

    <!-- 主内容 -->
    <div v-else class="detail-grid-layout">
      <!-- 左侧主内容 -->
      <div class="main-column">
        <!-- 图片展示 -->
        <div class="detail-card">
          <h3><el-icon><Picture /></el-icon> 餐厅图片</h3>
          <div v-if="isEditMode" class="image-upload-area" @click="triggerImageUpload">
            <el-icon :size="48"><Upload /></el-icon>
            <p>点击上传图片</p>
            <input type="file" ref="imageInputRef" accept="image/*" multiple style="display:none" @change="handleImageSelect" />
          </div>
          <div class="image-list" v-if="currentImages.length > 0">
            <div v-for="(img, index) in currentImages" :key="index" class="image-item">
              <el-image :src="imageBaseUrl + img" fit="cover" />
              <button v-if="isEditMode" class="remove-btn" @click="removeImage(index)">
                <el-icon><Close /></el-icon>
              </button>
            </div>
          </div>
          <div v-else-if="!isEditMode" class="empty-images">
            <p>暂无图片</p>
          </div>
        </div>

        <!-- 基本信息 -->
        <div class="detail-card">
          <h3><el-icon><InfoFilled /></el-icon> 基本信息</h3>
          <div class="detail-grid">
            <template v-if="isEditMode">
              <div class="detail-item">
                <label>餐厅名称 <span class="required">*</span></label>
                <el-input v-model="formData.name" placeholder="请输入餐厅名称" />
              </div>
              <div class="detail-item">
                <label>人均价格</label>
                <el-input-number v-model="formData.price" :min="0" :precision="2" style="width: 100%" />
              </div>
              <div class="detail-item">
                <label>评分</label>
                <span>{{ restaurantData.rating || 0 }} ★</span>
              </div>
              <div class="detail-item">
                <label>状态</label>
                <el-select v-model="formData.status" style="width: 100%">
                  <el-option value="active" label="上架" />
                  <el-option value="inactive" label="下架" />
                </el-select>
              </div>
            </template>
            <template v-else>
              <div class="detail-item">
                <label>餐厅名称</label>
                <span class="value">{{ restaurantData.name || '-' }}</span>
              </div>
              <div class="detail-item">
                <label>人均价格</label>
                <span class="value price">¥{{ restaurantData.price || 0 }}</span>
              </div>
              <div class="detail-item">
                <label>评分</label>
                <span class="value rating">{{ Number(restaurantData.rating) || 0 }} ★</span>
              </div>
              <div class="detail-item">
                <label>状态</label>
                <span class="status-badge" :class="restaurantData.status === 'active' ? 'active' : 'inactive'">
                  {{ restaurantData.status === 'active' ? '上架' : '下架' }}
                </span>
              </div>
            </template>
          </div>
        </div>

        <!-- 位置信息 -->
        <div class="detail-card">
          <h3><el-icon><Location /></el-icon> 位置信息</h3>
          <template v-if="isEditMode">
            <el-input v-model="formData.location" placeholder="请输入详细地址" />
          </template>
          <template v-else>
            <span class="value">{{ restaurantData.location || '-' }}</span>
          </template>
        </div>

        <!-- 餐厅介绍 -->
        <div class="detail-card">
          <h3><el-icon><Document /></el-icon> 餐厅介绍</h3>
          <template v-if="isEditMode">
            <el-input v-model="formData.description" type="textarea" :rows="4" placeholder="请输入餐厅详细介绍" />
          </template>
          <template v-else>
            <div class="description-content" v-html="restaurantData.description || '暂无介绍'"></div>
          </template>
        </div>
      </div>

      <!-- 右侧侧边栏 -->
      <div class="sidebar-column" v-if="!isEditMode && !isNew">
        <div class="detail-card">
          <h3><el-icon><Tools /></el-icon> 快捷操作</h3>
          <div class="quick-actions">
            <button @click="toggleStatus">
              <el-icon><Switch /></el-icon> 上下架
            </button>
            <button class="danger" @click="handleDelete">
              <el-icon><Delete /></el-icon> 删除
            </button>
          </div>
        </div>
      </div>
    </div>

    <!-- 保存/取消按钮组 -->
    <div v-if="isEditMode" class="edit-actions">
      <el-button @click="cancelEdit">{{ isNew ? '取消' : '取消编辑' }}</el-button>
      <el-button type="primary" @click="saveRestaurant" :loading="saving">
        <el-icon><Check /></el-icon> {{ isNew ? '创建' : '保存' }}
      </el-button>
    </div>
  </div>
</template>

<script>
import { ref, reactive, onMounted, computed } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { ElMessage, ElMessageBox } from 'element-plus';
import {
  House, DArrowRight, ArrowLeft, Edit, Close, Picture, Upload,
  InfoFilled, Location, Document, Tools, Switch, Delete, Check, Loading
} from '@element-plus/icons-vue';

export default {
  name: 'RestaurantDetail',
  components: {
    House, DArrowRight, ArrowLeft, Edit, Close, Picture, Upload,
    InfoFilled, Location, Document, Tools, Switch, Delete, Check, Loading
  },
  setup() {
    const route = useRoute();
    const router = useRouter();
    const loading = ref(false);
    const saving = ref(false);
    const isEditMode = ref(false);
    const isNew = ref(false);
    const imageInputRef = ref(null);
    const imageBaseUrl = 'http://localhost:3000';
    const restaurantData = ref({});
    const currentImages = ref([]);

    const formData = reactive({
      name: '', price: 0, status: 'active', location: '', description: '', images: []
    });

    const pageTitle = computed(() => {
      if (isNew.value) return '新增餐厅';
      if (isEditMode.value) return '编辑餐厅';
      return restaurantData.value.name || '餐厅详情';
    });

    const getAxios = () => window.axios || window.parent?.axios || {};
    const axios = getAxios();

    const loadDetail = async () => {
      const id = route.query.id;
      if (!id) { router.push('/restaurants'); return; }
      loading.value = true;
      try {
        const res = await axios.get(`/restaurants/${id}`);
        if (res.code === 0 || res.success) {
          restaurantData.value = res.data || res;
          currentImages.value = parseImages(res.data?.images);
        } else {
          ElMessage.error(res.message || '加载失败');
        }
      } catch (error) {
        ElMessage.error('加载失败');
      } finally {
        loading.value = false;
      }
    };

    const parseImages = (images) => {
      if (!images) return [];
      if (Array.isArray(images)) return images;
      try { return JSON.parse(images); } catch (e) { return []; }
    };

    const initFormData = () => {
      const data = restaurantData.value;
      formData.name = data.name || '';
      formData.price = parseFloat(data.price) || 0;
      formData.status = data.status || 'active';
      formData.location = data.location || '';
      formData.description = data.description || '';
      formData.images = [...currentImages.value];
    };

    const toggleEditMode = () => {
      if (isEditMode.value) {
        isEditMode.value = false;
        if (!isNew.value) { initFormData(); currentImages.value = parseImages(restaurantData.value.images); }
      } else {
        isEditMode.value = true;
        initFormData();
      }
    };

    const cancelEdit = () => {
      if (isNew.value) router.push('/restaurants');
      else { isEditMode.value = false; initFormData(); currentImages.value = parseImages(restaurantData.value.images); }
    };

    const triggerImageUpload = () => imageInputRef.value?.click();

    const handleImageSelect = async (e) => {
      const files = e.target.files;
      if (!files || files.length === 0) return;
      for (const file of files) {
        if (!file.type.startsWith('image/')) continue;
        await uploadImage(file);
      }
      e.target.value = '';
    };

    const uploadImage = async (file) => {
      const token = localStorage.getItem('token');
      const formDataUpload = new FormData();
      formDataUpload.append('image', file);
      try {
        const res = await fetch(`${imageBaseUrl}/api/upload/upload`, {
          method: 'POST',
          headers: { 'Authorization': `Bearer ${token}` },
          body: formDataUpload
        });
        const data = await res.json();
        if (data.code === 0 && data.data?.url) {
          currentImages.value.push(data.data.url);
          ElMessage.success('图片上传成功');
        } else {
          ElMessage.error(data.message || '上传失败');
        }
      } catch (error) {
        ElMessage.error('上传失败');
      }
    };

    const removeImage = (index) => currentImages.value.splice(index, 1);

    const saveRestaurant = async () => {
      if (!formData.name) { ElMessage.error('请输入餐厅名称'); return; }
      saving.value = true;
      try {
        const submitData = {
          name: formData.name, price: formData.price, status: formData.status,
          location: formData.location, description: formData.description,
          cover: currentImages.value[0] || '', images: currentImages.value
        };
        let res;
        if (isNew.value) {
          res = await axios.post('/restaurants', submitData);
        } else {
          res = await axios.put(`/restaurants/${route.query.id}`, submitData);
        }
        if (res.code === 0 || res.success) {
          ElMessage.success(isNew.value ? '创建成功' : '保存成功');
          if (isNew.value) {
            router.push(`/restaurant-detail?id=${res.data?.id || res.data}`);
            isNew.value = false;
            await loadDetail();
          } else {
            restaurantData.value = { ...restaurantData.value, ...submitData };
            isEditMode.value = false;
          }
        } else {
          ElMessage.error(res.message || '保存失败');
        }
      } catch (error) {
        ElMessage.error('保存失败');
      } finally {
        saving.value = false;
      }
    };

    const toggleStatus = async () => {
      const newStatus = restaurantData.value.status === 'active' ? 'inactive' : 'active';
      try {
        await ElMessageBox.confirm(`确定要${newStatus === 'active' ? '上架' : '下架'}该餐厅吗？`, '提示');
        await axios.put(`/restaurants/${route.query.id}`, { status: newStatus });
        restaurantData.value.status = newStatus;
        ElMessage.success('操作成功');
      } catch (error) {
        if (error !== 'cancel') ElMessage.error('操作失败');
      }
    };

    const handleDelete = async () => {
      try {
        await ElMessageBox.confirm('确定要删除该餐厅吗？', '警告', { type: 'warning' });
        await axios.delete(`/restaurants/${route.query.id}`);
        ElMessage.success('删除成功');
        router.push('/restaurants');
      } catch (error) {
        if (error !== 'cancel') ElMessage.error('删除失败');
      }
    };

    onMounted(() => {
      const isEdit = route.query.edit === '1';
      const isNewParam = route.query.new === '1';
      isNew.value = isNewParam;
      isEditMode.value = isNewParam;

      if (isNewParam) {
        currentImages.value = [];
        Object.assign(formData, { name: '', price: 0, status: 'active', location: '', description: '', images: [] });
      } else {
        loadDetail();
        if (isEdit) {
          setTimeout(() => { isEditMode.value = true; initFormData(); }, 300);
        }
      }
    });

    return {
      loading, saving, isEditMode, isNew, restaurantData, currentImages,
      formData, pageTitle, imageBaseUrl, imageInputRef,
      toggleEditMode, cancelEdit, triggerImageUpload, handleImageSelect,
      removeImage, saveRestaurant, toggleStatus, handleDelete
    };
  }
};
</script>

<style scoped>
.restaurant-detail-page { padding: 24px; max-width: 1400px; margin: 0 auto; }
.breadcrumb { display: flex; align-items: center; gap: 8px; margin-bottom: 24px; font-size: 14px; color: var(--text-muted); }
.breadcrumb a { color: var(--text-muted); text-decoration: none; display: flex; align-items: center; gap: 4px; }
.breadcrumb a:hover { color: var(--primary-color); }
.breadcrumb .current { color: var(--text-primary); }
.detail-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 24px; }
.detail-header h1 { font-size: 24px; font-weight: 600; color: var(--text-primary); }
.detail-actions { display: flex; gap: 12px; }
.loading-state { text-align: center; padding: 80px 20px; color: var(--text-muted); }
.loading-state .el-icon { font-size: 48px; margin-bottom: 16px; color: var(--primary-color); }
.detail-grid-layout { display: grid; grid-template-columns: 1fr 360px; gap: 24px; }
@media (max-width: 1200px) { .detail-grid-layout { grid-template-columns: 1fr; } }
.main-column, .sidebar-column { display: flex; flex-direction: column; gap: 24px; }
.detail-card { background: var(--bg-secondary); border-radius: var(--radius-lg); padding: 24px; }
.detail-card h3 { font-size: 16px; font-weight: 600; color: var(--text-primary); margin-bottom: 16px; padding-bottom: 12px; border-bottom: 1px solid var(--border-color); display: flex; align-items: center; gap: 8px; }
.detail-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 20px; }
.detail-item { display: flex; flex-direction: column; gap: 4px; }
.detail-item label { font-size: 13px; color: var(--text-muted); }
.detail-item .value { font-size: 14px; color: var(--text-primary); padding: 8px 0; }
.detail-item .price { font-size: 20px; font-weight: 600; color: var(--primary-color); }
.detail-item .rating { color: #f59e0b; font-weight: 600; }
.required { color: #ef4444; }
.image-upload-area { border: 2px dashed var(--border-color); border-radius: var(--radius-lg); padding: 40px; text-align: center; cursor: pointer; background: var(--bg-primary); }
.image-upload-area:hover { border-color: var(--primary-color); }
.image-list { display: flex; gap: 12px; flex-wrap: wrap; margin-top: 16px; }
.image-item { position: relative; width: 120px; height: 120px; border-radius: var(--radius-md); overflow: hidden; border: 2px solid var(--border-color); }
.image-item .el-image { width: 100%; height: 100%; }
.image-item .remove-btn { position: absolute; top: 4px; right: 4px; width: 24px; height: 24px; background: rgba(239, 68, 68, 0.9); color: white; border: none; border-radius: 50%; cursor: pointer; display: flex; align-items: center; justify-content: center; opacity: 0; transition: opacity 0.2s; }
.image-item:hover .remove-btn { opacity: 1; }
.empty-images { text-align: center; padding: 40px; color: var(--text-muted); }
.description-content { line-height: 1.8; color: var(--text-secondary); }
.status-badge { display: inline-flex; align-items: center; padding: 4px 12px; border-radius: 12px; font-size: 13px; font-weight: 500; }
.status-badge.active { background: #dcfce7; color: #166534; }
.status-badge.inactive { background: #fee2e2; color: #991b1b; }
.quick-actions { display: grid; grid-template-columns: repeat(2, 1fr); gap: 12px; }
.quick-actions button { padding: 12px; border: 1px solid var(--border-color); background: var(--bg-primary); border-radius: var(--radius-md); cursor: pointer; display: flex; align-items: center; justify-content: center; gap: 8px; transition: all 0.2s; color: var(--text-primary); }
.quick-actions button:hover { background: var(--primary-color); color: white; border-color: var(--primary-color); }
.quick-actions button.danger:hover { background: #ef4444; border-color: #ef4444; }
.edit-actions { position: fixed; bottom: 24px; right: 24px; display: flex; gap: 12px; z-index: 100; background: var(--bg-secondary); padding: 16px 24px; border-radius: var(--radius-lg); box-shadow: 0 4px 20px rgba(0, 0, 0, 0.15); }
</style>
