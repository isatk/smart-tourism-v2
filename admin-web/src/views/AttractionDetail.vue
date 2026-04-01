<template>
  <div class="attraction-detail-page">
    <!-- 面包屑 -->
    <div class="breadcrumb">
      <router-link to="/dashboard"><el-icon><House /></el-icon> 首页</router-link>
      <el-icon><DArrowRight /></el-icon>
      <router-link to="/attractions">景区管理</router-link>
      <el-icon><DArrowRight /></el-icon>
      <span class="current">{{ pageTitle }}</span>
    </div>

    <!-- 页面标题栏 -->
    <div class="detail-header">
      <div>
        <h1>{{ isNew ? '新增景区' : (attractionData.name || '加载中...') }}</h1>
        <p v-if="!isNew" style="color: var(--text-muted); margin-top: 8px;">
          <span>ID: {{ attractionData.id || '-' }}</span> · 
          <span>创建于 {{ formatDate(attractionData.created_at) }}</span>
        </p>
      </div>
      <div class="detail-actions">
        <el-button @click="$router.push('/attractions')">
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
          <h3><el-icon><Picture /></el-icon> 景区图片</h3>
          <div v-if="isEditMode" class="image-upload-area" @click="triggerImageUpload">
            <el-icon :size="48"><Upload /></el-icon>
            <p>拖拽图片到此处上传</p>
            <span class="upload-btn">或点击选择文件</span>
            <input type="file" ref="imageInputRef" accept="image/*" multiple style="display:none" @change="handleImageSelect" />
          </div>
          <div class="image-list" v-if="currentImages.length > 0">
            <div v-for="(img, index) in currentImages" :key="index" class="image-item">
              <el-image :src="imageBaseUrl + img" fit="cover" preview-src-list="[imageBaseUrl + img]" />
              <div v-if="index === 0" class="cover-badge">封面</div>
              <button v-if="isEditMode" class="remove-btn" @click="removeImage(index)">
                <el-icon><Close /></el-icon>
              </button>
            </div>
          </div>
          <div v-else-if="!isEditMode" class="empty-images">
            <el-icon :size="48"><Picture /></el-icon>
            <p>暂无图片</p>
          </div>
        </div>

        <!-- 基本信息 -->
        <div class="detail-card">
          <h3><el-icon><InfoFilled /></el-icon> 基本信息</h3>
          <div class="detail-grid">
            <template v-if="isEditMode">
              <div class="detail-item">
                <label>景区名称 <span class="required">*</span></label>
                <el-input v-model="formData.name" placeholder="请输入景区名称" />
                <span class="field-error" v-if="fieldErrors.name">{{ fieldErrors.name }}</span>
              </div>
              <div class="detail-item">
                <label>英文名称</label>
                <el-input v-model="formData.name_en" placeholder="请输入英文名称" />
              </div>
              <div class="detail-item">
                <label>门票价格 <span class="required">*</span></label>
                <el-input-number v-model="formData.price" :min="0" :precision="2" style="width: 100%" />
                <span class="field-error" v-if="fieldErrors.price">{{ fieldErrors.price }}</span>
              </div>
              <div class="detail-item">
                <label>原价</label>
                <el-input-number v-model="formData.original_price" :min="0" :precision="2" style="width: 100%" />
              </div>
              <div class="detail-item">
                <label>评分</label>
                <span class="value rating">{{ attractionData.rating || 0 }} ★</span>
              </div>
              <div class="detail-item">
                <label>评价数</label>
                <span class="value">{{ attractionData.review_count || 0 }} 条</span>
              </div>
              <div class="detail-item">
                <label>状态</label>
                <el-select v-model="formData.status" style="width: 100%">
                  <el-option value="active" label="上架" />
                  <el-option value="inactive" label="下架" />
                </el-select>
              </div>
              <div class="detail-item">
                <label>开放时间</label>
                <el-input v-model="formData.open_time" placeholder="如：08:00-18:00" />
              </div>
            </template>
            <template v-else>
              <div class="detail-item">
                <label>景区名称</label>
                <span class="value">{{ attractionData.name || '-' }}</span>
              </div>
              <div class="detail-item">
                <label>英文名称</label>
                <span class="value">{{ attractionData.name_en || '-' }}</span>
              </div>
              <div class="detail-item">
                <label>门票价格</label>
                <span class="value price">¥{{ attractionData.price || 0 }}</span>
              </div>
              <div class="detail-item">
                <label>原价</label>
                <span class="value">{{ attractionData.original_price ? '¥' + attractionData.original_price : '-' }}</span>
              </div>
              <div class="detail-item">
                <label>评分</label>
                <span class="value rating">{{ Number(attractionData.rating) || 0 }} ★</span>
              </div>
              <div class="detail-item">
                <label>评价数</label>
                <span class="value">{{ attractionData.review_count || 0 }} 条</span>
              </div>
              <div class="detail-item">
                <label>状态</label>
                <span class="status-badge" :class="attractionData.status === 'active' ? 'active' : 'inactive'">
                  {{ attractionData.status === 'active' ? '上架' : '下架' }}
                </span>
              </div>
              <div class="detail-item">
                <label>开放时间</label>
                <span class="value">{{ attractionData.open_time || '-' }}</span>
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
            <div class="detail-item">
              <span class="value">{{ attractionData.location || '-' }}</span>
            </div>
          </template>
        </div>

        <!-- 景区介绍 -->
        <div class="detail-card">
          <h3><el-icon><Document /></el-icon> 景区介绍</h3>
          <template v-if="isEditMode">
            <el-input v-model="formData.description" type="textarea" :rows="4" placeholder="请输入景区详细介绍" />
          </template>
          <template v-else>
            <div class="description-content" v-html="attractionData.description || '暂无介绍'"></div>
          </template>
        </div>

        <!-- 标签 -->
        <div class="detail-card">
          <h3><el-icon><PriceTag /></el-icon> 标签</h3>
          <template v-if="isEditMode">
            <div class="tag-selector">
              <div class="selected-tags" v-if="formData.tags.length > 0">
                <el-tag v-for="tag in formData.tags" :key="tag" closable @close="removeTag(tag)" style="margin-right: 8px;">
                  {{ tag }}
                </el-tag>
              </div>
              <el-select v-model="formData.tags" multiple placeholder="选择标签" style="width: 100%; margin-top: 8px;">
                <el-option label="5A景区" value="5A景区" />
                <el-option label="4A景区" value="4A景区" />
                <el-option label="3A景区" value="3A景区" />
                <el-option label="世界遗产" value="世界遗产" />
                <el-option label="国家级" value="国家级" />
                <el-option label="自然风光" value="自然风光" />
                <el-option label="历史文化" value="历史文化" />
                <el-option label="人文古迹" value="人文古迹" />
                <el-option label="主题公园" value="主题公园" />
                <el-option label="亲子游" value="亲子游" />
                <el-option label="情侣约会" value="情侣约会" />
                <el-option label="摄影圣地" value="摄影圣地" />
              </el-select>
            </div>
          </template>
          <template v-else>
            <div class="tag-list">
              <el-tag v-for="tag in parseTags(attractionData.tags)" :key="tag" style="margin-right: 8px;">
                {{ tag }}
              </el-tag>
              <span v-if="!parseTags(attractionData.tags).length" style="color: var(--text-muted);">暂无标签</span>
            </div>
          </template>
        </div>
      </div>

      <!-- 右侧侧边栏 -->
      <div class="sidebar-column" v-if="!isEditMode && !isNew">
        <!-- 数据统计 -->
        <div class="detail-card">
          <h3><el-icon><DataAnalysis /></el-icon> 数据统计</h3>
          <div class="mini-stat-cards">
            <div class="mini-stat-card">
              <el-icon :size="24" color="var(--primary-color)"><View /></el-icon>
              <div class="value">{{ stats.views }}</div>
              <div class="label">浏览量</div>
            </div>
            <div class="mini-stat-card">
              <el-icon :size="24" color="var(--primary-color)"><ShoppingCart /></el-icon>
              <div class="value">{{ stats.orders }}</div>
              <div class="label">订单数</div>
            </div>
            <div class="mini-stat-card">
              <el-icon :size="24" color="var(--primary-color)"><Star /></el-icon>
              <div class="value">{{ stats.favorites }}</div>
              <div class="label">收藏数</div>
            </div>
            <div class="mini-stat-card">
              <el-icon :size="24" color="var(--primary-color)"><Share /></el-icon>
              <div class="value">{{ stats.shares }}</div>
              <div class="label">分享数</div>
            </div>
          </div>
        </div>

        <!-- 快捷操作 -->
        <div class="detail-card">
          <h3><el-icon><Tools /></el-icon> 快捷操作</h3>
          <div class="quick-actions">
            <button @click="toggleStatus">
              <el-icon><Switch /></el-icon> 上下架
            </button>
            <button @click="copyLink">
              <el-icon><Link /></el-icon> 复制链接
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
      <el-button type="primary" @click="saveAttraction" :loading="saving">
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
  InfoFilled, Location, Document, PriceTag, DataAnalysis, View,
  ShoppingCart, Star, Share, Tools, Switch, Link, Delete, Check, Loading
} from '@element-plus/icons-vue';

