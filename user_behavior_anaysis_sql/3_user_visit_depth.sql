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
