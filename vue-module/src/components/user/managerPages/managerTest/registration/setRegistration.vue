<template>
  <div class="container">
    <!-- 操作按钮 -->
    <div style="margin-bottom: 15px;">
      <el-button type="primary" icon="el-icon-plus" @click="openAddExamDetailDialog">新增考试信息</el-button>
      <el-button type="info" icon="el-icon-refresh" @click="getExam">刷新</el-button>
    </div>

    <el-table
      :data="
        examList.slice((currentPage - 1) * pagesize, currentPage * pagesize)
      "
      style="width: 100%"
      v-loading="loading"
    >
      <el-table-column prop="examDescription" label="考试名称">
      </el-table-column>
      <el-table-column prop="examStartTime" label="考试开始时间" sortable>
      </el-table-column>
      <el-table-column prop="examEndTime" label="考试结束时间" sortable>
      </el-table-column>
      <el-table-column prop="examLocation" label="考试地点">
      </el-table-column>
      <el-table-column fixed="right" label="操作" align="center" width="300">
        <template slot-scope="scope">
          <el-button @click="openRegistrationRelease(scope.row)" size="small"
            >发布报名</el-button
          >
          <el-button @click="openEditExamDetailDialog(scope.row)" size="small" type="warning"
            >编辑</el-button
          >
          <el-popconfirm
            confirmButtonText="是的"
            cancelButtonText="不用了"
            icon="el-icon-info"
            iconColor="red"
            title="确定删除这个考试信息吗？"
            @onConfirm="deleteExamDetail(scope.row)"
          >
            <el-button type="danger" size="small" slot="reference"
              >删除</el-button
            >
          </el-popconfirm>
        </template>
      </el-table-column>
    </el-table>
    <el-pagination
      @current-change="handleCurrentChange"
      :current-page="currentPage"
      background
      align="center"
      layout="total, prev, pager, next, jumper"
      :total="pageTotal"
    >
    </el-pagination>

    <!-- 发布报名对话框 -->
    <el-dialog
      :title="registrationDialogVisibleTitle"
      :visible.sync="registrationDialogVisible"
      width="30%"
      center
    >
      <el-form ref="form" :model="registrationForm" label-width="80px">
        <el-form-item label="考试ID" hidden>
          <el-input v-model="registrationForm.examDetailId"></el-input>
        </el-form-item>
        <el-form-item label="考试学期">
          <el-select v-model="registrationForm.term" placeholder="请选择学期">
            <el-option label="上学期" value="SH"></el-option>
            <el-option label="下学期" value="FH"></el-option>
          </el-select>
        </el-form-item>
        <el-form-item label="考试人数">
          <el-input v-model="registrationForm.number"></el-input>
        </el-form-item>
        <el-form-item label="联系人">
          <el-input v-model="registrationForm.contact"></el-input>
        </el-form-item>
      </el-form>
      <span slot="footer" class="dialog-footer">
        <el-button @click="registrationDialogVisible = false">取 消</el-button>
        <el-button type="primary" @click="registrationRelease">确 定</el-button>
      </span>
    </el-dialog>

    <!-- 新增/编辑考试信息对话框 -->
    <el-dialog
      :title="examDetailDialogTitle"
      :visible.sync="examDetailDialogVisible"
      width="50%"
      center
    >
      <el-form ref="examDetailForm" :model="examDetailForm" label-width="120px">
        <el-form-item label="考试类型" v-if="!isEditMode">
          <el-select v-model="examDetailForm.examTypeId" placeholder="请选择考试类型" style="width: 100%">
            <el-option
              v-for="item in examTypeList"
              :key="item.examTypeId"
              :label="item.examTypeName + ' - ' + item.examTypeDescription"
              :value="item.examTypeId">
            </el-option>
          </el-select>
        </el-form-item>
        <el-form-item label="考试名称">
          <el-input v-model="examDetailForm.examDescription" placeholder="请输入考试名称"></el-input>
        </el-form-item>
        <el-form-item label="考试时间">
          <div class="block">
            <el-date-picker
              v-model="examDetailForm.examStartTime"
              type="datetime"
              placeholder="选择开始日期时间"
              default-time="09:00:00"
              value-format="yyyy-MM-dd HH:mm"
              style="width: 48%"
            ></el-date-picker>
            <span style="margin: 0 2%">-</span>
            <el-date-picker
              v-model="examDetailForm.examEndTime"
              type="datetime"
              placeholder="选择结束日期时间"
              default-time="17:00:00"
              value-format="yyyy-MM-dd HH:mm"
              style="width: 48%"
            ></el-date-picker>
          </div>
        </el-form-item>
        <el-form-item label="考试地点">
          <el-input v-model="examDetailForm.examLocation" placeholder="请输入考试地点"></el-input>
        </el-form-item>
        <el-form-item label="成绩发布时间">
          <el-date-picker
            v-model="examDetailForm.examAnnounce"
            type="datetime"
            placeholder="选择成绩发布时间"
            default-time="12:00:00"
            value-format="yyyy-MM-dd HH:mm"
            style="width: 100%"
          ></el-date-picker>
        </el-form-item>
      </el-form>
      <span slot="footer" class="dialog-footer">
        <el-button @click="examDetailDialogVisible = false">取 消</el-button>
        <el-button type="primary" @click="saveExamDetail">确 定</el-button>
      </span>
    </el-dialog>
  </div>
</template>

