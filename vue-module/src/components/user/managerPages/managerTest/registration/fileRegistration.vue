<template>
  <div>
    <el-table
      :data="
        fileList.slice((currentPage - 1) * pagesize, currentPage * pagesize)
      "
      style="width: 100%"
      v-loading="loading"
    >
      <el-table-column
        prop="examDescription"
        label="考试名称"
        align="center"
      ></el-table-column>
      <el-table-column
        prop="examLocation"
        label="考试地点"
        align="center"
      ></el-table-column>
      <el-table-column
        prop="examStartTime"
        label="开始时间"
        align="center"
        sortable
      ></el-table-column>
      <el-table-column
        prop="examEndTime"
        label="结束时间"
        align="center"
        sortable
      ></el-table-column>
      <el-table-column
        prop="note"
        label="状态"
        align="center"
      ></el-table-column>
      <el-table-column
        prop="registeredCount"
        label="报名人数"
        align="center"
        width="100"
      ></el-table-column>
      <el-table-column
        prop="scoredCount"
        label="已录入成绩"
        align="center"
        width="120"
      ></el-table-column>
      <el-table-column fixed="right" label="操作" align="center" width="250">
        <template slot-scope="scope">
          <el-button
            type="info"
            @click="getRegistrationUserList(scope.row)"
            size="small"
            >查看报名用户</el-button
          >
          <el-button
            type="primary"
            @click="goToScoreManagement(scope.row)"
            size="small"
            >录入成绩</el-button
          >
        </template>
      </el-table-column>
    </el-table>

    <el-dialog title="报名表" height="500" :visible.sync="userListDialog">
      <el-table :data="allReg">
        <el-table-column type="index"></el-table-column>
        <el-table-column prop="realName" label="学生姓名"></el-table-column>
        <el-table-column prop="major" label="学生专业"></el-table-column>
        <el-table-column prop="className" label="学生班级"></el-table-column>
        <el-table-column prop="stuNo" label="学生学号"></el-table-column>
        <el-table-column prop="email" label="联系方式"></el-table-column>
      </el-table>
    </el-dialog>
  </div>
</template>

