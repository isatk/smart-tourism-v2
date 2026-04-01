<template>
  <div class="business-login-container">
    <el-card class="login-card">
      <template #header>
        <div class="card-header">
          <h2>商家管理登录</h2>
          <el-tag type="success">商家端</el-tag>
        </div>
      </template>
      <el-form :model="form" :rules="rules" ref="formRef">
        <el-form-item prop="username">
          <el-input
            v-model="form.username"
            placeholder="请输入用户名"
            prefix-icon="User"
            size="large"
          />
        </el-form-item>
        <el-form-item prop="password">
          <el-input
            v-model="form.password"
            type="password"
            placeholder="请输入密码"
            prefix-icon="Lock"
            size="large"
            @keyup.enter="handleLogin"
          />
        </el-form-item>
        <el-form-item>
          <el-button
            type="primary"
            size="large"
            :loading="loading"
            @click="handleLogin"
            style="width: 100%"
          >
            登录
          </el-button>
        </el-form-item>
      </el-form>
      <div class="tips">
        <p>测试账号：platform_admin / platform123</p>
        <p>景区账号：gugong_admin / scenic123</p>
        <p>酒店账号：wangfu_admin / hotel123</p>
        <p>餐厅账号：quanjude_admin / restaurant123</p>
      </div>
      <div class="back-link">
        <el-link type="primary" @click="$router.push('/login')">← 返回平台管理登录</el-link>
      </div>
    </el-card>
  </div>
</template>

<script>
import { ref, reactive } from 'vue';
import { useRouter } from 'vue-router';
import { ElMessage } from 'element-plus';

export default {
  name: 'BusinessLogin',
  setup() {
    const { proxy } = getCurrentInstance ? getCurrentInstance() : { proxy: window.__VUE_PROXY__ };
    const router = useRouter();
    const formRef = ref(null);
    const loading = ref(false);
    const form = reactive({
      username: '',
      password: ''
    });

    const rules = {
      username: [{ required: true, message: '请输入用户名', trigger: 'blur' }],
      password: [{ required: true, message: '请输入密码', trigger: 'blur' }]
    };

    const handleLogin = async () => {
      const valid = await formRef.value.validate().catch(() => false);
      if (!valid) return;

      loading.value = true;
      try {
        const res = await proxy.$axios.post('/business/login', {
          username: form.username,
          password: form.password
        });

        if (res.code === 0) {
          localStorage.setItem('business_token', res.data.token);
          localStorage.setItem('business_user', JSON.stringify(res.data.user));
          localStorage.setItem('business_type', res.data.user.type);
          localStorage.setItem('business_id', res.data.user.businessId || '');
          ElMessage.success('登录成功');
          router.push('/business-dashboard');
        } else {
          ElMessage.error(res.message || '登录失败');
        }
      } catch (error) {
        console.error('登录错误:', error);
        ElMessage.error(error.response?.data?.message || '登录失败，请检查网络');
      } finally {
        loading.value = false;
      }
    };

    return { form, rules, formRef, loading, handleLogin };
  }
};
</script>

<style scoped>
.business-login-container {
  height: 100vh;
  display: flex;
  justify-content: center;
  align-items: center;
  background: linear-gradient(135deg, #11998e 0%, #38ef7d 100%);
}

.login-card {
  width: 420px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.card-header h2 {
  margin: 0;
  color: #333;
  font-size: 20px;
}

.tips {
  font-size: 12px;
  color: #999;
  background: #f5f5f5;
  padding: 10px;
  border-radius: 4px;
  margin-top: 10px;
}

.tips p {
  margin: 3px 0;
}

.back-link {
  text-align: center;
  margin-top: 15px;
}
</style>