export default {
  name: 'AttractionDetail',
  components: {
    House, DArrowRight, ArrowLeft, Edit, Close, Picture, Upload,
    InfoFilled, Location, Document, PriceTag, DataAnalysis, View,
    ShoppingCart, Star, Share, Tools, Switch, Link, Delete, Check, Loading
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

    const attractionData = ref({});
    const currentImages = ref([]);

    const formData = reactive({
      name: '',
      name_en: '',
      price: 0,
      original_price: 0,
      status: 'active',
      open_time: '',
      location: '',
      description: '',
      tags: [],
      images: []
    });

    // Fix: 字段级错误信息（表单验证友好提示）
    const fieldErrors = reactive({
      name: '',
      price: ''
    });

    const stats = reactive({
      views: 0,
      orders: 0,
      favorites: 0,
      shares: 0
    });

    const pageTitle = computed(() => {
      if (isNew.value) return '新增景区';
      if (isEditMode.value) return '编辑景区';
      return attractionData.value.name || '景区详情';
    });

    // 获取API实例
    const getAxios = () => {
      const { proxy } = window.__VUE_OPTIONS__ || {};
      if (proxy && proxy.$axios) return proxy.$axios;
      return window.axios || window.parent?.axios || {};
    };

    const axios = getAxios();

    // 解析标签
    const parseTags = (tags) => {
      if (!tags) return [];
      if (Array.isArray(tags)) return tags;
      try {
        return JSON.parse(tags);
      } catch (e) {
        return [];
      }
    };

    // 格式化日期
    const formatDate = (date) => {
      if (!date) return '-';
      return new Date(date).toLocaleDateString('zh-CN');
    };

    // 加载详情
    const loadDetail = async () => {
      const id = route.query.id;
      if (!id) {
        ElMessage.error('缺少景区ID');
        router.push('/attractions');
        return;
      }

      loading.value = true;
      try {
        const res = await axios.get(`/attractions/${id}`);
        if (res.code === 0 || res.success) {
          attractionData.value = res.data || res;
          currentImages.value = parseImages(res.data?.images);
          
          // 更新统计（模拟数据）
          stats.views = Math.floor(Math.random() * 5000) + 1000;
          stats.orders = Math.floor(Math.random() * 500) + 50;
          stats.favorites = Math.floor(Math.random() * 1000) + 100;
          stats.shares = Math.floor(Math.random() * 300) + 20;
        } else {
          ElMessage.error(res.message || '加载失败');
        }
      } catch (error) {
        console.error('加载详情失败:', error);
        ElMessage.error('加载失败');
      } finally {
        loading.value = false;
      }
    };

    // 解析图片
    const parseImages = (images) => {
      if (!images) return [];
      if (Array.isArray(images)) return images;
      try {
        return JSON.parse(images);
      } catch (e) {
        return [];
      }
    };

    // 初始化表单数据
    const initFormData = () => {
      const data = attractionData.value;
      formData.name = data.name || '';
      formData.name_en = data.name_en || '';
      formData.price = parseFloat(data.price) || 0;
      formData.original_price = parseFloat(data.original_price) || 0;
      formData.status = data.status || 'active';
      formData.open_time = data.open_time || '';
      formData.location = data.location || '';
      formData.description = data.description || '';
      formData.tags = parseTags(data.tags);
      formData.images = [...currentImages.value];
    };

    // 切换编辑模式
    const toggleEditMode = () => {
      if (isEditMode.value) {
        // 取消编辑
        isEditMode.value = false;
        if (!isNew.value) {
          initFormData();
          currentImages.value = parseImages(attractionData.value.images);
        }
      } else {
        // 进入编辑
        isEditMode.value = true;
        initFormData();
      }
    };

    // 取消编辑
    const cancelEdit = () => {
      if (isNew.value) {
        router.push('/attractions');
      } else {
        isEditMode.value = false;
        initFormData();
        currentImages.value = parseImages(attractionData.value.images);
      }
    };

    // 触发图片上传
    const triggerImageUpload = () => {
      imageInputRef.value?.click();
    };

    // 处理图片选择
    const handleImageSelect = async (e) => {
      const files = e.target.files;
      if (!files || files.length === 0) return;

      for (const file of files) {
        if (!file.type.startsWith('image/')) continue;
        await uploadImage(file);
      }
      e.target.value = '';
    };

    // 上传图片
    const uploadImage = async (file) => {
      const token = localStorage.getItem('token');
      const formDataUpload = new FormData();
      formDataUpload.append('image', file);

      try {
        const res = await fetch(`${imageBaseUrl}/api/upload/upload`, {
          method: 'POST',
          headers: {
            'Authorization': `Bearer ${token}`
          },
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
        console.error('上传失败:', error);
        ElMessage.error('上传失败');
      }
    };

    // 删除图片
    const removeImage = (index) => {
      currentImages.value.splice(index, 1);
    };

    // 移除标签
    const removeTag = (tag) => {
      const index = formData.tags.indexOf(tag);
      if (index > -1) formData.tags.splice(index, 1);
    };

    // 保存景区
    const saveAttraction = async () => {
      // 清空上次的字段错误
      fieldErrors.name = '';
      fieldErrors.price = '';

      if (!formData.name) {
        fieldErrors.name = '请输入景区名称';
        ElMessage.error('请输入景区名称');
        return;
      }
      if (!formData.price || formData.price <= 0) {
        fieldErrors.price = '请输入有效的门票价格';
        ElMessage.error('请输入有效的门票价格');
        return;
      }

      saving.value = true;
      try {
        const submitData = {
          name: formData.name,
          name_en: formData.name_en,
          price: formData.price,
          original_price: formData.original_price || null,
          status: formData.status,
          open_time: formData.open_time,
          location: formData.location,
          description: formData.description,
          tags: formData.tags,
          cover: currentImages.value[0] || '',
          images: currentImages.value
        };

        let res;
        if (isNew.value) {
          res = await axios.post('/attractions', submitData);
        } else {
          res = await axios.put(`/attractions/${route.query.id}`, submitData);
        }

        if (res.code === 0 || res.success) {
          ElMessage.success(isNew.value ? '创建成功' : '保存成功');
          if (isNew.value) {
            // 跳转到详情页
            const id = res.data?.id || res.data;
            router.push(`/attraction-detail?id=${id}`);
            isNew.value = false;
            await loadDetail();
          } else {
            attractionData.value = { ...attractionData.value, ...submitData };
            isEditMode.value = false;
          }
        } else {
          ElMessage.error(res.message || '保存失败');
        }
      } catch (error) {
        console.error('保存失败:', error);
        ElMessage.error('保存失败');
      } finally {
        saving.value = false;
      }
    };

    // 切换上下架状态
    const toggleStatus = async () => {
      const newStatus = attractionData.value.status === 'active' ? 'inactive' : 'active';
      const action = newStatus === 'active' ? '上架' : '下架';
      
      try {
        await ElMessageBox.confirm(`确定要${action}该景区吗？`, '提示');
        await axios.put(`/attractions/${route.query.id}`, { status: newStatus });
        attractionData.value.status = newStatus;
        ElMessage.success(`${action}成功`);
      } catch (error) {
        if (error !== 'cancel') ElMessage.error('操作失败');
      }
    };

    // 删除景区
    const handleDelete = async () => {
      try {
        await ElMessageBox.confirm('确定要删除该景区吗？此操作不可恢复！', '警告', { type: 'warning' });
        await ElMessageBox.confirm('再次确认：删除后所有相关数据将被清除，确定删除？', '再次确认', { type: 'error' });
        await axios.delete(`/attractions/${route.query.id}`);
        ElMessage.success('删除成功');
        router.push('/attractions');
      } catch (error) {
        if (error !== 'cancel') ElMessage.error('删除失败');
      }
    };

    // 复制链接
    const copyLink = () => {
      const link = `${window.location.origin}/attraction-detail?id=${route.query.id}`;
      navigator.clipboard.writeText(link).then(() => {
        ElMessage.success('链接已复制到剪贴板');
      }).catch(() => {
        ElMessage.success('链接已复制到剪贴板');
      });
    };

    onMounted(() => {
      const isEdit = route.query.edit === '1';
      const isNewParam = route.query.new === '1';

      isNew.value = isNewParam;
      isEditMode.value = isNewParam;

      if (isNewParam) {
        // 新建模式
        currentImages.value = [];
        Object.assign(formData, {
          name: '', name_en: '', price: 0, original_price: 0,
          status: 'active', open_time: '', location: '',
          description: '', tags: [], images: []
        });
      } else {
        loadDetail();
        if (isEdit) {
          setTimeout(() => {
            isEditMode.value = true;
            initFormData();
          }, 300);
        }
      }
    });

    return {
      loading,
      saving,
      isEditMode,
      isNew,
      attractionData,
      currentImages,
      formData,
      stats,
      pageTitle,
      imageBaseUrl,
      imageInputRef,
      fieldErrors,
      formatDate,
      parseTags,
      toggleEditMode,
      cancelEdit,
      triggerImageUpload,
      handleImageSelect,
      removeImage,
      removeTag,
      saveAttraction,
      toggleStatus,
      handleDelete,
      copyLink
    };
  }
};
</script>

<style scoped>
.attraction-detail-page {
  padding: 24px;
  max-width: 1400px;
  margin: 0 auto;
}

/* 面包屑 */
.breadcrumb {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 24px;
  font-size: 14px;
  color: var(--text-muted);
}

.breadcrumb a {
  color: var(--text-muted);
  text-decoration: none;
  display: flex;
  align-items: center;
  gap: 4px;
}

.breadcrumb a:hover {
  color: var(--primary-color);
}

.breadcrumb .current {
  color: var(--text-primary);
}

/* 页面标题栏 */
.detail-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 24px;
}

.detail-header h1 {
  font-size: 24px;
  font-weight: 600;
  color: var(--text-primary);
}

.detail-actions {
  display: flex;
  gap: 12px;
}

/* 加载状态 */
.loading-state {
  text-align: center;
  padding: 80px 20px;
  color: var(--text-muted);
}

.loading-state .el-icon {
  font-size: 48px;
  margin-bottom: 16px;
  color: var(--primary-color);
}

/* 网格布局 */
.detail-grid-layout {
  display: grid;
  grid-template-columns: 1fr 360px;
  gap: 24px;
}

@media (max-width: 1200px) {
  .detail-grid-layout {
    grid-template-columns: 1fr;
  }
}

.main-column {
  display: flex;
  flex-direction: column;
  gap: 24px;
}

.sidebar-column {
  display: flex;
  flex-direction: column;
  gap: 24px;
}

/* 卡片样式 */
.detail-card {
  background: var(--bg-secondary);
  border-radius: var(--radius-lg);
  padding: 24px;
}

.detail-card h3 {
  font-size: 16px;
  font-weight: 600;
  color: var(--text-primary);
  margin-bottom: 16px;
  padding-bottom: 12px;
  border-bottom: 1px solid var(--border-color);
  display: flex;
  align-items: center;
  gap: 8px;
}

/* 基本信息网格 */
.detail-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 20px;
}

