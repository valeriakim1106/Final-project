create database Customers_transactions;
SET SQL_SAFE_UPDATES = 0;
update customers set Gender=null where Gender='';
SET SQL_SAFE_UPDATES = 1;
SET SQL_SAFE_UPDATES = 0;
update customers set Age=null where Age='';
SET SQL_SAFE_UPDATES = 1;
alter table customers modify age int null;
select*from customers;
create table Transactions
(date_new date,
Id_check int,
ID_client int,
Count_products decimal(10,3),
Sum_payment decimal(10,2));

load data infile "C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\TRANSACTIONS_final.csv.csv"
into table transactions
fields terminated by ','
lines terminated by '\n'
ignore 1 rows;

show variables like'secure_file_priv';


-- список клиентов с непрерывной историей за год, 
-- то есть каждый месяц на регулярной основе без пропусков за указанный годовой период
-- средний чек за период с 01.06.2015 по 01.06.2016
-- средняя сумма покупок за месяц
-- количество всех операций по клиенту за период

with active_clients as(
select t.ID_client,
	count(distinct month(t.date_new)) as all_month
	from transactions t 
    group by t.ID_client
    having all_month = 12)
    
    select ac.ID_client,
		round(avg(Sum_payment),2) as avg_check,
        round(sum(Sum_payment) / 12,2) as avg_check_monthly,
        count(*) as total_count
		from transactions t
        join active_clients ac on t.id_client = ac.id_client
        group by t.ID_client;


-- информацию в разрезе месяцев:
-- средняя сумма чека в месяц;
select month(date_new) as month,
	round(avg(Sum_payment),2) as avg_check
	from transactions
    group by month;

-- среднее количество операций в месяц;
select month(t.date_new) as month,
	count(distinct t.Id_check) / 12 as avg_cnt_monthly
	from transactions t 
    group by month
    order by month;

-- среднее количество клиентов, которые совершали операции;
select month(date_new) as month,
	count(distinct id_client)
	from transactions
    group by month;

-- долю от общего количества операций за год и долю в месяц от общей суммы операций;
select 
    month(date_new) as month_num,
    count(distinct Id_check) as month_t,
    round(count(distinct Id_check) * 100.0 / sum(count( distinct id_check)) over(), 2) as share_of_year
from transactions
group by month_num
order by month_num;

-- вывести % соотношение M/F/NA в каждом месяце с их долей затрат;
select 
    month(t.date_new) as month_num,
    c.Gender,
    count(distinct t.Id_client) as users_cnt,
    sum(t.Sum_payment) as total_spend,
    sum(t.Sum_payment) / sum(sum(t.Sum_payment)) over (partition by month(t.date_new)) as spend_share
from transactions t
join customers c on t.Id_client = c.Id_client
group by month_num, c.Gender;
	
-- возрастные группы клиентов с шагом 10 лет и отдельно клиентов, 
-- у которых нет данной информации, с параметрами сумма и количество операций за весь период, 
-- и поквартально - средние показатели и %
with age_class as (
select  Id_client,
        case 
            when age is null then 'NA'
            when age < 20 then '<20'
            when age between 20 and 29 then '20-29'
            when age between 30 and 39 then '30-39'
            when age between 40 and 49 then '40-49'
            when age between 50 and 59 then '50-59'
            else '60+'
        end as age_group
    from customers)
    select 
    ag.age_group,
    count(t.Id_check) as total_operations,
    sum(t.Sum_payment) as total_revenue
from transactions t
join age_class ag on t.Id_client = ag.Id_client
group by ag.age_group;








select*from transactions;
select*from customers;

