<template>
  <div>
    <el-container>
      <el-header></el-header>
      <el-main>
        <div v-if="messageList.length === 0" style="text-align: center; padding: 50px;">
          <el-empty description="未找到搜索结果"></el-empty>
        </div>

        <!-- 用户结果区域 -->
        <div v-if="userResults.length > 0" style="margin-bottom: 40px;">
          <h3 style="color: #909399; margin-bottom: 20px;">
            <i class="el-icon-user"></i> 用户 ({{ userResults.length }})
          </h3>
          <el-row :gutter="20">
            <el-col :span="12" v-for="(user, index) in userResults" :key="'user-' + index" style="margin-bottom: 15px;">
              <el-card shadow="hover" :body-style="{ padding: '15px' }">
                <div style="display: flex; align-items: center;">
                  <el-avatar :size="50" icon="el-icon-user-solid" style="margin-right: 15px;"></el-avatar>
                  <div style="flex: 1;">
                    <div style="font-weight: bold; font-size: 16px; margin-bottom: 5px;">
                      {{ user.displayName }}
                      <el-tag size="mini" :type="getUserRoleType(user)" style="margin-left: 10px;">
                        {{ getUserRoleText(user) }}
                      </el-tag>
                    </div>
                    <div style="color: #909399; font-size: 13px;">
                      <p style="margin: 3px 0;"><i class="el-icon-user"></i> 用户名：{{ user.userName }}</p>
                      <p style="margin: 3px 0;" v-if="user.email">
                        <i class="el-icon-message"></i> 邮箱：{{ user.email }}
                      </p>
                      <p style="margin: 3px 0;" v-if="user.userInfo.stuNo">
                        <i class="el-icon-tickets"></i> 学号：{{ user.userInfo.stuNo }}
                      </p>
                      <p style="margin: 3px 0;" v-if="user.userInfo.major">
                        <i class="el-icon-school"></i> 专业：{{ user.userInfo.major }}
                      </p>
                      <p style="margin: 3px 0;" v-if="user.userInfo.className">
                        <i class="el-icon-s-home"></i> 班级：{{ user.userInfo.className }}
                      </p>
                    </div>
                  </div>
                </div>
              </el-card>
            </el-col>
          </el-row>
        </div>

        <!-- 考试结果区域 -->
        <div v-if="examResults.length > 0" style="margin-bottom: 40px;">
          <h3 style="color: #67C23A; margin-bottom: 20px;">
            <i class="el-icon-tickets"></i> 考试 ({{ examResults.length }})
          </h3>
          <el-row :gutter="20">
            <el-col :span="24" v-for="(exam, index) in examResults" :key="'exam-' + index" style="margin-bottom: 15px;">
              <el-card shadow="hover">
                <div slot="header" class="clearfix">
                  <el-tag type="success" size="medium">考试</el-tag>
                  <span style="margin-left: 10px; font-weight: bold; font-size: 16px;">
                    {{ exam.examDescription }}
                  </span>
                </div>
                <div>
                  <p style="margin: 8px 0;">
                    <i class="el-icon-location-outline"></i>
                    <strong>考试地点：</strong>{{ exam.examLocation || '待定' }}
                  </p>
                  <p style="margin: 8px 0;">
                    <i class="el-icon-time"></i>
                    <strong>开始时间：</strong>{{ exam.examStartTime || '待定' }}
                  </p>
                  <p style="margin: 8px 0;">
                    <i class="el-icon-time"></i>
                    <strong>结束时间：</strong>{{ exam.examEndTime || '待定' }}
                  </p>
                  <div style="margin-top: 15px;">
                    <el-button type="primary" size="small" @click="goToExamRegistration(exam)">
                      <i class="el-icon-edit"></i> 前往报名
                    </el-button>
                    <el-button type="success" size="small" @click="goToExamDetail(exam)">
                      <i class="el-icon-view"></i> 查看详情
                    </el-button>
                  </div>
                </div>
              </el-card>
            </el-col>
          </el-row>
        </div>

        <!-- 消息结果区域 -->
        <div v-if="messageResults.length > 0">
          <h3 style="color: #409EFF; margin-bottom: 20px;">
            <i class="el-icon-bell"></i> 消息公告 ({{ messageResults.length }})
          </h3>
          <el-timeline reverse>
            <el-timeline-item
              v-for="(item, index) in messageResults"
              :key="'msg-' + index"
              :timestamp="item.subData"
              placement="top"
            >
              {{ item.subDate }}<br />
              <small>
                <el-tag effect="plain" :type="item.type">{{ item.label }}</el-tag>
              </small>
              <el-card>
                <h4>{{ item.title }}</h4>
                <h6>{{ item.text }}</h6>
                <p>备注：{{ item.note }}</p>
              </el-card>
            </el-timeline-item>
          </el-timeline>
        </div>
      </el-main>
      <el-footer>
        <el-backtop></el-backtop>
      </el-footer>
    </el-container>
  </div>
</template>

<script>
import axios from "axios";
import { mapState, mapActions } from "vuex";

export default {
  name: "homepagemessage",
  data() {
    return {
      messageList: [],
    };
  },
  computed: {
    // 分离不同类型的搜索结果
    userResults() {
      return this.messageList.filter(item => item.resultType === "user");
    },
    examResults() {
      return this.messageList.filter(item => item.resultType === "exam");
    },
    messageResults() {
      return this.messageList.filter(item => item.resultType === "message");
    }
  },
  created: function () {
    this.updateMessageList();
  },
  watch: {
    '$parent.messageList': {
      handler: function(newVal) {
        this.messageList = newVal || [];
      },
      deep: true,
      immediate: true
    }
  },
  mounted: function () {
    this.updateMessageList();
  },
  methods: {
    updateMessageList() {
      if (this.$parent && this.$parent.messageList) {
        this.messageList = this.$parent.messageList;
      }
    },
    
    getUserRoleType(user) {
      // 根据用户角色返回标签类型
      if (user.roles && user.roles.length > 0) {
        var role = user.roles[0].roleName;
        if (role === "ADMIN") return "danger";
        if (role === "MANAGER") return "warning";
        if (role === "USER") return "success";
      }
      return "info";
    },
    
    getUserRoleText(user) {
      // 根据用户角色返回文本
      if (user.roles && user.roles.length > 0) {
        var role = user.roles[0].roleName;
        if (role === "ADMIN") return "管理员";
        if (role === "MANAGER") return "教师";
        if (role === "USER") return "学生";
        if (role === "TEMP_USER") return "临时用户";
      }
      return "用户";
    },
    
    goToExamRegistration(exam) {
      this.$router.push({
        path: '/publicGetExam',
        query: { 
          examDetailId: exam.examDetailId,
          highlight: true
        }
      });
    },
    
    goToExamDetail(exam) {
      this.$router.push({
        path: '/publicGetExam',
        query: { 
          examDetailId: exam.examDetailId
        }
      });
    }
  },
};
</script>

<style scoped>
.el-card {
  transition: all 0.3s;
}

.el-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(0,0,0,0.15);
}

h3 {
  border-left: 4px solid;
  padding-left: 10px;
}
</style>