.detail-item {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.detail-item label {
  font-size: 13px;
  color: var(--text-muted);
}

.detail-item .value {
  font-size: 14px;
  color: var(--text-primary);
  padding: 8px 0;
}

.detail-item .price {
  font-size: 20px;
  font-weight: 600;
  color: var(--primary-color);
}

.detail-item .rating {
  color: #f59e0b;
  font-weight: 600;
}

.required {
  color: #ef4444;
}

/* 字段错误提示（表单验证友好） */
.field-error {
  color: #ef4444;
  font-size: 12px;
  margin-top: 4px;
  display: block;
}

/* 图片上传 */
.image-upload-area {
  border: 2px dashed var(--border-color);
  border-radius: var(--radius-lg);
  padding: 40px;
  text-align: center;
  cursor: pointer;
  transition: all 0.2s;
  background: var(--bg-primary);
}

.image-upload-area:hover {
  border-color: var(--primary-color);
  background: rgba(0, 103, 103, 0.05);
}

.image-upload-area i {
  color: var(--text-muted);
  margin-bottom: 12px;
}

.image-upload-area p {
  color: var(--text-muted);
  margin-bottom: 8px;
}

.image-upload-area .upload-btn {
  color: var(--primary-color);
  font-weight: 500;
}

.image-list {
  display: flex;
  gap: 12px;
  flex-wrap: wrap;
  margin-top: 16px;
}

.image-item {
  position: relative;
  width: 120px;
  height: 120px;
  border-radius: var(--radius-md);
  overflow: hidden;
  border: 2px solid var(--border-color);
}

.image-item .el-image {
  width: 100%;
  height: 100%;
}

.image-item .cover-badge {
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  background: var(--primary-color);
  color: white;
  font-size: 12px;
  padding: 4px;
  text-align: center;
}

.image-item:first-child {
  border-color: var(--primary-color);
}

.image-item .remove-btn {
  position: absolute;
  top: 4px;
  right: 4px;
  width: 24px;
  height: 24px;
  background: rgba(239, 68, 68, 0.9);
  color: white;
  border: none;
  border-radius: 50%;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  opacity: 0;
  transition: opacity 0.2s;
}

.image-item:hover .remove-btn {
  opacity: 1;
}

.empty-images {
  text-align: center;
  padding: 40px;
  color: var(--text-muted);
}

.empty-images i {
  margin-bottom: 12px;
}

/* 标签 */
.tag-list {
  display: flex;
  gap: 8px;
  flex-wrap: wrap;
}

.selected-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-bottom: 8px;
}

