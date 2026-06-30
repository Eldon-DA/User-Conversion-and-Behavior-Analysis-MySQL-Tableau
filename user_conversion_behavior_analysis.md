# 用户转化与行为分析项目代码与分析报告
## 一、数据清洗
'''sql
-- 建立数据库与原始数据表
create database if not exists user_behavior;
use user_behavior;
create table if not exists user_info(
new_user bool,
age int,
sex varchar(6),
market varchar(1),
device varchar(7),
os varchar(7),
user_source varchar(6),
total_pages_visited int,
home_page int,
listing_page int,
product_page int,
payment_page int,
confirmation_page int
);

select * from user_info;

select count(*) from user_info; -- 数据总量100000
'''

|[user_info](../code_png/user_behavior_png/user_info.png)

'''sql
-- 数据清洗

-- 复制原数据表为清洗数据表
create table clean_user_info like user_info;
insert into clean_user_info select * from user_info;

-- 查看各字段去重值数量与取值范围
select count(distinct new_user) as new_user_unique,
count(distinct age) as age_unique,
min(age) as age_min,
max(age) as age_max,
count(distinct sex) as sex_unique,
count(distinct market) as market_unique,
count(distinct device) as device_unique,
count(distinct os) as os_unique,
count(distinct user_source) as user_source_unique
from clean_user_info;

-- 查看年龄字段去重值与空值
select distinct age, count(*) age_count 
from clean_user_info 
group by age 
order by age;
-- 无空值，发现2条大于100的异常值，在不影响整体分析的情况下删除对应记录
select * from clean_user_info where age in (109, 123);
delete from clean_user_info where age in (109, 123) limit 2;

-- 查看性别字段去重值与空值
select distinct sex, count(*) sex_count 
from clean_user_info 
group by sex;
-- 无空值，发现有773条0值，不符合规范，删除对应记录
select * from clean_user_info where sex = '0';
delete from clean_user_info where sex = '0' limit 773;

-- 查看市场字段去重值与空值
select distinct market, count(*) market_count 
from clean_user_info 
group by market
order by market;
-- 无空值，未发现异常值

-- 查看设备字段去重值与空值
select distinct device, count(*) device_count 
from clean_user_info 
group by device;
-- 无空值，发现133条0值，不符合规范，删除对应记录
select * from clean_user_info where device = '0';
delete from clean_user_info where device = '0' limit 133;

-- 查看操作系统字段去重值与空值
select distinct os, count(*) os_count 
from clean_user_info 
group by os;
-- 无空值，发现213条0值，不符合规范，删除对应记录
select * from clean_user_info where os = '0';
delete from clean_user_info where os = '0' limit 213;

-- 查看用户来源字段去重值与空值
select distinct user_source, count(*) source_count 
from clean_user_info 
group by user_source;
-- 无空值，发现123条0值，不符合规范，删除对应记录
select * from clean_user_info where user_source = '0';
delete from clean_user_info where user_source = '0' limit 123;

-- 查看累计访问页面数量字段去重值与空值
select distinct total_pages_visited, count(*) pages_count
from clean_user_info
group by total_pages_visited;
-- 无空值，未发现异常值

-- 查看首页访问数量字段去重值与空值
select distinct home_page, count(*) home_page_count
from clean_user_info
group by home_page;
-- 无空值，未发现异常值

-- 查看列表页访问数量字段去重值与空值
select distinct listing_page, count(*) listing_page_count
from clean_user_info
group by listing_page;
-- 无空值，未发现异常值

-- 查看商品详情页访问数量字段去重值与空值
select distinct product_page, count(*) product_page_count
from clean_user_info
group by product_page;
-- 无空值，未发现异常值

-- 查看支付页访问数量字段去重值与空值
select distinct payment_page, count(*) payment_page_count
from clean_user_info
group by payment_page;
-- 无空值，未发现异常值

-- 查看订单确认页访问数量字段去重值与空值
select distinct confirmation_page, count(*) confirmation_page_count
from clean_user_info
group by confirmation_page;
-- 无空值，未发现异常值

-- 查看删除异常值后的数据总量
select count(*) from clean_user_info; -- 数据总量98765，100000-2-773-133-213-123 = 98756
'''

