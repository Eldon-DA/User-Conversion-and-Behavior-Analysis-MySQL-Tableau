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