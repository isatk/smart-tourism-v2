<template>
  <div class="announcements">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>通知公告</span>
          <el-button type="primary" @click="handleAdd">
            <el-icon><Plus /></el-icon>发布公告
          </el-button>
        </div>
      </template>

      <el-table :data="tableData" v-loading="loading" stripe>
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="title" label="标题" min-width="200" />
        <el-table-column prop="type" label="类型" width="120">
          <template #default="{ row }">
            <el-tag :type="getTypeColor(row.type)">{{ getTypeText(row.type) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="row.status === 'published' ? 'success' : 'info'">
              {{ row.status === 'published' ? '已发布' : '草稿' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="views" label="浏览量" width="100" />
        <el-table-column prop="publishTime" label="发布时间" width="180" />
        <el-table-column label="操作" width="250" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" @click="handleView(row)">查看</el-button>
            <el-button link type="success" v-if="row.status === 'draft'" @click="handlePublish(row)">发布</el-button>
            <el-button link type="warning" v-if="row.status === 'published'" @click="handleWithdraw(row)">撤回</el-button>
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

    <el-dialog v-model="dialogVisible" :title="isEdit ? '编辑公告' : '发布公告'" width="700px">
      <el-form :model="form" :rules="rules" ref="formRef" label-width="100px">
        <el-form-item label="公告标题" prop="title">
          <el-input v-model="form.title" placeholder="请输入公告标题" />
        </el-form-item>
        <el-form-item label="公告类型" prop="type">
          <el-select v-model="form.type" placeholder="选择公告类型" style="width: 100%">
            <el-option label="系统通知" value="system" />
            <el-option label="活动公告" value="activity" />
            <el-option label="更新日志" value="update" />
            <el-option label="维护通知" value="maintenance" />
          </el-select>
        </el-form-item>
        <el-form-item label="公告内容" prop="content">
          <el-input v-model="form.content" type="textarea" :rows="8" placeholder="请输入公告内容" />
        </el-form-item>
        <el-form-item label="状态" prop="status">
          <el-radio-group v-model="form.status">
            <el-radio value="draft">存为草稿</el-radio>
            <el-radio value="published">立即发布</el-radio>
          </el-radio-group>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmit">确定</el-button>
      </template>
    </el-dialog>

    <el-dialog v-model="viewVisible" title="公告详情" width="700px">
      <div class="announcement-detail" v-if="currentAnnouncement">
        <h2 class="detail-title">{{ currentAnnouncement.title }}</h2>
        <div class="detail-meta">
          <el-tag :type="getTypeColor(currentAnnouncement.type)">{{ getTypeText(currentAnnouncement.type) }}</el-tag>
          <span class="meta-time">发布时间：{{ currentAnnouncement.publishTime }}</span>
          <span class="meta-views">浏览量：{{ currentAnnouncement.views }}</span>
        </div>
        <el-divider />
        <div class="detail-content">{{ currentAnnouncement.content }}</div>
      </div>
      <template #footer>
        <el-button @click="viewVisible = false">关闭</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script>
import { ref, reactive, onMounted } from 'vue';
import { ElMessage, ElMessageBox } from 'element-plus';

export default {
  name: 'Announcements',
  setup() {
    const loading = ref(false);
    const dialogVisible = ref(false);
    const viewVisible = ref(false);
    const isEdit = ref(false);
    const formRef = ref(null);
    const currentPage = ref(1);
    const pageSize = ref(10);
    const total = ref(0);
    const currentAnnouncement = ref(null);

    const form = reactive({
      id: null,
      title: '',
      type: 'system',
      content: '',
      status: 'draft'
    });

    const rules = {
      title: [{ required: true, message: '请输入公告标题', trigger: 'blur' }],
      type: [{ required: true, message: '请选择公告类型', trigger: 'change' }],
      content: [{ required: true, message: '请输入公告内容', trigger: 'blur' }]
    };

    const tableData = ref([
      { id: 1, title: '关于系统升级维护的通知', type: 'maintenance', status: 'published', views: 1256, publishTime: '2026-03-20 10:00:00', content: '系统将于2026年3月25日凌晨2:00-6:00进行升级维护，届时部分功能将暂停使用。' },
      { id: 2, title: '五一黄金周优惠活动公告', type: 'activity', status: 'published', views: 2580, publishTime: '2026-03-18 14:30:00', content: '五一黄金周期间，所有景点门票8折优惠，酒店预订满500减100。' },
      { id: 3, title: '新功能上线通知', type: 'update', status: 'published', views: 980, publishTime: '2026-03-15 09:00:00', content: '新增智能行程规划功能，支持一键生成旅行计划。' },
      { id: 4, title: '端午特惠活动预告', type: 'activity', status: 'draft', views: 0, publishTime: '-', content: '端午期间将推出特色活动，敬请期待。' }
    ]);

    const getTypeColor = (type) => {
      const colors = { system: 'primary', activity: 'success', update: 'warning', maintenance: 'danger' };
      return colors[type] || 'info';
    };

    const getTypeText = (type) => {
      const texts = { system: '系统通知', activity: '活动公告', update: '更新日志', maintenance: '维护通知' };
      return texts[type] || type;
    };

    const loadData = () => {
      loading.value = true;
      setTimeout(() => {
        total.value = tableData.value.length;
        loading.value = false;
      }, 500);
    };

    const handleAdd = () => {
      isEdit.value = false;
      Object.assign(form, { id: null, title: '', type: 'system', content: '', status: 'draft' });
      dialogVisible.value = true;
    };

    const handleView = (row) => {
      currentAnnouncement.value = row;
      viewVisible.value = true;
    };

    const handlePublish = async (row) => {
      await ElMessageBox.confirm('确定要发布该公告吗？', '提示');
      row.status = 'published';
      row.publishTime = new Date().toLocaleString();
      ElMessage.success('发布成功');
    };

    const handleWithdraw = async (row) => {
      await ElMessageBox.confirm('确定要撤回该公告吗？', '提示');
      row.status = 'draft';
      ElMessage.success('已撤回');
    };

    const handleDelete = async (row) => {
      await ElMessageBox.confirm('确定要删除该公告吗？', '警告', { type: 'warning' });
      tableData.value = tableData.value.filter(item => item.id !== row.id);
      ElMessage.success('删除成功');
    };

    const handleSubmit = async () => {
      const valid = await formRef.value.validate().catch(() => false);
      if (!valid) return;

      if (form.status === 'published') {
        form.publishTime = new Date().toLocaleString();
      }

      if (isEdit.value) {
        const index = tableData.value.findIndex(item => item.id === form.id);
        if (index !== -1) tableData.value[index] = { ...form };
        ElMessage.success('编辑成功');
      } else {
        form.id = Math.max(...tableData.value.map(item => item.id)) + 1;
        tableData.value.unshift({ ...form, views: 0, publishTime: form.status === 'published' ? form.publishTime : '-' });
        ElMessage.success('发布成功');
      }
      dialogVisible.value = false;
    };

    onMounted(() => loadData());

    return {
      loading, dialogVisible, viewVisible, isEdit, formRef,
      form, rules, tableData, currentPage, pageSize, total, currentAnnouncement,
      loadData, handleAdd, handleView, handlePublish, handleWithdraw, handleDelete, handleSubmit,
      getTypeColor, getTypeText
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

.announcement-detail {
  padding: 20px;
}

.detail-title {
  font-size: 24px;
  font-weight: bold;
  margin-bottom: 16px;
  text-align: center;
}

.detail-meta {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 20px;
  color: #999;
  font-size: 14px;
}

.meta-time,
.meta-views {
  margin-left: 20px;
}

.detail-content {
  font-size: 16px;
  line-height: 1.8;
  color: #333;
  white-space: pre-wrap;
}
</style>
