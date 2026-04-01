<template>
  <div class="ai-chat" :class="{ 'is-expanded': isExpanded }">
    <!-- 悬浮按钮 -->
    <div v-if="!isExpanded" class="chat-trigger" @click="toggleChat">
      <el-badge :value="unreadCount" :hidden="unreadCount === 0" :max="99">
        <span class="chat-icon">💬</span>
      </el-badge>
    </div>

    <!-- 聊天窗口 -->
    <el-card v-if="isExpanded" class="chat-window">
      <template #header>
        <div class="chat-header">
          <div class="header-info">
            <span class="ai-avatar">🤖</span>
            <div class="header-text">
              <span class="ai-name">AI旅行助手</span>
              <span class="ai-status">
                <span class="status-dot"></span>
                在线
              </span>
            </div>
          </div>
          <div class="header-actions">
            <el-button text @click="toggleChat">
              <span>−</span>
            </el-button>
          </div>
        </div>
      </template>

      <!-- 消息列表 -->
      <div class="chat-messages" ref="messagesContainer">
        <div 
          v-for="(msg, index) in messages" 
          :key="index"
          class="message-item"
          :class="msg.role"
        >
          <div v-if="msg.role === 'ai'" class="message-avatar">🤖</div>
          <div class="message-content">
            <div class="message-bubble">
              <div v-if="msg.isLoading" class="typing-indicator">
                <span></span>
                <span></span>
                <span></span>
              </div>
              <div v-else v-html="renderMarkdown(msg.content)"></div>
            </div>
            <div v-if="msg.suggestions && msg.suggestions.length" class="message-suggestions">
              <span 
                v-for="sug in msg.suggestions" 
                :key="sug"
                class="suggestion-tag"
                @click="sendSuggestion(sug)"
              >
                {{ sug }}
              </span>
            </div>
            <div class="message-time">{{ msg.time }}</div>
          </div>
        </div>
      </div>

      <!-- 快捷问题 -->
      <div v-if="messages.length === 0" class="quick-questions">
        <div class="quick-title">试试这样问:</div>
        <div class="quick-list">
          <el-tag 
            v-for="q in quickQuestions" 
            :key="q"
            class="quick-tag"
            @click="sendSuggestion(q)"
          >
            {{ q }}
          </el-tag>
        </div>
      </div>

      <!-- 输入区域 -->
      <div class="chat-input">
        <el-input
          v-model="inputText"
          type="textarea"
          :rows="2"
          placeholder="输入您的问题..."
          resize="none"
          @keydown.enter.ctrl="sendMessage"
        />
        <div class="input-actions">
          <span class="input-hint">Ctrl+Enter 发送</span>
          <el-button 
            type="primary" 
            :disabled="!inputText.trim() || sending"
            @click="sendMessage"
          >
            {{ sending ? '发送中...' : '发送' }}
          </el-button>
        </div>
      </div>
    </el-card>
  </div>
</template>