|[clean_user_info_count](../code_png/user_behavior_png/clean_user_info_count.png)

'''sql
-- 新增年龄段字段
alter table clean_user_info add age_group varchar(10) after age;

set SQL_SAFE_UPDATES = 0;

update clean_user_info set age_group = 
case when age < 18 then '18岁以下'
when age between 18 and 25 then '18到25岁'
when age between 26 and 35 then '26到35岁'
when age between 36 and 45 then '36到45岁'
else '45岁以上'
end;

set SQL_SAFE_UPDATES = 1;

-- 添加用户编号
alter table clean_user_info add column user_id int not null auto_increment primary key first;

-- 新增一列规范的新老用户类型字段
alter table clean_user_info add column user_type varchar(3) after new_user;

set SQL_SAFE_UPDATES = 0;

update clean_user_info set user_type = if(new_user = 1, '新用户', '老用户');

set SQL_SAFE_UPDATES = 1;

select * from clean_user_info;
'''

|[clean_user_info](../code_png/user_behavior_png/clean_user_info.png)

## 二、用户转化路径
'''sql
-- 检查是否有未进入主页的情况
select home_page
from clean_user_info
where home_page = 0;

-- 检查是否有跳过中间页的异常路径
-- 跳过列表页直接到产品页
select listing_page, product_page
from clean_user_info
where listing_page = 0 and product_page = 1;

-- 跳过产品页直接到支付页
select product_page, payment_page
from clean_user_info
where product_page = 0 and payment_page = 1;

-- 跳过支付页直接到确认页
select payment_page, confirmation_page
from clean_user_info
where payment_page = 0 and confirmation_page = 1;

-- 检查后发现没有出现异常情况

-- 创建各阶段用户访问数量数据表
create table if not exists user_visit_count(
visit_stage varchar(20),
visit_count int
);

insert into user_visit_count
select '首页',
sum(home_page)
from clean_user_info;

insert into user_visit_count
select '列表页',
sum(listing_page)
from clean_user_info;

insert into user_visit_count
select '产品页',
sum(product_page)
from clean_user_info;

insert into user_visit_count
select '支付页',
sum(payment_page)
from clean_user_info;

insert into user_visit_count
select '确认页',
sum(confirmation_page)
from clean_user_info;

select * from user_visit_count;
'''

|[user_visit_count](../code_png/user_behavior_png/user_visit_count.png)


## 三、用户访问深度
'''sql
-- 创建用户访问数据表
create table if not exists user_visit(
user_id int,
total_pages int,
confirmation_page int,
user_segment varchar(10)
);

-- 查看用户访问深度的情况
select total_pages_visited, count(total_pages_visited)
from clean_user_info
group by total_pages_visited
order by total_pages_visited;

-- 插入用户访问深度情况
insert into user_visit
select user_id,
total_pages_visited,
confirmation_page,
case when total_pages_visited <= 5 and confirmation_page = 0 then '浅度未购'
when total_pages_visited >= 15 and confirmation_page = 0 then '犹豫未购'
when total_pages_visited <= 5 and confirmation_page = 1 then '快速转化'
when total_pages_visited >= 15 and confirmation_page = 1 then '犹豫转化'
when total_pages_visited between 6 and 14 and confirmation_page = 0 then '中度未购'
when total_pages_visited between 6 and 14 and confirmation_page = 1 then '中度转化'
else '其他'
end
from clean_user_info;

select * from user_visit;
'''

|[user_visit](../code_png/user_behavior_png/user_visit.png)

## 四、Tableau可视化

|[Tableau](../code_png/user_behavior_png/用户行为与转化情况仪表盘.png)

## 五、分析报告
1. 核心数据概览

（1）流量规模：总访问量98,756次；支付完成量4,764单；整体转化率2.41%；用户单次平均访问页数5.92页。

（2）核心结论：平台流量基数充足，但整体转化效率偏低；用户平均浏览深度接近6页，具备一定浏览粘性，但从浏览到支付流失严重。

2. 转化漏斗分析

（1）首页→列表页：留存73.90%，流失26.1%，是第一波基础流量流失，部分用户进入首页无感兴趣商品直接离开。

