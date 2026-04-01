<template>
  <div class="settings">
    <el-card>
      <template #header>
        <span>系统设置</span>
      </template>

      <el-form :model="form" label-width="120px" style="max-width: 600px">
        <el-form-item label="系统名称">
          <el-input v-model="form.systemName" />
        </el-form-item>
        <el-form-item label="系统Logo">
          <el-input v-model="form.logo" />
        </el-form-item>
        <el-form-item label="版权信息">
          <el-input v-model="form.copyright" />
        </el-form-item>
        <el-form-item label="版本号">
          <el-input v-model="form.version" disabled />
        </el-form-item>
        <el-divider />
        <el-form-item label="短信服务">
          <el-switch v-model="form.smsEnabled" />
        </el-form-item>
        <el-form-item label="邮件服务">
          <el-switch v-model="form.emailEnabled" />
        </el-form-item>
        <el-form-item label="维护模式">
          <el-switch v-model="form.maintenance" />
        </el-form-item>
        <el-divider />
        <el-form-item>
          <el-button type="primary" @click="handleSave">保存设置</el-button>
          <el-button @click="handleReset">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <el-card style="margin-top: 20px">
      <template #header>
        <span>操作日志</span>
      </template>
      <el-table :data="logs" stripe>
        <el-table-column prop="time" label="时间" width="180" />
        <el-table-column prop="user" label="操作人" width="120" />
        <el-table-column prop="action" label="操作" />
        <el-table-column prop="ip" label="IP地址" width="140" />
      </el-table>
      <el-pagination
        v-model:current-page="logPage"
        :page-size="5"
        :total="logTotal"
        layout="total, prev, pager, next"
        style="margin-top: 20px"
      />
    </el-card>
  </div>
</template>

<script>
import { ref, reactive, onMounted, getCurrentInstance } from 'vue';
import { ElMessage } from 'element-plus';

export default {
  name: 'Settings',
  setup() {
    const { proxy } = getCurrentInstance();
    const axios = proxy.$axios;

    const form = reactive({
      systemName: '智慧旅游管理后台',
      logo: '',
      copyright: '© 2026 Tourist App',
      version: '1.0.0',
      smsEnabled: true,
      emailEnabled: false,
      maintenance: false
    });

    const logs = ref([
      { time: '2026-03-24 10:30:00', user: 'admin', action: '登录系统', ip: '192.168.1.100' },
      { time: '2026-03-24 10:32:00', user: 'admin', action: '添加景点：故宫博物院', ip: '192.168.1.100' },
      { time: '2026-03-24 10:35:00', user: 'admin', action: '编辑酒店信息', ip: '192.168.1.100' },
      { time: '2026-03-24 10:40:00', user: 'admin', action: '处理订单退款', ip: '192.168.1.100' },
      { time: '2026-03-24 11:00:00', user: 'admin', action: '修改优惠券', ip: '192.168.1.100' }
    ]);
    const logPage = ref(1);
    const logTotal = ref(logs.value.length);

    const handleSave = async () => {
      try {
        // 系统设置API待开发，此处为占位调用
        // TODO: 后端实现 /api/system/settings 后取消注释
        // await axios.put('/api/system/settings', { ...form });
        ElMessage.success('设置已保存（系统设置API待后端开发）');
      } catch (error) {
        ElMessage.error('保存设置失败');
      }
    };

    const handleReset = () => {
      Object.assign(form, {
        systemName: '智慧旅游管理后台',
        logo: '',
        copyright: '© 2026 Tourist App',
        version: '1.0.0',
        smsEnabled: true,
        emailEnabled: false,
        maintenance: false
      });
      ElMessage.info('已重置');
    };

    return {
      form, logs, logPage, logTotal, handleSave, handleReset
    };
  }
};
</script>

<style scoped>
</style>