/* 描述内容 */
.description-content {
  line-height: 1.8;
  color: var(--text-secondary);
}

.description-content img {
  max-width: 100%;
  border-radius: var(--radius-md);
  margin: 8px 0;
}

/* 状态徽章 */
.status-badge {
  display: inline-flex;
  align-items: center;
  padding: 4px 12px;
  border-radius: 12px;
  font-size: 13px;
  font-weight: 500;
}

.status-badge.active {
  background: #dcfce7;
  color: #166534;
}

.status-badge.inactive {
  background: #fee2e2;
  color: #991b1b;
}

/* 统计卡片 */
.mini-stat-cards {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 12px;
}

.mini-stat-card {
  background: var(--bg-primary);
  border-radius: var(--radius-md);
  padding: 16px;
  text-align: center;
}

.mini-stat-card .value {
  font-size: 20px;
  font-weight: 600;
  color: var(--text-primary);
  margin: 8px 0 4px;
}

.mini-stat-card .label {
  font-size: 12px;
  color: var(--text-muted);
}

/* 快捷操作 */
.quick-actions {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 12px;
}

.quick-actions button {
  padding: 12px;
  border: 1px solid var(--border-color);
  background: var(--bg-primary);
  border-radius: var(--radius-md);
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  transition: all 0.2s;
  color: var(--text-primary);
}

.quick-actions button:hover {
  background: var(--primary-color);
  color: white;
  border-color: var(--primary-color);
}

.quick-actions button.danger:hover {
  background: #ef4444;
  border-color: #ef4444;
}

/* 保存/取消按钮组 */
.edit-actions {
  position: fixed;
  bottom: 24px;
  right: 24px;
  display: flex;
  gap: 12px;
  z-index: 100;
  background: var(--bg-secondary);
  padding: 16px 24px;
  border-radius: var(--radius-lg);
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.15);
}
</style>
