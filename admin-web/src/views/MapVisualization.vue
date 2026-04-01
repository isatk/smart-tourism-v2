<template>
  <div class="map-visualization">
    <!-- 地图容器 -->
    <div ref="mapContainer" class="map-container"></div>

    <!-- 景点标记 -->
    <div v-if="markers.length" class="markers-list">
      <el-card class="markers-card">
        <template #header>
          <span>📍 景点列表</span>
        </template>
        <div 
          v-for="(marker, idx) in markers" 
          :key="idx"
          class="marker-item"
          :class="{ active: activeMarker === idx }"
          @click="focusMarker(idx)"
        >
          <span class="marker-index">{{ idx + 1 }}</span>
          <div class="marker-info">
            <span class="marker-name">{{ marker.name }}</span>
            <span class="marker-address">{{ marker.address }}</span>
          </div>
          <span class="marker-action">→</span>
        </div>
      </el-card>
    </div>

    <!-- 路线信息 -->
    <div v-if="routeInfo" class="route-info">
      <el-card class="route-card">
        <template #header>
          <span>🛣️ 路线信息</span>
        </template>
        <el-descriptions :column="1" size="small" border>
          <el-descriptions-item label="起点">
            {{ routeInfo.start }}
          </el-descriptions-item>
          <el-descriptions-item label="终点">
            {{ routeInfo.end }}
          </el-descriptions-item>
          <el-descriptions-item label="总距离">
            {{ routeInfo.distance }}
          </el-descriptions-item>
          <el-descriptions-item label="预计时间">
            {{ routeInfo.duration }}
          </el-descriptions-item>
        </el-descriptions>
      </el-card>
    </div>

    <!-- 加载状态 -->
    <div v-if="loading" class="loading-overlay">
      <el-icon class="is-loading"><Loading /></el-icon>
      <span>地图加载中...</span>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted, watch } from 'vue'
import { Loading } from '@element-plus/icons-vue'

const props = defineProps({
  // 高德地图 Key
  amapKey: {
    type: String,
    default: ''
  },
  // 中心点 [lng, lat]
  center: {
    type: Array,
    default: () => [116.397128, 39.916527] // 北京
  },
  // 缩放级别
  zoom: {
    type: Number,
    default: 12
  },
  // 标记点
  markers: {
    type: Array,
    default: () => []
  },
  // 是否显示路线
  showRoute: {
    type: Boolean,
    default: true
  }
})

const emit = defineEmits(['marker-click', 'map-loaded'])

// DOM refs
const mapContainer = ref(null)
const activeMarker = ref(0)
const loading = ref(true)
const routeInfo = ref(null)

// 地图实例
let map = null
let markers = []
let polyline = null

// 初始化地图
const initMap = () => {
  if (!window.AMap) {
    // 加载高德地图SDK
    loadAMapScript().then(() => {
      createMap()
    })
  } else {
    createMap()
  }
}

// 加载高德地图SDK
const loadAMapScript = () => {
  return new Promise((resolve, reject) => {
    const script = document.createElement('script')
    script.src = `https://webapi.amap.com/maps?v=2.0&key=${props.amapKey}&callback=initAMap`
    script.async = true
    script.onload = resolve
    script.onerror = reject
    document.head.appendChild(script)
  })
}

// 创建地图
const createMap = () => {
  if (!mapContainer.value) return

  map = new window.AMap.Map(mapContainer.value, {
    zoom: props.zoom,
    center: props.center,
    viewMode: '3D'
  })

  // 地图加载完成
  map.on('complete', () => {
    loading.value = false
    emit('map-loaded')
    addMarkers()
  })
}

// 添加标记点
const addMarkers = () => {
  if (!map || !props.markers.length) return

  props.markers.forEach((marker, index) => {
    const amapMarker = new window.AMap.Marker({
      position: marker.location ? [marker.location.lng, marker.location.lat] : [116.397128, 39.916527],
      title: marker.name,
      content: `<div class="custom-marker">${index + 1}</div>`
    })

    // 点击事件
    amapMarker.on('click', () => {
      activeMarker.value = index
      emit('marker-click', marker, index)
    })

    map.add(amapMarker)
    markers.push(amapMarker)
  })

  // 调整视野
  if (markers.length > 1) {
    map.setFitView()
  }
}

// 绘制路线
const drawRoute = async (waypoints) => {
  if (!map || !props.showRoute || waypoints.length < 2) return

  try {
    const driving = new window.AMap.Driving({
      map,
      panel: null
    })

    const points = waypoints.map(p => ({
      keyword: p.name || p.address
    }))

    driving.search(points, (status, result) => {
      if (status === 'complete') {
        routeInfo.value = {
          start: waypoints[0].name,
          end: waypoints[waypoints.length - 1].name,
          distance: (result.routes[0].distance / 1000).toFixed(1) + 'km',
          duration: Math.round(result.routes[0].time / 60) + '分钟'
        }
      }
    })
  } catch (error) {
    console.error('路线规划失败:', error)
  }
}

// 聚焦标记点
const focusMarker = (index) => {
  activeMarker.value = index
  const marker = markers[index]
  if (marker && map) {
    map.setCenter(marker.getPosition())
    map.setZoom(15)
  }
}

// 清除所有标记
const clearMarkers = () => {
  if (map && markers.length) {
    map.remove(markers)
    markers = []
  }
}

// 监听 markers 变化
watch(() => props.markers, (newMarkers) => {
  clearMarkers()
  if (newMarkers.length) {
    addMarkers()
    if (props.showRoute && newMarkers.length >= 2) {
      drawRoute(newMarkers)
    }
  }
}, { deep: true })

onMounted(() => {
  initMap()
})

onUnmounted(() => {
  if (map) {
    map.destroy()
  }
})

// 暴露方法
defineExpose({
  focusMarker,
  clearMarkers,
  drawRoute
})
</script>

<style scoped>
.map-visualization {
  position: relative;
  width: 100%;
  height: 400px;
  border-radius: 8px;
  overflow: hidden;
}

.map-container {
  width: 100%;
  height: 100%;
}

.markers-list {
  position: absolute;
  top: 10px;
  right: 10px;
  z-index: 100;
  max-width: 250px;
  max-height: 350px;
  overflow-y: auto;
}

.markers-card {
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.1);
}

.marker-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 8px;
  cursor: pointer;
  border-bottom: 1px solid #ebeef5;
  transition: background 0.3s;
}

.marker-item:last-child {
  border-bottom: none;
}

.marker-item:hover,
.marker-item.active {
  background: #f5f7fa;
}

.marker-index {
  width: 24px;
  height: 24px;
  background: #409eff;
  color: #fff;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 12px;
  font-weight: bold;
}

.marker-info {
  flex: 1;
  display: flex;
  flex-direction: column;
}

.marker-name {
  font-size: 14px;
  font-weight: bold;
}

.marker-address {
  font-size: 12px;
  color: #909399;
}

.marker-action {
  color: #409eff;
}

.route-info {
  position: absolute;
  bottom: 10px;
  left: 10px;
  z-index: 100;
}

.route-card {
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.1);
}

.loading-overlay {
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(255, 255, 255, 0.9);
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 10px;
  z-index: 200;
}
</style>

<style>
/* 全局样式 - 高德地图自定义标记 */
.custom-marker {
  width: 28px;
  height: 28px;
  background: #409eff;
  color: #fff;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 14px;
  font-weight: bold;
  box-shadow: 0 2px 8px rgba(64, 158, 255, 0.5);
}
</style>
