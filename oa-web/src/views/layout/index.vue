<template>
  <el-container class="layout">
    <!-- ========== 左侧菜单 ========== -->
    <el-aside :width="isCollapse ? '64px' : '220px'" class="aside">
      <div class="logo">
        <span v-if="!isCollapse">OA 管理系统</span>
        <span v-else>OA</span>
      </div>

      <el-menu
          :default-active="route.path"
          router
          :collapse="isCollapse"
          background-color="#304156"
          text-color="#bfcbd9"
          active-text-color="#409eff"
      >
        <!-- 🔥 动态渲染菜单 -->
        <template v-for="menu in userStore.menus" :key="menu.id">
          <!-- 目录：有 children -->
          <el-sub-menu
              v-if="menu.children && menu.children.length > 0"
              :index="menu.path"
          >
            <template #title>
              <el-icon>
                <component :is="getIcon(menu.icon)" />
              </el-icon>
              <span>{{ menu.menuName }}</span>
            </template>
            <el-menu-item
                v-for="child in menu.children"
                :key="child.id"
                :index="child.path"
            >
              <el-icon>
                <component :is="getIcon(child.icon)" />
              </el-icon>
              <span>{{ child.menuName }}</span>
            </el-menu-item>
          </el-sub-menu>

          <!-- 菜单：无 children -->
          <el-menu-item v-else :index="menu.path">
            <el-icon>
              <component :is="getIcon(menu.icon)" />
            </el-icon>
            <span>{{ menu.menuName }}</span>
          </el-menu-item>
        </template>
      </el-menu>
    </el-aside>

    <!-- ========== 主内容区 ========== -->
    <el-container>
      <!-- 顶部导航 -->
      <el-header class="header">
        <div class="header-left">
          <el-icon class="fold-btn" @click="isCollapse = !isCollapse">
            <Expand v-if="isCollapse" />
            <Fold v-else />
          </el-icon>
          <span class="breadcrumb">{{ route.meta?.title || 'OA 管理系统' }}</span>
        </div>

        <div class="header-right">
          <el-dropdown @command="handleCommand">
            <span class="user-info">
              <el-avatar :size="32" :icon="UserFilled" />
              <span class="username">{{ userStore.nickname || userStore.username }}</span>
            </span>
            <template #dropdown>
              <el-dropdown-menu>
                <el-dropdown-item command="profile">个人中心</el-dropdown-item>
                <el-dropdown-item command="logout" divided>退出登录</el-dropdown-item>
              </el-dropdown-menu>
            </template>
          </el-dropdown>
        </div>
      </el-header>

      <!-- 主内容 -->
      <el-main class="main">
        <router-view />
      </el-main>
    </el-container>
  </el-container>
</template>

<script setup lang="ts">
import { ref, computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessageBox } from 'element-plus'
import { useUserStore } from '@/stores/user'
import { logout } from '@/api/auth'
import {
  HomeFilled,
  Setting,
  User,
  Avatar,
  OfficeBuilding,
  Document,
  UserFilled,
  Expand,
  Fold,
  // 🔥 添加备用图标，防止菜单图标找不到
  Menu as IconMenu,
  Folder,
  Files,
  Grid
} from '@element-plus/icons-vue'

const route = useRoute()
const router = useRouter()
const userStore = useUserStore()
const isCollapse = ref(false)

// ========== 图标映射 ==========
// 将字符串图标名转换为组件
function getIcon(iconName: string | undefined): any {
  if (!iconName) return Folder // 默认图标

  const iconMap: Record<string, any> = {
    'HomeFilled': HomeFilled,
    'Setting': Setting,
    'User': User,
    'Avatar': Avatar,
    'OfficeBuilding': OfficeBuilding,
    'Document': Document,
    'UserFilled': UserFilled,
    'Menu': IconMenu,
    'Folder': Folder,
    'Files': Files,
    'Grid': Grid
  }

  return iconMap[iconName] || Folder
}

// ========== 退出登录 ==========
async function handleCommand(command: string) {
  if (command === 'logout') {
    try {
      await ElMessageBox.confirm('确认退出登录？', '提示', { type: 'warning' })
      try {
        await logout()
      } finally {
        userStore.logout()
        router.push('/login')
      }
    } catch {
      // 用户取消
    }
  } else if (command === 'profile') {
    router.push('/profile')
  }
}
</script>

<style scoped>
.layout {
  height: 100vh;
}

/* ===== 左侧菜单 ===== */
.aside {
  background-color: #304156;
  overflow-y: auto;
  transition: width 0.3s;
}

.logo {
  height: 60px;
  line-height: 60px;
  text-align: center;
  color: #fff;
  font-size: 18px;
  font-weight: bold;
  background-color: #2b3a4a;
  white-space: nowrap;
  overflow: hidden;
}

.el-menu {
  border-right: none;
}

/* ===== 顶部导航 ===== */
.header {
  background: #fff;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 20px;
  border-bottom: 1px solid #e6e6e6;
  min-height: 60px;
}

.header-left {
  display: flex;
  align-items: center;
  gap: 16px;
}

.fold-btn {
  font-size: 20px;
  cursor: pointer;
  color: #606266;
}

.fold-btn:hover {
  color: #409eff;
}

.breadcrumb {
  font-size: 16px;
  font-weight: 500;
  color: #303133;
}

.header-right {
  display: flex;
  align-items: center;
}

.user-info {
  display: flex;
  align-items: center;
  cursor: pointer;
  padding: 4px 8px;
  border-radius: 4px;
}

.user-info:hover {
  background-color: #f0f2f5;
}

.username {
  margin-left: 8px;
  font-size: 14px;
  color: #303133;
}

/* ===== 主内容 ===== */
.main {
  background: #f0f2f5;
  padding: 20px;
  overflow-y: auto;
}

/* 菜单文字溢出省略 */
.el-menu-item span,
.el-sub-menu span {
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
</style>