<template>
  <div>
    <el-table
      :data="
        scoreList.slice((currentPage - 1) * pagesize, currentPage * pagesize)
      "
      style="width: 100%"
      :default-sort="{ prop: 'date', order: 'descending' }"
      v-loading="loading"
    >
      <el-table-column
        prop="examDescription"
        label="考试名称"
      ></el-table-column>
      <el-table-column prop="examLocation" label="考试地点"></el-table-column>
      <el-table-column
        prop="examStartTime"
        label="考试开始时间"
      ></el-table-column>
      <el-table-column
        prop="examEndTime"
        label="考试结束时间"
      ></el-table-column>
      <el-table-column prop="examScore" label="成绩"></el-table-column>
    </el-table>
    <el-pagination
      @current-change="handleCurrentChange"
      :current-page="currentPage"
      :page-size="pagesize"
      background
      align="center"
      layout="total, prev, pager, next, jumper"
      :total="pageTotal"
    >
    </el-pagination>
  </div>
</template>

<script>
import axios from "axios";
import { mapState, mapActions } from "vuex";
export default {
  inject: ["reload"],
  name: "examResultNotice",
  data() {
    return {
      loading: false,
      //分数表
      scoreList: [],
      //初始页
      currentPage: 1,
      //每页的数据
      pagesize: 10,
      //数组总数
      pageTotal: 100000,
      //是否是老师/管理者
      isTeacher: false,
    };
  },
  computed: {
    ...mapState({
      print: (state) => state.print.all,
      userId: (state) => state.userId.all,
    }),
  },
  mounted: function () {
    this.checkUserRole();
    var that = this;
    setTimeout(function () {
      if (that.isTeacher) {
        // 如果是老师，显示所有考试的成绩（需要关联考试信息）
        that.getAllExamScores();
      } else {
        // 如果是学生，显示自己的成绩
        that.getScoreList();
      }
    }, 300);
  },
  methods: {
    checkUserRole: function() {
      var that = this;
      axios({
        headers: { Authorization: this.print.Authorization },
        method: "get",
        params: { username: this.print.username },
        url: "/api/users/check",
      }).then(function (response) {
        that.isTeacher = response.data.data;
      });
    },
    
    getAllExamScores: function() {
      var that = this;
      this.loading = true;
      // 获取所有考试信息，然后显示所有考试（不管是否有成绩）
      axios({
        headers: { Authorization: this.print.Authorization },
        method: "get",
        url: "/api/examDetail?pageNum=0&pageSize=1000000",
      }).then(function (response) {
        var allExams = response.data.data || [];
        // 为每个考试获取成绩信息
        that.scoreList = [];
        allExams.forEach(function(exam) {
          var examScore = {
            examDescription: exam.examDescription,
            examLocation: exam.examLocation,
            examStartTime: exam.examStartTime,
            examEndTime: exam.examEndTime,
            examDetailId: exam.examDetailId,
            examScore: "未录入"
          };
          // 尝试获取该考试的成绩统计
          axios({
            headers: { Authorization: that.print.Authorization },
            method: "get",
            url: "/api/examScore/examDetail?examDetailId=" + exam.examDetailId,
          }).then(function(scoreResponse) {
            if (scoreResponse.data && scoreResponse.data.data && scoreResponse.data.data.length > 0) {
              examScore.examScore = "已录入 " + scoreResponse.data.data.length + " 人";
            }
          });
          that.scoreList.push(examScore);
        });
        that.pageTotal = that.scoreList.length;
        that.loading = false;
      });
    },
    
    getScoreList: function () {
      var that = this;
      this.loading = true;
      //获取分数
      axios({
        headers: { Authorization: this.print.Authorization },
        method: "get",
        url: "/api/examScore/user?userId=" + this.userId.userId,
      }).then(function (response) {
        that.scoreList = response.data.data;
        if (that.scoreList != null) {
          that.pageTotal = response.data.data.length;
          //获取考试信息
          var _that = that;
          that.scoreList.forEach((item) => {
            axios({
              headers: { Authorization: that.print.Authorization },
              method: "get",
              url:
                "/api/examDetail?examDetailId=" +
                item.examDetailId,
            }).then(function (response) {
              _that.$set(
                item,
                "examDescription",
                response.data.data[0].examDescription
              );
              _that.$set(
                item,
                "examLocation",
                response.data.data[0].examLocation
              );
              _that.$set(
                item,
                "examStartTime",
                response.data.data[0].examStartTime
              );
              _that.$set(
                item,
                "examEndTime",
                response.data.data[0].examEndTime
              );
            });
          });
        } else {
          that.pageTotal = 0;
          that.scoreList = [];
        }

        that.loading = false;
      });
    },

    handleCurrentChange: function (currentPage) {
      this.currentPage = currentPage;
    },
  },
};
</script>