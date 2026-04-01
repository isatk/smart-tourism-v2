<template>
  <div class="restaurant-menu">
    <el-alert type="warning" :closable="false" style="margin-bottom: 16px">
      ⚠️ 菜单管理功能待后端API开发完成后即可使用，当前数据为模拟数据。
    </el-alert>
    <el-card>
      <template #header>
        <div class="card-header">
          <span>菜单管理</span>
          <el-button type="primary" @click="handleAddCategory">
            <el-icon><Plus /></el-icon>添加分类
          </el-button>
        </div>
      </template>

      <div class="filter-bar">
        <el-select v-model="filterRestaurant" placeholder="选择餐厅" style="width: 220px" clearable>
          <el-option v-for="item in restaurants" :key="item.id" :label="item.name" :value="item.id" />
        </el-select>
        <el-button type="primary" @click="loadData">搜索</el-button>
      </div>

      <el-table :data="tableData" v-loading="loading" stripe row-key="id" :tree-props="{ children: 'children', hasChildren: 'hasChildren' }">
        <el-table-column prop="name" label="名称" min-width="180">
          <template #default="{ row }">
            <span v-if="row.type === 'category'" style="font-weight: bold; color: #409EFF">{{ row.name }}</span>
            <span v-else>{{ row.name }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="type" label="类型" width="100">
          <template #default="{ row }">
            <el-tag :type="row.type === 'category' ? 'primary' : 'success'" size="small">
              {{ row.type === 'category' ? '分类' : '菜品' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="price" label="价格" width="120">
          <template #default="{ row }">
            <span v-if="row.price" style="color: #F56C6C; font-weight: bold">¥{{ row.price }}</span>
            <span v-else>-</span>
          </template>
        </el-table-column>
        <el-table-column prop="stock" label="库存" width="100">
          <template #default="{ row }">
            <span v-if="row.stock !== undefined" :style="{ color: row.stock < 10 ? '#F56C6C' : '#67C23A' }">{{ row.stock }}</span>
            <span v-else>-</span>
          </template>
        </el-table-column>
        <el-table-column prop="unit" label="单位" width="80">
          <template #default="{ row }">{{ row.unit || '-' }}</template>
        </el-table-column>
        <el-table-column prop="sort" label="排序" width="80">
          <template #default="{ row }">{{ row.sort || 0 }}</template>
        </el-table-column>
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="row.status === 'active' ? 'success' : 'info'">
              {{ row.status === 'active' ? '上架' : '下架' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="240" fixed="right">
          <template #default="{ row }">
            <template v-if="row.type === 'category'">
              <el-button link type="primary" @click="handleAddDish(row)">添加菜品</el-button>
              <el-button link type="primary" @click="handleEditCategory(row)">编辑</el-button>
              <el-button link type="danger" @click="handleDeleteCategory(row)">删除</el-button>
            </template>
            <template v-else>
              <el-button link type="primary" @click="handleEditDish(row)">编辑</el-button>
              <el-button link :type="row.status === 'active' ? 'warning' : 'success'" @click="handleToggle(row)">
                {{ row.status === 'active' ? '下架' : '上架' }}
              </el-button>
              <el-button link type="danger" @click="handleDeleteDish(row)">删除</el-button>
            </template>
          </template>
        </el-table-column>
      </el-table>
    </el-card>

    <el-dialog v-model="categoryDialogVisible" :title="isEditCategory ? '编辑分类' : '添加分类'" width="500px">
      <el-form :model="categoryForm" :rules="categoryRules" ref="categoryFormRef" label-width="100px">
        <el-form-item label="所属餐厅" prop="restaurantId">
          <el-select v-model="categoryForm.restaurantId" placeholder="选择餐厅" style="width: 100%">
            <el-option v-for="item in restaurants" :key="item.id" :label="item.name" :value="item.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="分类名称" prop="name">
          <el-input v-model="categoryForm.name" placeholder="如：招牌菜、主食、小吃、饮品" />
        </el-form-item>
        <el-form-item label="排序">
          <el-input-number v-model="categoryForm.sort" :min="0" style="width: 100%" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="categoryDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmitCategory">确定</el-button>
      </template>
    </el-dialog>

    <el-dialog v-model="dishDialogVisible" :title="isEditDish ? '编辑菜品' : '添加菜品'" width="600px">
      <el-form :model="dishForm" :rules="dishRules" ref="dishFormRef" label-width="100px">
        <el-form-item label="所属分类" prop="categoryId">
          <el-select v-model="dishForm.categoryId" placeholder="选择分类" style="width: 100%">
            <el-option v-for="item in categories" :key="item.id" :label="item.name" :value="item.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="菜品名称" prop="name">
          <el-input v-model="dishForm.name" placeholder="请输入菜品名称" />
        </el-form-item>
        <el-row :gutter="20">
          <el-col :span="12">
            <el-form-item label="价格" prop="price">
              <el-input-number v-model="dishForm.price" :min="0" :precision="2" style="width: 100%" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="库存">
              <el-input-number v-model="dishForm.stock" :min="0" style="width: 100%" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row :gutter="20">
          <el-col :span="12">
            <el-form-item label="单位">
              <el-input v-model="dishForm.unit" placeholder="如：份、例、杯" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="排序">
              <el-input-number v-model="dishForm.sort" :min="0" style="width: 100%" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-form-item label="简介">
          <el-input v-model="dishForm.description" type="textarea" :rows="2" placeholder="简短描述" />
        </el-form-item>
        <el-form-item label="状态">
          <el-radio-group v-model="dishForm.status">
            <el-radio value="active">上架</el-radio>
            <el-radio value="inactive">下架</el-radio>
          </el-radio-group>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dishDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmitDish">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script>
import { ref, reactive, computed, onMounted } from 'vue';
import { ElMessage, ElMessageBox } from 'element-plus';

export default {
  name: 'RestaurantMenu',
  setup() {
    const loading = ref(false);
    const submitting = ref(false);
    const categoryDialogVisible = ref(false);
    const dishDialogVisible = ref(false);
    const isEditCategory = ref(false);
    const isEditDish = ref(false);
    const categoryFormRef = ref(null);
    const dishFormRef = ref(null);
    const filterRestaurant = ref('');
    const currentPage = ref(1);
    const pageSize = ref(10);
    const total = ref(0);
    const currentCategory = ref(null);

    const categoryForm = reactive({ id: null, restaurantId: null, name: '', sort: 0 });
    const dishForm = reactive({ id: null, categoryId: null, name: '', price: 0, stock: 100, unit: '份', sort: 0, description: '', status: 'active' });

    const categoryRules = {
      restaurantId: [{ required: true, message: '请选择餐厅', trigger: 'change' }],
      name: [{ required: true, message: '请输入分类名称', trigger: 'blur' }]
    };
    const dishRules = {
      categoryId: [{ required: true, message: '请选择分类', trigger: 'change' }],
      name: [{ required: true, message: '请输入菜品名称', trigger: 'blur' }],
      price: [{ required: true, message: '请输入价格', trigger: 'blur' }]
    };

    const restaurants = ref([
      { id: 1, name: '全聚德烤鸭店' },
      { id: 2, name: '东来顺火锅' },
      { id: 3, name: '便宜坊烤鸭' }
    ]);

    const categories = ref([
      { id: 101, name: '招牌菜', restaurantId: 1 },
      { id: 102, name: '凉菜', restaurantId: 1 },
      { id: 103, name: '主食', restaurantId: 1 },
      { id: 104, name: '饮品', restaurantId: 1 }
    ]);

    const tableData = ref([
      { id: 101, name: '招牌菜', type: 'category', sort: 1, status: 'active', children: [
        { id: 1, type: 'dish', categoryId: 101, name: '北京烤鸭（整只）', price: 288, stock: 50, unit: '只', sort: 1, status: 'active', description: '招牌菜品' },
        { id: 2, type: 'dish', categoryId: 101, name: '北京烤鸭（半只）', price: 158, stock: 30, unit: '半只', sort: 2, status: 'active', description: '半只烤鸭' }
      ]},
      { id: 102, name: '凉菜', type: 'category', sort: 2, status: 'active', children: [
        { id: 3, type: 'dish', categoryId: 102, name: '老北京拌凉菜', price: 28, stock: 80, unit: '份', sort: 1, status: 'active', description: '' }
      ]},
      { id: 103, name: '主食', type: 'category', sort: 3, status: 'active', children: [
        { id: 4, type: 'dish', categoryId: 103, name: '炸酱面', price: 25, stock: 100, unit: '碗', sort: 1, status: 'active', description: '老北京炸酱面' }
      ]},
      { id: 104, name: '饮品', type: 'category', sort: 4, status: 'active', children: [
        { id: 5, type: 'dish', categoryId: 104, name: '酸梅汤', price: 12, stock: 200, unit: '杯', sort: 1, status: 'active', description: '' }
      ]}
    ]);

    const loadData = () => {
      loading.value = true;
      setTimeout(() => { loading.value = false; }, 300);
    };

    const handleAddCategory = () => {
      isEditCategory.value = false;
      Object.assign(categoryForm, { id: null, restaurantId: null, name: '', sort: 0 });
      categoryDialogVisible.value = true;
    };

    const handleEditCategory = (row) => {
      isEditCategory.value = true;
      Object.assign(categoryForm, { id: row.id, restaurantId: row.restaurantId || 1, name: row.name, sort: row.sort || 0 });
      categoryDialogVisible.value = true;
    };

    const handleSubmitCategory = async () => {
      const valid = await categoryFormRef.value.validate().catch(() => false);
      if (!valid) return;
      submitting.value = true;
      try {
        if (isEditCategory.value) { ElMessage.success('编辑成功'); }
        else { ElMessage.success('添加成功'); }
        categoryDialogVisible.value = false;
        loadData();
      } catch (error) {
        ElMessage.error(isEditCategory.value ? '编辑失败' : '添加失败');
      } finally {
        submitting.value = false;
      }
    };

    const handleDeleteCategory = async (row) => {
      try {
        await ElMessageBox.confirm('确定要删除该分类吗？分类下的菜品也会被删除', '警告', { type: 'warning' });
        tableData.value = tableData.value.filter(item => item.id !== row.id);
        ElMessage.success('删除成功');
      } catch (error) {
        if (error !== 'cancel') ElMessage.error('删除失败');
      }
    };

    const handleAddDish = (row) => {
      currentCategory.value = row;
      isEditDish.value = false;
      Object.assign(dishForm, { id: null, categoryId: row.id, name: '', price: 0, stock: 100, unit: '份', sort: 0, description: '', status: 'active' });
      dishDialogVisible.value = true;
    };

    const handleEditDish = (row) => {
      isEditDish.value = true;
      Object.assign(dishForm, { id: row.id, categoryId: row.categoryId, name: row.name, price: row.price, stock: row.stock, unit: row.unit, sort: row.sort || 0, description: row.description || '', status: row.status });
      dishDialogVisible.value = true;
    };

    const handleToggle = async (row) => {
      const action = row.status === 'active' ? '下架' : '上架';
      try {
        await ElMessageBox.confirm(`确定要${action}该菜品吗？`, '提示');
        row.status = row.status === 'active' ? 'inactive' : 'active';
        ElMessage.success(`${action}成功`);
      } catch (error) {
        if (error !== 'cancel') ElMessage.error(`${action}失败`);
      }
    };

    const handleDeleteDish = async (row) => {
      try {
        await ElMessageBox.confirm('确定要删除该菜品吗？', '警告', { type: 'warning' });
        for (const cat of tableData.value) {
          const idx = cat.children?.findIndex(d => d.id === row.id);
          if (idx !== -1) { cat.children.splice(idx, 1); break; }
        }
        ElMessage.success('删除成功');
      } catch (error) {
        if (error !== 'cancel') ElMessage.error('删除失败');
      }
    };

    const handleSubmitDish = async () => {
      const valid = await dishFormRef.value.validate().catch(() => false);
      if (!valid) return;
      submitting.value = true;
      try {
        ElMessage.success(isEditDish.value ? '编辑成功' : '添加成功');
        dishDialogVisible.value = false;
        loadData();
      } catch (error) {
        ElMessage.error(isEditDish.value ? '编辑失败' : '添加失败');
      } finally {
        submitting.value = false;
      }
    };

    onMounted(() => loadData());

    return {
      loading, submitting, categoryDialogVisible, dishDialogVisible, isEditCategory, isEditDish,
      categoryFormRef, dishFormRef, categoryForm, dishForm, categoryRules, dishRules,
      tableData, restaurants, categories, filterRestaurant, currentPage, pageSize, total,
      loadData, handleAddCategory, handleEditCategory, handleSubmitCategory, handleDeleteCategory,
      handleAddDish, handleEditDish, handleToggle, handleDeleteDish, handleSubmitDish
    };
  }
};
</script>

<style scoped>
.card-header { display: flex; justify-content: space-between; align-items: center; }
.filter-bar { margin-bottom: 20px; display: flex; gap: 10px; }
</style>