<script>
import axios from "axios";
import { mapState, mapActions } from "vuex";
export default {
  inject: ["reload"],
  name: "setRegistration",
  data() {
    return {
      loading: false,
      //考试列表
      examList: [],
      //考试类型列表
      examTypeList: [],
      //初始页
      currentPage: 1,
      //每页的数据
      pagesize: 10,
      //数组总数
      pageTotal: 100000,

      //发布考试报名的dialog
      registrationDialogVisible: false,
      //dialog标题
      registrationDialogVisibleTitle: "",
      //发布考试报名的form
      registrationForm: {
        examDetailId: "",
        //SH 上学期, FH 下学期
        term: "SH",
        number: "",
        contact: "",
      },

      //考试信息对话框
      examDetailDialogVisible: false,
      examDetailDialogTitle: "新增考试信息",
      isEditMode: false,
      //考试信息表单
      examDetailForm: {
        examDetailId: "",
        examTypeId: "",
        examDescription: "",
        examStartTime: "",
        examEndTime: "",
        examLocation: "",
        examAnnounce: "",
      },
    };
  },
  computed: {
    ...mapState({
      print: (state) => state.print.all,
      userId: (state) => state.userId.all,
    }),
  },
  mounted: function () {
    this.getExam();
    this.getExamTypeList();
  },
  methods: {
    getExam: function () {
      var that = this;
      this.loading = true;
      axios({
        headers: { Authorization: this.print.Authorization },
        method: "get",
        url: "/api/examDetail?pageNum=0&pageSize=100000",
      }).then(
        function (reponse) {
          that.examList = reponse.data.data;
          that.pageTotal = reponse.data.data.length;
          that.loading = false;
        },
        function (err) {
          that.$message.error("获取失败");
          that.loading = false;
        }
      );
    },

    getExamTypeList: function () {
      var that = this;
      axios({
        headers: { Authorization: this.print.Authorization },
        method: "get",
        url: "/api/exam?pageNum=0&pageSize=100000",
      }).then(
        function (response) {
          that.examTypeList = response.data.data;
        },
        function (err) {
          that.$message.error("获取考试类型失败");
        }
      );
    },

    openAddExamDetailDialog: function () {
      this.isEditMode = false;
      this.examDetailDialogTitle = "新增考试信息";
      this.examDetailForm = {
        examDetailId: "",
        examTypeId: "",
        examDescription: "",
        examStartTime: "",
        examEndTime: "",
        examLocation: "",
        examAnnounce: "",
      };
      this.examDetailDialogVisible = true;
    },

    openEditExamDetailDialog: function (row) {
      this.isEditMode = true;
      this.examDetailDialogTitle = "编辑考试信息";
      this.examDetailForm = {
        examDetailId: row.examDetailId,
        examTypeId: row.examTypeId,
        examDescription: row.examDescription,
        examStartTime: row.examStartTime,
        examEndTime: row.examEndTime,
        examLocation: row.examLocation,
        examAnnounce: row.examAnnounce,
      };
      this.examDetailDialogVisible = true;
    },

    saveExamDetail: function () {
      var that = this;
      // 验证必填字段
      if (!this.examDetailForm.examTypeId && !this.isEditMode) {
        this.$message.warning("请选择考试类型");
        return;
      }
      if (!this.examDetailForm.examDescription) {
        this.$message.warning("请输入考试名称");
        return;
      }
      if (!this.examDetailForm.examStartTime || !this.examDetailForm.examEndTime) {
        this.$message.warning("请选择考试时间");
        return;
      }
      if (!this.examDetailForm.examLocation) {
        this.$message.warning("请输入考试地点");
        return;
      }
      if (!this.examDetailForm.examAnnounce) {
        this.$message.warning("请选择成绩发布时间");
        return;
      }

      var url = "/api/examDetail";
      var method = this.isEditMode ? "put" : "post";
      
      axios({
        headers: {
          Authorization: this.print.Authorization,
          "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8",
        },
        method: method,
        url: url,
        params: this.examDetailForm,
      }).then(
        function (response) {
          that.$message({
            message: that.isEditMode ? "更新成功" : "新增成功",
            type: "success",
          });
          that.examDetailDialogVisible = false;
          that.getExam();
        },
        function (err) {
          that.$message.error(that.isEditMode ? "更新失败" : "新增失败");
        }
      );
    },

    deleteExamDetail: function (row) {
      var that = this;
      axios({
        headers: { Authorization: this.print.Authorization },
        method: "delete",
        url: "/api/examDetail?examDetailId=" + row.examDetailId,
      }).then(
        function (response) {
          that.$message({
            message: "删除成功",
            type: "success",
          });
          that.getExam();
        },
        function (err) {
          that.$message.error("删除失败");
        }
      );
    },

    handleCurrentChange: function (currentPage) {
      this.currentPage = currentPage;
    },

    openRegistrationRelease: function (row) {
      this.registrationDialogVisibleTitle = row.examDescription + "报名发布";
      this.registrationDialogVisible = true;
      this.registrationForm.examDetailId = row.examDetailId;
      this.registrationForm.contact = this.print.username;
    },

    registrationRelease: function () {
      console.log(this.registrationForm);
      var that = this;
      axios({
        headers: {
          Authorization: this.print.Authorization,
          "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8",
        },
        method: "post",
        url: "/api/examEntry",
        params: this.registrationForm,
      }).then(
        function (reponse) {
          that.registrationDialogVisible = false;
          that.$message({
            message: "发布报名成功",
            type: "success",
          });
          that.registrationForm.number = "";
        },
        function (err) {
          that.$message.error("发布报名失败");
        }
      );
    },

    deleteRegistrationRelease: function (row) {
      var that = this;
      axios({
        headers: { Authorization: this.print.Authorization },
        method: "delete",
        url: "/api/examEntry/examDetail?examDetailId=" + row.examDetailId,
      }).then(
        function (reponse) {
          that.$message({
            message: "删除报名成功，请前往查询页面查看",
            type: "success",
          });
          that.getExam();
        },
        function (err) {
          that.$message.error("删除报名失败");
        }
      );
    },
  },
};
</script>