<script>
import axios from "axios";
import { mapState, mapActions } from "vuex";
export default {
  inject: ["reload"],
  name: "fileRegistraion",
  data() {
    return {
      loading: false,
      //归档表
      fileList: [],
      //考试信息表
      examList: [],
      //初始页
      currentPage: 1,
      //每页的数据
      pagesize: 10,
      //数组总数
      pageTotal: 0,
      //全用户表
      allUser: [],
      //全报名表
      allReg: [],
      //显示用户报名表dialog
      userListDialog: false,
    };
  },
  computed: {
    ...mapState({
      print: (state) => state.print.all,
      userId: (state) => state.userId.all,
    }),
  },
  mounted: function () {
    this.getRegistrationList();
  },
  methods: {
    getRegistrationList: function () {
      var that = this;
      this.loading = true;
      // 获取所有考试信息，显示所有考试科目
      axios.all([
        // 获取所有考试信息
        axios({
          headers: { Authorization: this.print.Authorization },
          method: "get",
          url: "/api/examDetail?pageNum=0&pageSize=1000000",
        }),
        // 获取所有已发布的报名信息（用于匹配examEntryId）
        axios({
          headers: { Authorization: this.print.Authorization },
          method: "get",
          url: "/api/examEntry/all?pageNum=0&pageSize=1000000",
        }),
        // 获取归档报名表（用于获取已归档的考试信息）
        axios({
          headers: { Authorization: this.print.Authorization },
          method: "get",
          url: "/api/examEntry/record?pageNum=0&pageSize=1000000",
        }),
      ])
      .then(
        axios.spread(function (examResponse, entryResponse, recordResponse) {
          var allExams = examResponse.data.data || [];
          var allEntries = entryResponse.data.data || [];
          var archivedRecords = recordResponse.data.data || [];
          
          console.log("获取到的数据:", {
            exams: allExams.length,
            entries: allEntries.length,
            archived: archivedRecords.length
          });
          
          // 创建归档记录的映射，用于快速查找
          var archivedMap = {};
          archivedRecords.forEach(function(record) {
            if (record.examDetailId) {
              archivedMap[record.examDetailId] = record;
            }
          });
          
          // 创建报名信息的映射（只包含已发布的报名信息）
          var entryMap = {};
          allEntries.forEach(function(entry) {
            if (entry.examDetailId) {
              entryMap[entry.examDetailId] = entry;
            }
          });
          
          // 创建考试信息的映射，用于快速查找
          var examMap = {};
          allExams.forEach(function(exam) {
            if (exam.examDetailId) {
              examMap[exam.examDetailId] = exam;
            }
          });
          
          // 只显示已发布报名的考试（包括已归档和未归档的）
          var publishedExamDetailIds = new Set();
          
          // 添加所有已发布报名的考试（包括已归档的）
          allEntries.forEach(function(entry) {
            if (entry.examDetailId) {
              publishedExamDetailIds.add(entry.examDetailId);
            }
          });
          
          // 添加所有已归档的考试（即使没有在allEntries中，也可能已归档）
          archivedRecords.forEach(function(record) {
            if (record.examDetailId) {
              publishedExamDetailIds.add(record.examDetailId);
            }
          });
          
          console.log("已发布报名的考试数量:", publishedExamDetailIds.size);
          
          // 为所有已发布报名的考试创建列表项
          that.fileList = Array.from(publishedExamDetailIds).map(function(examDetailId) {
            var exam = examMap[examDetailId];
            var item = {
              examDetailId: examDetailId,
              examDescription: exam ? exam.examDescription : "未知考试（ID: " + examDetailId + "）",
              examLocation: exam ? exam.examLocation : "",
              examStartTime: exam ? exam.examStartTime : "",
              examEndTime: exam ? exam.examEndTime : "",
              examEntryId: null,
              note: "未发布报名",
              registeredCount: 0,
              scoredCount: 0
            };
            
            // 如果有归档记录，使用归档信息
            if (archivedMap[examDetailId]) {
              var archived = archivedMap[examDetailId];
              item.examEntryId = archived.examEntryId;
              item.note = archived.note || archived.state || "已归档";
            } else if (entryMap[examDetailId]) {
              // 如果有报名信息但未归档，使用报名信息
              var entry = entryMap[examDetailId];
              item.examEntryId = entry.examEntryId;
              item.note = entry.note || entry.state || "进行中";
            }
            
            return item;
          });
          
          // 按考试开始时间倒序排列，最新的在前
          that.fileList.sort(function(a, b) {
            if (a.examStartTime && b.examStartTime) {
              return b.examStartTime.localeCompare(a.examStartTime);
            }
            return 0;
          });
          
          that.examList = allExams;
          that.pageTotal = that.fileList.length;
          
          console.log("最终列表数量:", that.fileList.length);
          
          that.getExamInformation();
        })
      )
      .catch(function(err) {
        console.error("获取考试信息失败:", err);
        that.$message.error("获取考试信息失败: " + (err.response ? err.response.data.message : err.message));
        that.loading = false;
      });
    },

    getExamInformation: function () {
      var that = this;
      var promises = [];
      
      this.fileList.forEach((item) => {
        // 🔧 方案：优先使用 recordByExam（通过examEntryId），如果失败则直接统计成绩
        var countPromise;
        
        if (item.examEntryId) {
          // 尝试通过 examEntryId 获取报名人数
          countPromise = axios({
            headers: { Authorization: this.print.Authorization },
            method: "get",
            url: "/api/userExamEntry/recordByExam?examEntryId=" + item.examEntryId,
          }).then(
            function (response) {
              var registeredCount = (response.data.data || []).length;
              that.$set(item, "registeredCount", registeredCount);
              return registeredCount;
            }
          ).catch(function (err) {
            // 如果失败，暂时设为 -1（稍后从成绩推算）
            that.$set(item, "registeredCount", -1);
            return -1;
          });
          promises.push(countPromise);
        } else {
          // 如果没有 examEntryId，也设为 -1
          that.$set(item, "registeredCount", -1);
        }
        
        // 获取已录入成绩人数
        if (item.examDetailId) {
          var scorePromise = axios({
            headers: { Authorization: this.print.Authorization },
            method: "get",
            url: "/api/examScore/examDetail?examDetailId=" + item.examDetailId,
          }).then(
            function (scoreResponse) {
              var scores = scoreResponse.data.data || [];
              var scoredCount = scores.length;
              that.$set(item, "scoredCount", scoredCount);
              
              // 🎯 关键修复：如果报名人数获取失败（-1），用成绩人数代替
              if (item.registeredCount === -1) {
                that.$set(item, "registeredCount", scoredCount);
              }
              
              return scoredCount;
            }
          ).catch(function (err) {
            that.$set(item, "scoredCount", 0);
            // 如果成绩也获取失败，报名人数设为0
            if (item.registeredCount === -1) {
              that.$set(item, "registeredCount", 0);
            }
            return 0;
          });
          promises.push(scorePromise);
        }
      });
      
      // 等待所有请求完成
      if (promises.length > 0) {
        axios.all(promises).then(function() {
          that.loading = false;
        }).catch(function(err) {
          that.loading = false;
        });
      } else {
        that.loading = false;
      }
    },
    
    goToScoreManagement: function(row) {
      // 跳转到成绩管理页面，并自动选择该考试
      this.$router.push({
        name: "managerScore",
        query: {
          examDetailId: row.examDetailId
        }
      });
    },

    getRegistrationUserList: function (row) {
      var that = this;
      this.userList = [];
      
      // 获取用户列表
      var userRequest = axios({
        headers: { Authorization: this.print.Authorization },
        method: "get",
        url: "/api/users?pageNum=0&pageSize=1000000",
      }).catch(function(err) {
        return { data: { data: [] } };
      });
      
      // 获取报名用户列表
      var userEntryRequest;
      if (row.examEntryId) {
        userEntryRequest = axios({
          headers: { Authorization: this.print.Authorization },
          method: "get",
          url: "/api/userExamEntry/recordByExam?examEntryId=" + row.examEntryId,
        }).catch(function(err) {
          return axios({
            headers: { Authorization: that.print.Authorization },
            method: "get",
            url: "/api/userExamEntry/recordByExamDetail?examDetailId=" + row.examDetailId,
          }).catch(function(err2) {
            return { data: { data: [] } };
          });
        });
      } else {
        userEntryRequest = axios({
          headers: { Authorization: this.print.Authorization },
          method: "get",
          url: "/api/userExamEntry/recordByExamDetail?examDetailId=" + row.examDetailId,
        }).catch(function(err) {
          return { data: { data: [] } };
        });
      }
      
      // 🆕 同时获取该考试的成绩列表
      var scoreRequest = axios({
        headers: { Authorization: this.print.Authorization },
        method: "get",
        url: "/api/examScore/examDetail?examDetailId=" + row.examDetailId,
      }).catch(function(err) {
        return { data: { data: [] } };
      });
      
      axios.all([userRequest, userEntryRequest, scoreRequest])
        .then(
          axios.spread(function (userResponse, userEntryResponse, scoreResponse) {
            that.allUser = userResponse.data.data || [];
            var registeredUsers = userEntryResponse.data.data || [];
            var scoreList = scoreResponse.data.data || [];
            
            // 🎯 关键逻辑：如果没有报名学生，但有成绩，显示有成绩的学生
            if (registeredUsers.length === 0 && scoreList.length > 0) {
              console.log("没有报名记录，但有成绩，从成绩列表构建学生列表");
              
              // 从成绩列表中构建学生列表
              registeredUsers = scoreList.map(function(score) {
                return {
                  userId: score.userId,
                  examDetailId: row.examDetailId,
                  // 标记这是从成绩推断的
                  fromScore: true
                };
              });
            }
            
            that.allReg = registeredUsers;
            
            if (that.allReg.length === 0) {
              that.$message.warning("该考试暂无报名学生，也没有成绩记录");
              return;
            }
            
            that.userListDialog = true;
            
            // 显示学生信息
            that.allReg.forEach((item) => {
              for (var i = 0; i < that.allUser.length; i++) {
                if (item.userId == that.allUser[i].userId) {
                  that.$set(item, "email", that.allUser[i].email);
                  var _that = that;
                  axios({
                    headers: { Authorization: that.print.Authorization },
                    method: "get",
                    url: "/api/userInfo?username=" + that.allUser[i].userName,
                  }).then(function (response) {
                    if (response.data && response.data.data) {
                      _that.$set(item, "realName", response.data.data.realName);
                      _that.$set(item, "major", response.data.data.major);
                      _that.$set(item, "stuNo", response.data.data.stuNo);
                      _that.$set(item, "className", response.data.data.className);
                    }
                  }).catch(function(err) {
                    console.warn("获取用户信息失败:", that.allUser[i].userName);
                  });
                  i = that.allUser.length;
                }
              }
            });
          })
        )
        .catch(function(err) {
          that.$message.error("获取报名用户列表失败");
        });
    },
  },
};
</script>