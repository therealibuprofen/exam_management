<template>
  <div>
    <el-carousel :interval="4000" type="card" height="420px">
      <el-carousel-item
        v-for="(item, index) in fiveImage"
        :key="index"
        class="carousel_image_type"
      >
        <img :src="item.url" style="height: 100%; width: 100%" />
      </el-carousel-item>
    </el-carousel>
    <el-container>
      <el-header>
        <el-divider content-position="left"
          >最新消息<el-divider direction="vertical"></el-divider>
          <el-button @click="getMore" size="mini" type="text"
            >更多 more+</el-button
          >
        </el-divider>
      </el-header>
      <el-main>
        <el-tabs
          v-model="activeName"
          tab-position="left"
          @tab-click="handleClick"
        >
          <el-tab-pane label="最新消息" name="all"></el-tab-pane>
          <el-tab-pane
            v-for="item in dateList"
            :key="item"
            :label="item"
            :name="item"
          ></el-tab-pane>
          <el-timeline>
            <el-timeline-item
              v-for="(item, index) in selectMessage"
              :key="index"
              :timestamp="item.subData"
              placement="top"
              >{{ item.subDate }}<br /><small
                ><el-tag effect="plain" :type="item.type">{{
                  item.label
                }}</el-tag></small
              >
              <el-card>
                <h4>
                  {{ item.title }}
                </h4>
                <h6>{{ item.text }}</h6>
                <p>备注：{{ item.note }}</p>
              </el-card>
            </el-timeline-item>
          </el-timeline>
        </el-tabs>
      </el-main>
      <el-footer>
        <el-backtop> </el-backtop>
      </el-footer>
    </el-container>
  </div>
</template>

<script>
import axios from "axios";
import { mapState, mapActions } from "vuex";
//本地图片引入（主页使用固定图片）
import localImg1 from "../../assets/Attached_image1.png";
import localImg2 from "../../assets/Attached_image2.png";
import localImg3 from "../../assets/Attached_image3.png";
import localImg4 from "../../assets/Attached_image4.png";
export default {
  inject: ["searchMessage"],
  name: "homepage",
  data() {
    return {
      //消息列表
      messageList: [],
      //显示的消息列表，只要五条
      fiveMessage: [],
      //图片列表
      imageList: [],
      //显示图片列表，只要五条
      fiveImage: [],
      //消息时间列表
      dateList: [],
      //选择的消息列表
      selectMessage: [],
      //初始全部
      activeName: "all",
    };
  },
  computed: {
    ...mapState({
      print: (state) => state.print.all,
      userId: (state) => state.userId.all,
    }),
  },
  mounted: function () {
    this.getHomepageCommont();
  },
  // 添加路由监听，当从其他页面返回主页时刷新消息
  watch: {
    '$route' (to, from) {
      if (to.name === 'homepage' || to.path === '/homepage') {
        this.getHomepageCommont();
      }
    }
  },
  methods: {
    getHomepageCommont: function () {
      var that = this;
      // 主页使用固定的本地图片，不再从API获取
      that.fiveImage = [
        { url: localImg1 }, 
        { url: localImg2 }, 
        { url: localImg3 }, 
        { url: localImg4 }
      ];
      
      // 只获取消息数据
      axios({
        method: "get",
        url: "/api/carousel?pageNum=&pageSize=1000000",
      })
        .then(function (messageResponse) {
          //消息返回处理
          that.messageList = messageResponse.data.data || [];
          that.fiveMessage = [];
          // 按日期倒序排列，最新的消息在前
          that.messageList.sort(function(a, b) {
            if (a.subDate && b.subDate) {
              return b.subDate.localeCompare(a.subDate);
            }
            return 0;
          });
          // 取前5条消息（最新的5条）
          var messageCount = Math.min(5, that.messageList.length);
          for (var i = 0; i < messageCount; i++) {
            that.fiveMessage.push(that.messageList[i]);
          }
          that.fiveMessage.forEach((item, index) => {
            if (item.label == "网站相关") that.$set(item, "type", "primary");
            else if (item.label == "考试相关")
              that.$set(item, "type", "warning");
            else if (item.label == "其他") that.$set(item, "type", "info");
            //每个日期赋值给dateList
            that.dateList[index] = item.subDate;
            // 设置 subData 用于时间轴显示
            that.$set(item, "subData", item.subDate);
          });
          that.selectMessage = that.fiveMessage;
          //去除日期列表重复项
          that.dateList = that.unique(that.dateList);
        })
        .catch(function (error) {
          console.error("获取主页消息失败:", error);
          that.fiveMessage = [];
          that.messageList = [];
        });
    },

    unique(date) {
      const res = new Map();
      return date.filter((date) => !res.has(date) && res.set(date, 1));
    },

    getMore: function () {
      this.searchMessage();
    },

    handleClick(tab) {
      if (tab.name == "all") this.selectMessage = this.fiveMessage;
      else
        this.selectMessage = this.fiveMessage.filter(
          (item) => item.subDate == tab.name
        );
    },
  },
};
</script>

<style>
.el-carousel__item h3 {
  color: #475669;
  opacity: 0.75;
  line-height: 200px;
  margin: 0;
}

.carousel_image_type {
  width: 50%;
}
</style>
