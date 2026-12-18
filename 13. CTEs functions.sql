-- CTEs for common sql expression
WITH CTE_Example as -- we start a CTE by "With". We can only use a CTE immediately after creating it
(
select gender, avg(salary)  avg_sal, max(salary) max_sal, min(salary) min_sal, count(salary) count_sal 
from employee_demographics dem
join employee_salary sal
	on dem.employee_id = sal.employee_id
group by gender)


select avg(avg_sal)
from CTE_Example; -- easily readable compared to a subquery

select avg(avg_sal)
FROM(select gender, avg(salary)  avg_sal, max(salary) max_sal, min(salary) min_sal, count(salary) count_sal 
from employee_demographics dem
join employee_salary sal
	on dem.employee_id = sal.employee_id
group by gender) as Example_subquery; -- similar to the CTE but much dense





WITH CTE_Example as -- we start a CTE by "With". We can only use a CTE immediately after creating it
(
select gender, employee_id, birth_date
from employee_demographics 
where birth_date > '1985-01-01'
),
CTE_Example2 as
(
select	employee_id, salary
from employee_salary
where salary > 50000
)
select*
from CTE_Example
join CTE_Example2
	on CTE_Example.employee_id = CTE_Example2.employee_id
    ;