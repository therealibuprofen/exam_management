<template>
  <div>
    <el-table
      :data="
        examList.slice((currentPage - 1) * pagesize, currentPage * pagesize)
      "
      style="width: 100%"
      :default-sort="{ prop: 'date', order: 'descending' }"
      v-loading="loading"
    >
      <el-table-column prop="examDescription" label="考试内容" fixed>
      </el-table-column>
      <el-table-column prop="examLocation" label="考场位置"> </el-table-column>
      <el-table-column prop="examStartTime" sortable label="开始时间">
      </el-table-column>
      <el-table-column prop="examEndTime" sortable label="结束时间">
      </el-table-column>
      <el-table-column prop="examAnnounce" label="成绩发布时间">
      </el-table-column>
      <el-table-column fixed="right" label="操作">
        <template slot-scope="scope">
          <el-button @click="takeinExam(scope.row)" size="参与考试"
            >前往报名</el-button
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
  </div>
</template>

<script>
import axios from "axios";
import { mapState, mapActions } from "vuex";
export default {
  inject: ["reload"],
  name: "examDetailNotice",
  data() {
    return {
      loading: false,
      //全频道列表
      channelList: [],
      //用户订阅频道对应关系列表
      userChannelList: [],
      //存放用户订阅的频道列表
      newChannelList: [],
      //考试信息总表
      examList: [],
      //初始页
      currentPage: 1,
      //每页的数据
      pagesize: 10,
      //数据总数
      pageTotal: 0,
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
        // 如果是老师，显示所有考试信息
        that.getAllExamDetails();
      } else {
        // 如果是学生，显示所有已发布报名的考试信息
        that.getPublishedExamDetails();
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
    
    getAllExamDetails: function() {
      var that = this;
      this.loading = true;
      // 获取所有考试信息
      axios({
        headers: { Authorization: this.print.Authorization },
        method: "get",
        url: "/api/examDetail?pageNum=0&pageSize=1000000",
      }).then(
        function (response) {
          that.examList = response.data.data || [];
          that.pageTotal = that.examList.length;
          that.loading = false;
        },
        function (err) {
          that.$message.error("获取考试信息失败");
          that.loading = false;
        }
      );
    },
    
    getPublishedExamDetails: function() {
      var that = this;
      this.loading = true;
      // 获取所有已发布报名的考试信息
      axios.all([
        // 获取所有已发布的报名信息
        axios({
          headers: { Authorization: this.print.Authorization },
          method: "get",
          url: "/api/examEntry/all?pageNum=0&pageSize=1000000",
        }),
        // 获取所有考试详情
        axios({
          headers: { Authorization: this.print.Authorization },
          method: "get",
          url: "/api/examDetail?pageNum=0&pageSize=1000000",
        }),
      ]).then(
        axios.spread(function (entryResponse, examResponse) {
          var examEntries = entryResponse.data.data || [];
          var allExams = examResponse.data.data || [];
          
          // 获取已发布报名的考试ID列表
          var examDetailIds = examEntries.map(function(entry) {
            return entry.examDetailId;
          });
          
          // 筛选出已发布报名的考试
          that.examList = allExams.filter(function(exam) {
            return examDetailIds.indexOf(exam.examDetailId) !== -1;
          });
          
          that.pageTotal = that.examList.length;
          that.loading = false;
          
          if (that.examList.length === 0) {
            that.$message.info("暂无已发布报名的考试");
          }
        })
      ).catch(function(err) {
        that.$message.error("获取考试信息失败");
        that.loading = false;
      });
    },

    handleCurrentChange: function (currentPage) {
      this.currentPage = currentPage;
    },

    takeinExam: function (row) {
      this.$message({
        message: "选择对应的考试进行报名",
        type: "info",
      });
      this.$router.push({ name: "publicGetExam" });
    },
  },
};
</script>