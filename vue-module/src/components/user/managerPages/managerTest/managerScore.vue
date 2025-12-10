<template>
  <div>
    <!-- 操作按钮 -->
    <div style="margin-bottom: 15px;">
      <el-button type="primary" icon="el-icon-plus" @click="openAddScoreDialog">新增成绩信息</el-button>
      <el-button type="info" icon="el-icon-refresh" @click="getRegistrationList">刷新</el-button>
    </div>

    <el-table
      :data="
        fileList.slice((currentPage - 1) * pagesize, currentPage * pagesize)
      "
      style="width: 100%"
      :default-sort="{ prop: 'date', order: 'descending' }"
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
      <el-table-column fixed="right" label="操作" align="center" width="200">
        <template slot-scope="scope">
          <el-button @click="getScore(scope.row)" size="small" type="primary"
            >查看成绩</el-button
          >
          <el-button @click="openAddScoreDialogForExam(scope.row)" size="small" type="success"
            >新增成绩</el-button
          >
        </template>
      </el-table-column>
    </el-table>
    <el-pagination
      align="center"
      @current-change="handleCurrentChange"
      :current-page="currentPage"
      :page-size="pagesize"
      background
      layout="total, prev, pager, next, jumper"
      :total="pageTotal"
    >
    </el-pagination>

    <!-- 报名表dialog -->
    <el-dialog
      title="报名表"
      height="500"
      :visible.sync="userListDialog"
      v-loading=""
    >
      <el-button type="primary" size="mini" @click="beforeSetScore"
        >录入成绩</el-button
      >
      <el-popconfirm
        confirm-button-text="好的"
        cancel-button-text="不用了"
        icon="el-icon-info"
        icon-color="red"
        title="这将删除全部同名考试分数，你确定吗？"
        @onConfirm="deleteScore"
      >
        <el-button type="danger" size="mini" slot="reference"
          >删除全部成绩</el-button
        >
      </el-popconfirm>
      <el-button type="success" size="mini" @click="showLegendLine"
        >图例显示</el-button
      >
      <el-table :data="allReg">
        <el-table-column type="index"></el-table-column>
        <el-table-column prop="realName" label="学生姓名"></el-table-column>
        <el-table-column prop="examDescription" label="考试科目"></el-table-column>
        <el-table-column prop="major" label="学生专业"></el-table-column>
        <el-table-column prop="className" label="学生班级"></el-table-column>
        <el-table-column prop="stuNo" label="学生学号"></el-table-column>
        <el-table-column prop="examScore" label="成绩"></el-table-column>
        <el-table-column fixed="right" label="操作" align="center" width="150">
          <template slot-scope="scope">
            <el-button
              type="primary"
              icon="el-icon-refresh"
              @click="updateStuScore(scope.row, scope.$index)"
              size="mini"
              title="更新"
            ></el-button>
            <el-button
              type="danger"
              icon="el-icon-delete"
              @click="deleteStuScore(scope.row)"
              size="mini"
              title="删除"
            ></el-button>
          </template>
        </el-table-column>
      </el-table>
    </el-dialog>

    <!-- 录入分数dialog -->
    <el-dialog :title="title" :visible.sync="scoreDialog" append-to-body>
      <el-form :model="oneRegForm" ref="">
        <el-form-item label="考试id" hidden>
          <el-input v-model="oneRegForm.examDetailId"></el-input>
        </el-form-item>
        <el-form-item label="用户id" hidden>
          <el-input v-model="oneRegForm.userId"></el-input
        ></el-form-item>
        <el-form-item label="学生姓名"
          ><el-input v-model="oneRegForm.realName" readonly></el-input
        ></el-form-item>
        <el-form-item label="学生专业"
          ><el-input v-model="oneRegForm.major" readonly></el-input
        ></el-form-item>
        <el-form-item label="学生班级"
          ><el-input v-model="oneRegForm.className" readonly></el-input
        ></el-form-item>
        <el-form-item label="学生学号"
          ><el-input v-model="oneRegForm.stuNo" readonly></el-input
        ></el-form-item>
        <el-form-item label="考试分数">
          <el-input v-model.number="examScore"></el-input>
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button @click="scoreDialog = false">取 消</el-button>
        <el-button type="primary" @click="prev" v-if="num > 1"
          >上一个</el-button
        >
        <el-button type="primary" @click="next" v-if="num < allReg.length"
          >下一个</el-button
        >
        <el-button type="primary" @click="last" v-if="num == allReg.length"
          >完成</el-button
        >
      </div>
    </el-dialog>

    <!-- 新增成绩信息对话框 -->
    <el-dialog
      title="新增成绩信息"
      :visible.sync="addScoreDialogVisible"
      width="50%"
      center
    >
      <el-form ref="addScoreForm" :model="addScoreForm" label-width="120px">
        <el-form-item label="考试信息">
          <el-select v-model="addScoreForm.examDetailId" placeholder="请选择考试" style="width: 100%" filterable :loading="examListLoading" @change="onExamChange">
            <el-option
              v-for="item in examList"
              :key="item.examDetailId"
              :label="(item.examDescription || '未命名考试') + ' - ' + (item.examStartTime || '未设置时间')"
              :value="item.examDetailId">
            </el-option>
            <el-option v-if="examList.length === 0" disabled value="">暂无考试信息</el-option>
          </el-select>
          <el-button v-if="examList.length === 0" type="text" @click="getAllExamDetails" size="mini">刷新考试列表</el-button>
        </el-form-item>
        <el-form-item label="学生">
          <el-select v-model="addScoreForm.userId" placeholder="请先选择考试，然后选择学生" style="width: 100%" filterable :disabled="!addScoreForm.examDetailId" @change="onStudentChange" :loading="registeredStudents.length === 0 && addScoreForm.examDetailId">
            <el-option
              v-for="item in registeredStudents"
              :key="item.userId"
              :label="(item.realName || item.userName) + ' - ' + (item.stuNo || '')"
              :value="item.userId">
            </el-option>
            <el-option v-if="registeredStudents.length === 0 && addScoreForm.examDetailId" disabled value="">正在加载学生列表...</el-option>
            <el-option v-if="!addScoreForm.examDetailId" disabled value="">请先选择考试</el-option>
          </el-select>
        </el-form-item>
        <el-form-item label="学生姓名">
          <el-input v-model="addScoreForm.realName" readonly></el-input>
        </el-form-item>
        <el-form-item label="学号">
          <el-input v-model="addScoreForm.stuNo" readonly></el-input>
        </el-form-item>
        <el-form-item label="成绩">
          <el-input v-model="addScoreForm.examScore" placeholder="请输入成绩" type="number"></el-input>
        </el-form-item>
      </el-form>
      <span slot="footer" class="dialog-footer">
        <el-button @click="addScoreDialogVisible = false">取 消</el-button>
        <el-button type="primary" @click="saveNewScore">确 定</el-button>
      </span>
    </el-dialog>

    <!-- 更新分数dialog -->
    <el-dialog :title="title" :visible.sync="scoreDialogSecond" append-to-body>
      <el-form :model="oneRegForm" ref="">
        <el-form-item label="考试id" hidden>
          <el-input v-model="oneRegForm.examDetailId"></el-input>
        </el-form-item>
        <el-form-item label="用户id" hidden>
          <el-input v-model="oneRegForm.userId"></el-input
        ></el-form-item>
        <el-form-item label="学生姓名"
          ><el-input v-model="oneRegForm.realName" readonly></el-input
        ></el-form-item>
        <el-form-item label="学生专业"
          ><el-input v-model="oneRegForm.major" readonly></el-input
        ></el-form-item>
        <el-form-item label="学生班级"
          ><el-input v-model="oneRegForm.className" readonly></el-input
        ></el-form-item>
        <el-form-item label="学生学号"
          ><el-input v-model="oneRegForm.stuNo" readonly></el-input
        ></el-form-item>
        <el-form-item label="考试分数">
          <el-input v-model.number="examScore"></el-input>
        </el-form-item>
        <el-form-item label="考试分数id" hidden>
          <el-input v-model="examScoreId"></el-input>
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button @click="scoreDialogSecond = false">取 消</el-button>
        <el-button type="primary" @click="updateScore">更新</el-button>
      </div>
    </el-dialog>

    <!-- 图例dialog -->
    <el-dialog
      :visible.sync="legendDataDialog"
      :before-close="dialogClose"
      width="640px"
    >
      <v-chart :options="legendBar" autoresize theme="light"></v-chart>
    </el-dialog>
  </div>
