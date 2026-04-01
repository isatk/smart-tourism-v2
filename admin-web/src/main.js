import { createApp } from 'vue';
import ElementPlus from 'element-plus';
import 'element-plus/dist/index.css';
import * as ElementPlusIconsVue from '@element-plus/icons-vue';
import App from './App.vue';
import router from './router';
import axios from 'axios';

const app = createApp(App);

for (const [key, component] of Object.entries(ElementPlusIconsVue)) {
  app.component(key, component);
}

axios.defaults.baseURL = '';
axios.interceptors.request.use(config => {
  // 商家端接口使用 business_token
  if (config.url && config.url.startsWith('/business')) {
    const businessToken = localStorage.getItem('business_token');
    if (businessToken) {
      config.headers.Authorization = `Bearer ${businessToken}`;
    }
  } else {
    const token = localStorage.getItem('token');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
  }
  return config;
});

axios.interceptors.response.use(
  response => response.data,
  error => {
    if (error.response?.status === 401) {
      const url = error.config?.url || '';
      if (url.startsWith('/business')) {
        localStorage.removeItem('business_token');
        router.push('/business-login');
      } else {
        localStorage.removeItem('token');
        router.push('/login');
      }
    }
    return Promise.reject(error);
  }
);

app.config.globalProperties.$axios = axios;

app.use(ElementPlus);
app.use(router);
app.mount('#app');
