<template>
  <div class="hot-management">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>热门推荐管理</span>
        </div>
      </template>
      
      <el-tabs v-model="activeTab" @tab-change="handleTabChange">
        <el-tab-pane label="热门景点" name="attractions" />
        <el-tab-pane label="热门酒店" name="hotels" />
        <el-tab-pane label="热门餐厅" name="restaurants" />
      </el-tabs>

      <div class="hot-list">
        <el-table :data="hotItems" v-loading="loading" stripe>
          <el-table-column label="排序" width="80">
            <template #default="{ row }">
              <span class="sort-num">{{ row.sort_num }}</span>
            </template>
          </el-table-column>
          <el-table-column label="封面" width="100">
            <template #default="{ row }">
              <el-image 
                :src="getImageUrl(row)" 
                fit="cover"
                style="width: 80px; height: 60px; border-radius: 4px;"
              >
                <template #error>
                  <div class="image-placeholder">暂无图片</div>
                </template>
              </el-image>
            </template>
          </el-table-column>
          <el-table-column prop="name" label="名称" min-width="150" />
          <el-table-column :label="typeLabels[activeTab]" min-width="100">
            <template #default="{ row }">
              <span v-if="activeTab === 'attractions'">{{ row.location }}</span>
              <span v-else-if="activeTab === 'hotels'">{{ row.star }}星</span>
              <span v-else>{{ row.cuisine }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="rating" label="评分" width="100">
            <template #default="{ row }">
              <el-rate :model-value="Number(row.rating) || 5" disabled text-color="#ff9900" />
            </template>
          </el-table-column>
          <el-table-column label="操作" width="150" fixed="right">
            <template #default="{ row }">
              <el-button link type="primary" @click="moveUp(row)" :disabled="row.sort_num === 1">上移</el-button>
              <el-button link type="primary" @click="moveDown(row)" :disabled="row.sort_num === hotItems.length">下移</el-button>
            </template>
          </el-table-column>
          <el-table-column label="操作" width="100" fixed="right">
            <template #default="{ row }">
              <el-button link type="danger" @click="removeHot(row)">移除</el-button>
            </template>
          </el-table-column>
        </el-table>
      </div>

      <div class="add-section">
        <el-divider>添加热门推荐</el-divider>
        <div class="search-bar">
          <el-input 
            v-model="searchKeyword" 
            :placeholder="'搜索' + typeLabels[activeTab] + '名称'"
            style="width: 300px"
            clearable
            @clear="searchItems"
            @keyup.enter="searchItems"
          />
          <el-button type="primary" @click="searchItems">搜索</el-button>
        </div>
        
        <el-table :data="searchResults" v-loading="searching" stripe max-height="300">
          <el-table-column label="封面" width="80">
            <template #default="{ row }">
              <el-image 
                :src="getImageUrl(row)" 
                fit="cover"
                style="width: 60px; height: 45px; border-radius: 4px;"
              >
                <template #error>
                  <div class="image-placeholder small">无</div>
                </template>
              </el-image>
            </template>
          </el-table-column>
          <el-table-column prop="name" label="名称" min-width="120" />
          <el-table-column :label="typeLabels[activeTab]" min-width="80">
            <template #default="{ row }">
              <span v-if="activeTab === 'attractions'">{{ row.location }}</span>
              <span v-else-if="activeTab === 'hotels'">{{ row.star }}星</span>
              <span v-else>{{ row.cuisine }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="rating" label="评分" width="80">
            <template #default="{ row }">
              <span>{{ Number(row.rating) || '-' }}</span>
            </template>
          </el-table-column>
          <el-table-column label="操作" width="100" fixed="right">
            <template #default="{ row }">
              <el-button 
                link 
                type="primary" 
                @click="addToHot(row)"
                :disabled="hotIds.includes(row.id)"
              >
                {{ hotIds.includes(row.id) ? '已添加' : '添加' }}
              </el-button>
            </template>
          </el-table-column>
        </el-table>
      </div>
    </el-card>
  </div>
</template>

<script>
import { ref, reactive, onMounted, computed } from 'vue';
import { ElMessage } from 'element-plus';

export default {
  name: 'HotManagement',
  setup() {
    const activeTab = ref('attractions');
    const loading = ref(false);
    const searching = ref(false);
    const hotItems = ref([]);
    const searchResults = ref([]);
    const searchKeyword = ref('');
    const imageBaseUrl = 'http://localhost:3000';

    const typeLabels = {
      attractions: '位置',
      hotels: '星级',
      restaurants: '菜系'
    };

    const typeApi = {
      attractions: '/attractions',
      hotels: '/hotels',
      restaurants: '/restaurants'
    };

    const hotIds = computed(() => hotItems.value.map(item => item.id));

    const getImageUrl = (row) => {
      if (row.cover) {
        return imageBaseUrl + row.cover;
      }
      const images = parseJson(row.images);
      if (images && images.length > 0) {
        return imageBaseUrl + images[0];
      }
      return '';
    };

    const parseJson = (str) => {
      if (!str) return [];
      if (Array.isArray(str)) return str;
      try { return JSON.parse(str); } catch (e) { return []; }
    };

    const loadHotItems = async () => {
      loading.value = true;
      try {
        const axios = window.axios || window.$axios;
        const res = await axios.get('/hot-items', { params: { type: activeTab.value } });
        if (res.code === 0) {
          hotItems.value = res.data.list || [];
        }
      } catch (error) {
        console.error('加载热门推荐失败:', error);
      } finally {
        loading.value = false;
      }
    };

    const searchItems = async () => {
      if (!searchKeyword.value.trim()) {
        searchResults.value = [];
        return;
      }
      searching.value = true;
      try {
        const axios = window.axios || window.$axios;
        const res = await axios.get(typeApi[activeTab.value], { 
          params: { keyword: searchKeyword.value, pageSize: 20 } 
        });
        if (res.code === 0) {
          searchResults.value = (res.data.list || []).filter(item => !hotIds.value.includes(item.id));
        }
      } catch (error) {
        console.error('搜索失败:', error);
      } finally {
        searching.value = false;
      }
    };

    const addToHot = async (row) => {
      try {
        const axios = window.axios || window.$axios;
        await axios.post('/hot-items', { 
          type: activeTab.value, 
          item_id: row.id,
          sort: hotItems.value.length + 1
        });
        ElMessage.success('添加成功');
        loadHotItems();
        searchItems();
      } catch (error) {
        ElMessage.error('添加失败');
      }
    };

    const removeHot = async (row) => {
      try {
        const axios = window.axios || window.$axios;
        await axios.delete('/hot-items', { data: { type: activeTab.value, item_id: row.id } });
        ElMessage.success('移除成功');
        loadHotItems();
      } catch (error) {
        ElMessage.error('移除失败');
      }
    };

    const moveUp = async (row) => {
      const index = hotItems.value.findIndex(item => item.id === row.id);
      if (index > 0) {
        const prev = hotItems.value[index - 1];
        await swapSort(row, prev);
      }
    };

    const moveDown = async (row) => {
      const index = hotItems.value.findIndex(item => item.id === row.id);
      if (index < hotItems.value.length - 1) {
        const next = hotItems.value[index + 1];
        await swapSort(row, next);
      }
    };

    const swapSort = async (row1, row2) => {
      try {
        const axios = window.axios || window.$axios;
        await axios.put('/hot-items/swap', {
          type: activeTab.value,
          id1: row1.id,
          sort1: row2.sort_num,
          id2: row2.id,
          sort2: row1.sort_num
        });
        loadHotItems();
      } catch (error) {
        ElMessage.error('排序失败');
      }
    };

    const handleTabChange = () => {
      searchKeyword.value = '';
      searchResults.value = [];
      loadHotItems();
    };

    onMounted(() => {
      loadHotItems();
    });

    return {
      activeTab,
      loading,
      searching,
      hotItems,
      searchResults,
      searchKeyword,
      typeLabels,
      hotIds,
      getImageUrl,
      searchItems,
      addToHot,
      removeHot,
      moveUp,
      moveDown,
      handleTabChange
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

.hot-list {
  margin-bottom: 20px;
}

.sort-num {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 24px;
  height: 24px;
  background: #409eff;
  color: #fff;
  border-radius: 50%;
  font-size: 12px;
}

.image-placeholder {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 80px;
  height: 60px;
  background: #f5f7fa;
  color: #999;
  font-size: 12px;
  border-radius: 4px;
}

.image-placeholder.small {
  width: 60px;
  height: 45px;
}

.add-section {
  margin-top: 20px;
}

.search-bar {
  display: flex;
  gap: 10px;
  margin-bottom: 15px;
}
</style>
