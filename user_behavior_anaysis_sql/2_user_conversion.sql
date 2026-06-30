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

-- 创建各页面用户访问数量数据表
create table if not exists user_visit_count(
visit_stage varchar(10),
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