<script setup>
import { ref, reactive, nextTick, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import axios from 'axios'

// Props
const props = defineProps({
  context: {
    type: Object,
    default: null
  }
})

// 状态
const isExpanded = ref(false)
const inputText = ref('')
const sending = ref(false)
const unreadCount = ref(0)
const messagesContainer = ref(null)
const messages = reactive([])

// 快捷问题
const quickQuestions = [
  '明天天气怎么样？',
  '景点门票多少钱？',
  '推荐好吃的餐厅',
  '怎么去最方便？',
  '需要预约吗？'
]

// 切换聊天窗口
const toggleChat = () => {
  isExpanded.value = !isExpanded.value
  if (isExpanded.value) {
    unreadCount.value = 0
    scrollToBottom()
  }
}

// 滚动到底部
const scrollToBottom = () => {
  nextTick(() => {
    if (messagesContainer.value) {
      messagesContainer.value.scrollTop = messagesContainer.value.scrollHeight
    }
  })
}

// 渲染Markdown(简化版)
const renderMarkdown = (text) => {
  if (!text) return ''
  return text
    .replace(/\*\*(.*?)\*\*/g, '<strong>$1</strong>')
    .replace(/\*(.*?)\*/g, '<em>$1</em>')
    .replace(/\n/g, '<br>')
}

// 发送消息
const sendMessage = async () => {
  if (!inputText.value.trim() || sending.value) return

  const userMessage = {
    role: 'user',
    content: inputText.value.trim(),
    time: new Date().toLocaleTimeString()
  }
  messages.push(userMessage)
  const query = inputText.value.trim()
  inputText.value = ''

  sending.value = true
  scrollToBottom()

  // 添加AI占位
  const aiMessage = {
    role: 'ai',
    content: '',
    isLoading: true,
    time: new Date().toLocaleTimeString(),
    suggestions: []
  }
  messages.push(aiMessage)

  try {
    const response = await axios.post('/api/ai/chat', {
      query,
      context: props.context
    })

    if (response.data.code === 0) {
      aiMessage.content = response.data.data.answer
      aiMessage.suggestions = response.data.data.suggestions || []
    } else {
      aiMessage.content = '抱歉，我暂时无法回答这个问题。请稍后再试或联系客服。'
    }
  } catch (error) {
    aiMessage.content = '网络异常，请检查网络连接后重试。'
  } finally {
    aiMessage.isLoading = false
    sending.value = false
    scrollToBottom()
  }
}

// 发送建议问题
const sendSuggestion = (suggestion) => {
  inputText.value = suggestion
  sendMessage()
}

// 组件挂载时显示欢迎消息
onMounted(() => {
  if (isExpanded.value && messages.length === 0) {
    messages.push({
      role: 'ai',
      content: '👋 您好！我是您的AI旅行助手。\n\n我可以帮您：\n- 解答景点、票务、交通等问题\n- 推荐美食和住宿\n- 提供旅行规划和建议\n\n**有什么可以帮您？**',
      time: new Date().toLocaleTimeString(),
      suggestions: [...quickQuestions]
    })
  }
})
</script>

<style scoped>
.ai-chat {
  position: fixed;
  bottom: 20px;
  right: 20px;
  z-index: 1000;
}

.chat-trigger {
  width: 60px;
  height: 60px;
  border-radius: 50%;
  background: linear-gradient(135deg, #409eff, #66b1ff);
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.4);
  transition: transform 0.3s;
}

.chat-trigger:hover {
  transform: scale(1.1);
}

.chat-icon {
  font-size: 28px;
}

.chat-window {
  width: 380px;
  height: 520px;
  display: flex;
  flex-direction: column;
}

.chat-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.header-info {
  display: flex;
  align-items: center;
  gap: 10px;
}

.ai-avatar {
  font-size: 28px;
}

.header-text {
  display: flex;
  flex-direction: column;
}

.ai-name {
  font-size: 14px;
  font-weight: bold;
}

.ai-status {
  display: flex;
  align-items: center;
  font-size: 12px;
  color: #67c23a;
}

.status-dot {
  width: 8px;
  height: 8px;
  background: #67c23a;
  border-radius: 50%;
  margin-right: 4px;
}

.chat-messages {
  flex: 1;
  overflow-y: auto;
  padding: 15px;
  background: #f5f7fa;
}

.message-item {
  display: flex;
  gap: 10px;
  margin-bottom: 15px;
}

.message-item.user {
  flex-direction: row-reverse;
}

.message-avatar {
  font-size: 24px;
}

.message-content {
  max-width: 75%;
}

.message-bubble {
  padding: 10px 14px;
  border-radius: 12px;
  font-size: 14px;
  line-height: 1.5;
}

.message-item.ai .message-bubble {
  background: #fff;
  border: 1px solid #e4e7ed;
}

.message-item.user .message-bubble {
  background: #409eff;
  color: #fff;
}

.message-suggestions {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
  margin-top: 8px;
}

.suggestion-tag {
  padding: 4px 10px;
  background: #f0f9eb;
  color: #67c23a;
  border-radius: 12px;
  font-size: 12px;
  cursor: pointer;
  border: 1px solid #c2e7b0;
}

.suggestion-tag:hover {
  background: #d4edda;
}

.message-time {
  font-size: 10px;
  color: #909399;
  margin-top: 4px;
}

.typing-indicator {
  display: flex;
  gap: 4px;
  padding: 4px 0;
}

.typing-indicator span {
  width: 8px;
  height: 8px;
  background: #909399;
  border-radius: 50%;
  animation: typing 1.4s infinite;
}

.typing-indicator span:nth-child(2) {
  animation-delay: 0.2s;
}

.typing-indicator span:nth-child(3) {
  animation-delay: 0.4s;
}

@keyframes typing {
  0%, 100% { transform: translateY(0); opacity: 0.4; }
  50% { transform: translateY(-4px); opacity: 1; }
}

.quick-questions {
  padding: 15px;
  background: #f5f7fa;
  border-top: 1px solid #e4e7ed;
}

.quick-title {
  font-size: 12px;
  color: #909399;
  margin-bottom: 10px;
}

.quick-list {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.quick-tag {
  cursor: pointer;
}

.chat-input {
  padding: 12px;
  border-top: 1px solid #e4e7ed;
}

.input-actions {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-top: 8px;
}

.input-hint {
  font-size: 12px;
  color: #909399;
}
</style>