</template>

<script>
import axios from "axios";
import { mapState, mapActions } from "vuex";
export default {
  inject: ["reload"],
  name: "managerScore",
  data() {
    return {
      loading: false,
      //归档表
      fileList: [],
      //考试信息表
      examList: [],
      //考试列表加载状态
      examListLoading: false,
      //分数表
      scoreList: [],
      //初始页
      currentPage: 1,
      //每页的数据
      pagesize: 10,
      //数组总数
      pageTotal: 100000,
      //全用户表
      allUser: [],
      //全报名表
      allReg: [],
      //显示用户报名表dialog
      userListDialog: false,
      //第一个分数dialog 录入用
      scoreDialog: false,
      //第二个分数dialog 更新用
      scoreDialogSecond: false,

      examDetailId: "",
      //分数录入表
      oneRegForm: {
        examDetailId: "",
        userId: "",
        realName: "",
        major: "",
        className: "",
        stuNo: "",
      },
      //第x名学生的表单
      num: 1,
      //表单标题
      title: "",
      //分数 录入和更新
      examScore: "",
      //更新需要ID
      examScoreId: "",
      //图例dialog
      legendDataDialog: false,
      //柱状图
      legendBar: {},

      //新增成绩对话框
      addScoreDialogVisible: false,
      //新增成绩表单
      addScoreForm: {
        examDetailId: "",
        userId: "",
        realName: "",
        stuNo: "",
        examScore: "",
      },
      //已报名学生列表（根据选择的考试动态加载）
      registeredStudents: [],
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
    this.getAllUsers();
    this.getAllExamDetails();
    
    // 如果URL中有examDetailId参数，自动打开新增成绩对话框并选择该考试
    var that = this;
    setTimeout(function() {
      if (that.$route && that.$route.query && that.$route.query.examDetailId) {
        var examDetailId = that.$route.query.examDetailId;
        // 查找对应的考试
        var exam = that.fileList.find(function(e) {
          return e.examDetailId === examDetailId;
        });
        if (exam) {
          that.openAddScoreDialogForExam(exam);
        }
      }
    }, 1000);
  },
  methods: {
    getAllUsers: function () {
      var that = this;
      axios({
        headers: { Authorization: this.print.Authorization },
        method: "get",
        url: "/api/users?pageNum=0&pageSize=1000000",
      }).then(
        function (response) {
          that.allUser = response.data.data;
          // 获取每个用户的详细信息
          that.allUser.forEach(function(user, index) {
            axios({
              headers: { Authorization: that.print.Authorization },
              method: "get",
              url: "/api/userInfo?username=" + user.userName,
            }).then(
              function (infoResponse) {
                if (infoResponse.data && infoResponse.data.data) {
                  that.$set(that.allUser[index], "userInfo", infoResponse.data.data);
                }
              },
              function (err) {
                // 用户可能没有详细信息，忽略错误
              }
            );
          });
        },
        function (err) {
          that.$message.error("获取用户列表失败");
        }
      );
    },

    getAllExamDetails: function () {
      var that = this;
      that.examListLoading = true;
      // 获取所有考试详情（显示所有考试科目）
      axios({
        headers: { Authorization: that.print.Authorization },
        method: "get",
        url: "/api/examDetail?pageNum=0&pageSize=1000000",
      }).then(
        function (examResponse) {
          that.examList = examResponse.data.data || [];
          that.examListLoading = false;
          if (that.examList.length === 0) {
            that.$message.warning("暂无考试信息，请先在考试信息管理中创建考试信息");
          }
        },
        function (err) {
          that.$message.error("获取考试列表失败");
          that.examListLoading = false;
        }
      );
    },

    openAddScoreDialog: function () {
      this.addScoreForm = {
        examDetailId: "",
        userId: "",
        realName: "",
        stuNo: "",
        examScore: "",
      };
      // 确保考试列表已加载
      if (!this.examList || this.examList.length === 0) {
        this.getAllExamDetails();
      }
      this.registeredStudents = [];
      this.addScoreDialogVisible = true;
    },
    
    openAddScoreDialogForExam: function (row) {
      this.addScoreForm = {
        examDetailId: row.examDetailId,
        userId: "",
        realName: "",
        stuNo: "",
        examScore: "",
      };
      // 自动加载该考试的已报名学生列表
      this.onExamChange(row.examDetailId);
      this.addScoreDialogVisible = true;
    },

    onExamChange: function (examDetailId) {
      var that = this;
      // 清空之前选择的学生
      this.addScoreForm.userId = "";
      this.addScoreForm.realName = "";
      this.addScoreForm.stuNo = "";
      this.registeredStudents = [];
      
      if (!examDetailId) {
        return;
      }
      
      // 尝试获取该考试已报名的学生列表（如果有的话，优先显示已报名的学生）
      axios({
        headers: { Authorization: this.print.Authorization },
        method: "get",
        url: "/api/userExamEntry/recordByExamDetail?examDetailId=" + examDetailId,
      }).then(
        function (response) {
          var registeredRecords = response.data.data || [];
          
          // 如果该考试有已报名的学生，优先显示已报名的学生
          if (registeredRecords.length > 0) {
            var userIds = registeredRecords.map(function(record) {
              return record.userId;
            });
            
            // 从allUser中查找已报名的学生，并获取详细信息
            var promises = [];
            
            userIds.forEach(function(userId) {
              var user = that.allUser.find(function(u) { return u.userId === userId; });
              if (user) {
                var studentInfo = {
                  userId: userId,
                  userName: user.userName,
                  realName: user.fullName || user.userName,
                  stuNo: ""
                };
                
                // 获取用户详细信息
                var promise = axios({
                  headers: { Authorization: that.print.Authorization },
                  method: "get",
                  url: "/api/userInfo?username=" + user.userName,
                }).then(
                  function (infoResponse) {
                    if (infoResponse.data && infoResponse.data.data) {
                      studentInfo.realName = infoResponse.data.data.realName || studentInfo.realName;
                      studentInfo.stuNo = infoResponse.data.data.stuNo || "";
                    }
                    return studentInfo;
                  },
                  function (err) {
                    // 如果获取失败，返回基本信息
                    return studentInfo;
                  }
                );
                promises.push(promise);
              }
            });
            
            // 等待所有用户信息获取完成
            axios.all(promises).then(function(results) {
              that.registeredStudents = results;
            });
          } else {
            // 如果该考试没有已报名的学生，显示所有学生（允许为未发布报名的考试录入成绩）
            that.loadAllStudents();
          }
        },
        function (err) {
          // 如果获取失败，显示所有学生（允许为未发布报名的考试录入成绩）
          that.loadAllStudents();
        }
      );
    },
    
    loadAllStudents: function() {
      var that = this;
      // 加载所有学生
      if (that.allUser.length === 0) {
        that.getAllUsers();
        // 等待用户列表加载完成
        setTimeout(function() {
          that.loadAllStudentsData();
        }, 500);
      } else {
        that.loadAllStudentsData();
      }
    },
    
    loadAllStudentsData: function() {
      var that = this;
      // 从allUser中获取所有学生信息
      that.registeredStudents = [];
      var promises = [];
      
      that.allUser.forEach(function(user) {
        var studentInfo = {
          userId: user.userId,
          userName: user.userName,
          realName: user.fullName || user.userName,
          stuNo: ""
        };
        
        // 获取用户详细信息
        var promise = axios({
          headers: { Authorization: that.print.Authorization },
          method: "get",
          url: "/api/userInfo?username=" + user.userName,
        }).then(
          function (infoResponse) {
            if (infoResponse.data && infoResponse.data.data) {
              studentInfo.realName = infoResponse.data.data.realName || studentInfo.realName;
              studentInfo.stuNo = infoResponse.data.data.stuNo || "";
            }
            return studentInfo;
          },
          function (err) {
            // 如果获取失败，返回基本信息
            return studentInfo;
          }
        );
        promises.push(promise);
      });
      
      // 等待所有用户信息获取完成
      axios.all(promises).then(function(results) {
        that.registeredStudents = results;
      });
    },
    

    onStudentChange: function (userId) {
      var that = this;
      var selectedStudent = this.registeredStudents.find(function(s) { return s.userId === userId; });
      if (selectedStudent) {
        this.addScoreForm.realName = selectedStudent.realName || "";
        this.addScoreForm.stuNo = selectedStudent.stuNo || "";
      }
    },

    saveNewScore: function () {
      var that = this;
      // 验证必填字段
      if (!this.addScoreForm.examDetailId) {
        this.$message.warning("请选择考试");
        return;
      }
      if (!this.addScoreForm.userId) {
        this.$message.warning("请选择学生");
        return;
      }
      if (!this.addScoreForm.stuNo) {
        this.$message.warning("学生学号不能为空，请先完善学生个人信息");
        return;
      }
      if (!this.addScoreForm.examScore) {
        this.$message.warning("请输入成绩");
        return;
      }
      

      axios({
        headers: {
          Authorization: this.print.Authorization,
          "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8",
        },
        method: "post",
        url: "/api/examScore",
        params: {
          examDetailId: this.addScoreForm.examDetailId,
          userId: this.addScoreForm.userId,
          stuNo: this.addScoreForm.stuNo,
          examScore: this.addScoreForm.examScore,
        },
      }).then(
        function (response) {
          that.$message({
            message: "新增成绩成功",
            type: "success",
          });
          that.addScoreDialogVisible = false;
          // 刷新列表
          that.getRegistrationList();
          // 如果当前正在查看成绩，也刷新成绩列表
          if (that.userListDialog && that.examDetailId) {
            // 重新获取成绩列表
            axios({
              headers: { Authorization: that.print.Authorization },
              method: "get",
              url: "/api/examScore/examDetail?examDetailId=" + that.examDetailId,
            }).then(
              function (scoreResponse) {
                that.scoreList = scoreResponse.data.data;
                // 更新 allReg 中的成绩信息
                if (that.scoreList != null) {
                  that.allReg.forEach((item) => {
                    for (var i = 0; i < that.scoreList.length; i++) {
                      if (item.userId == that.scoreList[i].userId) {
                        that.$set(item, "examScore", that.scoreList[i].examScore);
                        that.$set(item, "examScoreId", that.scoreList[i].examScoreId);
                        break;
                      }
                    }
                  });
                }
              },
              function (err) {
                console.warn("刷新成绩列表失败");
              }
            );
          }
        },
        function (err) {
          var errorMsg = "新增成绩失败";
          if (err.response && err.response.data && err.response.data.message) {
            errorMsg = err.response.data.message;
          } else if (err.response && err.response.data && err.response.data.data && err.response.data.data.message) {
            errorMsg = err.response.data.data.message;
          }
          that.$message.error(errorMsg);
        }
      );
    },

    getRegistrationList: function () {
      var that = this;
      this.loading = true;
      // 直接获取所有考试信息，确保所有科目都显示
      axios({
        headers: { Authorization: this.print.Authorization },
        method: "get",
        url: "/api/examDetail?pageNum=0&pageSize=1000000",
      }).then(
        function (examResponse) {
          that.fileList = examResponse.data.data || [];
          that.examList = examResponse.data.data || [];
          that.pageTotal = that.fileList.length;
          that.loading = false;
        },
        function (err) {
          that.$message.error("获取考试列表失败");
          that.loading = false;
        }
      );
    },


    handleCurrentChange: function (currentPage) {
      this.currentPage = currentPage;
    },

    getScore: function (row) {
      // 取消限制：允许所有考试查看成绩，不限于"考试报名完成"状态
      var that = this;
      // 检查必要字段
      if (!row.examDetailId) {
        that.$message.error("考试信息不完整，无法查看成绩");
        return;
      }
      
      this.examDetailId = row.examDetailId;
      this.userList = [];
      
      // 如果 row 中没有 examEntryId，尝试通过 examDetailId 获取
      var examEntryId = row.examEntryId;
      if (!examEntryId && row.examDetailId) {
        // 先尝试从 examEntry 获取
        axios({
          headers: { Authorization: this.print.Authorization },
          method: "get",
          url: "/api/examEntry/examDetail?examDetailId=" + row.examDetailId,
        }).then(
          function (entryResponse) {
            if (entryResponse.data && entryResponse.data.data) {
              examEntryId = entryResponse.data.data.examEntryId;
              that.loadScoreData(row.examDetailId, examEntryId);
            } else {
              // 如果没有 examEntry，仍然可以查看成绩（通过 examDetailId）
              that.loadScoreData(row.examDetailId, null);
            }
          },
          function (err) {
            // 即使没有 examEntry，也可以查看成绩
            that.loadScoreData(row.examDetailId, null);
          }
        );
      } else {
        that.loadScoreData(row.examDetailId, examEntryId);
      }
    },

    loadScoreData: function (examDetailId, examEntryId) {
      var that = this;
      
      // 使用 Promise.allSettled 或者为每个请求添加错误处理，确保即使部分请求失败也能继续
      var userRequest = axios({
        headers: { Authorization: this.print.Authorization },
        method: "get",
        url: "/api/users?pageNum=0&pageSize=1000000",
      }).catch(function(err) {
        console.warn("获取用户列表失败:", err);
        return { data: { data: [] } };
      });
      
      var scoreRequest = axios({
        headers: { Authorization: this.print.Authorization },
        method: "get",
        url: "/api/examScore/examDetail?examDetailId=" + examDetailId,
      }).catch(function(err) {
        console.warn("获取成绩列表失败:", err);
        return { data: { data: null } }; // 返回null表示没有成绩
      });
      
      var examDetailRequest = axios({
        headers: { Authorization: this.print.Authorization },
        method: "get",
        url: "/api/examDetail?examDetailId=" + examDetailId + "&pageNum=0&pageSize=1",
      }).catch(function(err) {
        console.warn("获取考试详情失败:", err);
        return { data: { data: [] } };
      });
      
      // 获取报名用户列表
      var userEntryRequest;
      if (examEntryId) {
        userEntryRequest = axios({
          headers: { Authorization: this.print.Authorization },
          method: "get",
          url: "/api/userExamEntry/recordByExam?examEntryId=" + examEntryId,
        }).catch(function(err) {
          console.warn("获取报名用户列表失败:", err);
          return { data: { data: [] } };
        });
      } else {
        // 如果没有 examEntryId，尝试通过 examDetailId 获取报名学生列表
        userEntryRequest = axios({
          headers: { Authorization: this.print.Authorization },
          method: "get",
          url: "/api/userExamEntry/recordByExamDetail?examDetailId=" + examDetailId,
        }).catch(function(err) {
          console.warn("获取报名学生列表失败:", err);
          return { data: { data: [] } };
        });
      }
      
      axios.all([userRequest, userEntryRequest, scoreRequest, examDetailRequest]).then(
        axios.spread(function (
          userResponse,
          userEntryReponse,
          scoreResponse,
          examDetailResponse
        ) {
          that.allUser = userResponse.data.data || [];
          that.allReg = (userEntryReponse.data.data || []);
          // 处理成绩数据，如果返回null则设为空数组
          that.scoreList = (scoreResponse.data.data === null || scoreResponse.data.data === undefined) ? [] : (scoreResponse.data.data || []);
          
          // 获取考试科目信息
          var examDescription = "";
          if (examDetailResponse.data && examDetailResponse.data.data && examDetailResponse.data.data.length > 0) {
            examDescription = examDetailResponse.data.data[0].examDescription;
          }
          that.userListDialog = true;
          
          // 如果没有报名用户，但有条成绩，显示所有有成绩的用户
          if (that.allReg.length === 0 && that.scoreList.length > 0) {
            // 从成绩列表中获取用户ID，然后获取用户信息
            var userIds = that.scoreList.map(function(score) { return score.userId; });
            that.allReg = userIds.map(function(userId) {
              var user = that.allUser.find(function(u) { return u.userId === userId; });
              if (user) {
                return {
                  userId: userId,
                  examDescription: examDescription,
                  examScore: that.scoreList.find(function(s) { return s.userId === userId; }).examScore,
                  examScoreId: that.scoreList.find(function(s) { return s.userId === userId; }).examScoreId
                };
              }
              return null;
            }).filter(function(item) { return item !== null; });
            
            // 获取每个用户的详细信息
            that.allReg.forEach(function(item) {
              var user = that.allUser.find(function(u) { return u.userId === item.userId; });
              if (user) {
                axios({
                  headers: { Authorization: that.print.Authorization },
                  method: "get",
                  url: "/api/userInfo?username=" + user.userName,
                }).then(function (response) {
                  if (response.data && response.data.data) {
                    that.$set(item, "realName", response.data.data.realName);
                    that.$set(item, "major", response.data.data.major);
                    that.$set(item, "stuNo", response.data.data.stuNo);
                    that.$set(item, "className", response.data.data.className);
                  }
                });
              }
            });
          } else {
            //显示报名人姓名和考试科目
            that.allReg.forEach((item) => {
              // 为每个学生添加考试科目信息
              that.$set(item, "examDescription", examDescription);
              for (var i = 0; i < that.allUser.length; i++) {
                if (item.userId == that.allUser[i].userId) {
                  var _that = that;
                  axios({
                    headers: { Authorization: that.print.Authorization },
                    method: "get",
                    url: "/api/userInfo?username=" + that.allUser[i].userName,
                  }).then(function (response) {
                    _that.$set(item, "realName", response.data.data.realName);
                    _that.$set(item, "major", response.data.data.major);
                    _that.$set(item, "stuNo", response.data.data.stuNo);
                    _that.$set(
                      item,
                      "className",
                      response.data.data.className
                    );
                  });
                  i = that.allUser.length;
                }
              }

              if (that.scoreList != null) {
                for (var i = 0; i < that.scoreList.length; i++) {
                  if (item.userId == that.scoreList[i].userId) {
                    that.$set(item, "examScore", that.scoreList[i].examScore);
                    that.$set(
                      item,
                      "examScoreId",
                      that.scoreList[i].examScoreId
                    );
                    i = that.scoreList.length;
                  }
                }
              }
            });
          }
        }),
        function (err) {
          console.error("获取成绩数据失败:", err);
          // 即使部分请求失败，也尝试显示已有数据
          that.allUser = that.allUser || [];
          that.allReg = that.allReg || [];
          that.scoreList = that.scoreList || [];
          
          // 如果至少获取到了部分数据，显示对话框
          if (that.allUser.length > 0 || that.allReg.length > 0 || that.scoreList.length > 0) {
            that.userListDialog = true;
            that.$message.warning("部分数据加载失败，但已显示可用数据");
          } else {
            // 如果完全没有数据，显示错误信息
            var errorMsg = "获取成绩数据失败";
            if (err && err.response && err.response.data && err.response.data.message) {
              errorMsg = err.response.data.message;
            }
            that.$message.error(errorMsg + "，请检查网络连接或稍后重试");
          }
        }
      );
    },

    beforeSetScore: function () {
      //判断是否有成绩，从没有成绩的开始录入，默认为1
      this.oneRegForm = {
        examDetailId: "",
        userId: "",
        realName: "",
        major: "",
        className: "",
        stuNo: "",
      };
      this.examScore = "";
      var that = this;
      this.allReg.forEach(function (item, index) {
        if (typeof item.examScore == "undefined") {
          console.log(index);
          that.num = index + 1;
          return false;
        }
      });
      console.log(typeof this.allReg[this.num - 1].examScore);
      if (this.num == this.allReg.length) {
        if (typeof this.allReg[this.num - 1].examScore == "undefined") {
          this.scoreDialog = true;
          this.getFormData(this.num);
        } else
          this.$message({
            message: "分数已经录入完毕",
            type: "warning",
          });
      } else {
        this.scoreDialog = true;
        this.getFormData(this.num);
      }
    },

    prev: function () {
      //页面上一页 -》 显示
      this.num--;
      this.getFormData(this.num);
    },
    next: function () {
      //录入 -》 清空 -》 页面下一页 -》 显示新一页
      this.setScore();
      this.oneRegForm = {
        examDetailId: "",
        userId: "",
        realName: "",
        major: "",
        className: "",
        stuNo: "",
      };
      this.examScore = "";
      this.num++;
      this.getFormData(this.num);
    },
    last: function () {
      //录入 -》 刷新
      this.setScore();
      this.reload();
    },

    getFormData: function (num) {
      this.title =
        "共" + this.allReg.length + "名学生，这是第" + num + "个学生";
      this.oneRegForm.examDetailId = this.examDetailId;
      this.oneRegForm.userId = this.allReg[num - 1].userId;
      this.oneRegForm.realName = this.allReg[num - 1].realName;
      this.oneRegForm.major = this.allReg[num - 1].major;
      this.oneRegForm.className = this.allReg[num - 1].className;
      this.oneRegForm.stuNo = this.allReg[num - 1].stuNo;
    },

    setScore() {
      var that = this;
      if (this.examScore != "")
        axios({
          headers: {
            Authorization: this.print.Authorization,
            "content-type": "application/x-www-form-urlencoded",
          },
          method: "post",
          url: "/api/examScore",
          params: {
            examDetailId: this.oneRegForm.examDetailId,
            examScore: this.examScore,
            userId: this.oneRegForm.userId,
            stuNo: this.oneRegForm.stuNo,
          },
        }).then(
          function (response) {
            //不干任何事
            console.log(response.data.data);
          },
          function (err) {
            that.$message.error("录入学生成绩失败");
            //返回上一页
            that.prev();
          }
        );
    },

    deleteScore: function () {
      var that = this;
      axios({
        headers: { Authorization: this.print.Authorization },
        method: "delete",
        url: "/api/examScore/examDetail?examDetailId=" + this.examDetailId,
      }).then(
        function (response) {
          that.$message({
            message: "删除学生成绩成功",
            type: "success",
          });
          that.allReg.forEach((item) => {
            that.$set(item, "examScore", "");
          });
        },
        function (err) {
          that.$message.error("删除全部成绩失败");
        }
      );
    },

    deleteStuScore: function (row) {
      var that = this;
      console.log(row);
      axios({
        headers: { Authorization: this.print.Authorization },
        method: "delete",
        url: "/api/examScore?examScoreId=" + row.examScoreId,
      }).then(
        function (response) {
          that.$message({
            message: "删除学生成绩成功",
            type: "success",
          });
          that.allReg.forEach((item) => {
            if (item.userId == row.userId) {
              that.$set(item, "examScore", "");
              return false;
            }
          });
        },
        function (err) {
          that.$message.error("删除学生成绩失败");
        }
      );
    },

    updateStuScore: function (row, index) {
      if (typeof row.examScore == "undefined") {
        this.$message.error("没有分数，无法更新");
      } else {
        this.getFormData(index + 1);
        this.examScore = row.examScore;
        this.examScoreId = row.examScoreId;
        this.scoreDialogSecond = true;
      }
    },

    updateScore: function () {
      var that = this;
      axios({
        headers: { Authorization: this.print.Authorization },
        method: "put",
        url: "/api/examScore",
        params: {
          examDetailId: this.examDetailId,
          examScore: this.examScore,
          examScoreId: this.examScoreId,
          userId: this.oneRegForm.userId,
          stuNo: this.oneRegForm.stuNo,
        },
      }).then(
        function (response) {
          that.$message({
            message: "更改学生成绩成功",
            type: "success",
          });
          that.allReg.forEach((item) => {
            if (item.userId == that.oneRegForm.userId) {
              that.$set(item, "examScore", that.examScore);
              return false;
            }
          });
          that.scoreDialogSecond = false;
        },
        function (err) {
          that.$message.error("更改学生成绩失败");
        }
      );
    },

    showLegendLine: function () {
      this.userListDialog = false;
      this.legendDataDialog = true;
      this.legendBar = {
        title: {
          text: "分数柱状图",
        },
        tooltip: {},
        legend: {
          data: ["分数"],
        },
        xAxis: {
          data: ["优秀", "及格", "不及格"],
        },
        yAxis: {},
        //工具栏
        toolbox: {
          show: true,
          feature: {
            mark: { show: true },
            dataView: { show: true, readOnly: false },
            magicType: {
              show: true,
              type: ["pie", "funnel"],
            },
            restore: { show: true },
            saveAsImage: { show: true },
          },
        },
        series: [
          {
            name: "分数",
            type: "bar",
            data: [
              this.allReg.filter((item) => item.examScore >= 90).length,
              this.allReg.filter(
                (item) => item.examScore >= 60 && item.examScore < 90
              ).length,
              this.allReg.filter((item) => item.examScore < 60).length,
            ],
          },
        ],
      };
    },

    //防止操作时点击dialog外部
    dialogClose: function () {
      this.$confirm("确认关闭？")
        .then((_) => {
          this.legendDataDialog = false;
          this.userListDialog = true;
        })
        .catch((_) => {});
    },
  },
};
</script>