（2）列表页→产品页：留存49.61%，流失24.29%，商品列表吸引力不足，商品封面、标题、价格无法引导用户点击详情。

（3）产品页→支付页：仅留存6.87%，本环节是全链路最大流失节点，93%以上浏览商品的用户放弃进入支付环节。

（4）支付页→确认支付：留存2.41%，支付环节仍存在额外流失，支付流程、优惠、支付方式存在体验短板。

3. 用户人群画像分析

（1）年龄分布：核心主力为26-35岁用户，是平台核心消费群体；18-25岁、36-45岁，形成次要消费人群；18岁以下、45岁以上用户占比极低，非平台目标客群。

运营方向：资源、活动、商品优先匹配26-35岁中青年需求，次要兼顾18-25年轻群体与36-45岁成熟用户，无需针对低龄、高龄群体重点投放。

（2）性别结构：女性用户61%，男性39%，平台女性偏好度显著更高，可在主页添加女性商品分区，营销文案、活动视觉设计贴合女性消费偏好。

（3）新老用户结构：老用户68.49%，新用户仅31.51%。存量老客基数大，用户复购、留存基础良好；新客增长乏力，流量增长依赖老用户，长期会出现流量瓶颈，需加大新客引流渠道投入。

4. 流量来源与设备分析

（1）渠道来源占比：直接访问56.78%，用户主动搜索进入，高意向优质流量，多为老客；搜索渠道28.37%，第二大流量来源；广告投放仅14.85%，广告引流贡献较低，为新客数量少的重要原因，需重视广告投放。

（2）市场区域分布：市场1占比58.10%，是核心主力市场；市场2、3均为17.80%；市场4仅6.21%。资源倾斜优先市场1，同步深耕市场2、3，市场4可缩减投放预算。

（3）访问设备：移动端60.48%，电脑端39.52%；流量以手机端为主，页面加载、下单支付、商品详情必须优先适配移动端体验。

5. 用户访问深度与访问行为分层

（1）浅度未购117,780次，占绝对多数，仅简单浏览无下单意向；

（2）中度未购66,298次，多次浏览仍放弃购买；

（3）犹豫未购8,670次、犹豫转化3,226 次，大量用户产生犹豫情绪，决策成本高；

（4）中度转化1,426次、快速转化仅112次，快速直接成交用户极少，绝大多数用户需要反复对比、犹豫，决策链路过长，极易中途流失。

6. 现存问题总结

（1）转化链路断层：产品页跳转支付页流失超93%，商品详情、下单引导存在严重短板；整体转化率仅2.41%，行业偏低水平。

（2）新客增长不足：流量68%依赖老用户，广告渠道引流效果差，缺少高效拉新手段。

（3）用户决策周期长：几乎无快速转化用户，大量用户反复浏览后放弃，犹豫流失群体庞大。

7. 优化落地建议

（1）产品页改造：强化销量、评价、优惠券、限时折扣等促单元素，增加一键下单、弹窗优惠，缩短下单路径，解决产品页到支付页巨大流失。

（2）简化支付流程：减少支付步骤，支付页弹窗小额满减、赠品，挽回支付页流失用户。

（3）核心客群26-35岁女性为主：针对性上新商品、设计女性向营销活动、短视频素材。

（4）老客运营：搭建会员体系、复购优惠券、专属老客活动，盘活68%存量老用户。

（5）平台拉新：优化广告投放素材与定向策略，针对18-25岁年轻群体推出新客专享福利，提升广告渠道流量占比。

（6）移动端优先迭代：优化移动端UI设计、流畅度等问题，所有活动页面优先适配手机端。

（7）市场资源分配：预算、活动资源向市场1倾斜，针对市场2、3做本地化活动；缩减市场4低效投入。

（8）针对中度未购、犹豫未购用户：推出购物车降价提醒、限时库存提醒、一对一优惠券推送。

（9）增加对比工具、七天无理由等信任内容，降低用户决策顾虑，提升犹豫用户转化比例。

8. 预期效果

（1）优化产品页与支付流程，缩小产品页→支付页流失缺口，整体转化率提升至3.5%以上；

（2）广告渠道优化加新客活动，新用户占比提升20%，补充流量增长来源；
