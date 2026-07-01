--------------- ##########  ÆWICZENIA  ########## ---------------

-- 1. Utwórz tabelê z liczb¹ zamówieñ zrealizowanych (czyli po ShippedDate) w danym roku i kwartale,
--	gdzie kwarta³ powinien mieæ format 'Q1'
-- utworz kwartaly przy pomocy case when

use Northwind
GO

select
	year(o.ShippedDate) as ship_year
	,case
		when month(o.ShippedDate) in (1,2,3) then 'Q1'
		when month(o.ShippedDate) in (4,5,6) then 'Q2'
		when month(o.ShippedDate) in (7,8,9) then 'Q3'
		when month(o.ShippedDate) in (10,11,12) then 'Q4'
		else 'ERROR'
		end as ship_quarter
	,count(*) as order_cnt
from Orders o
group by
	year(o.ShippedDate)
	,case
		when month(o.ShippedDate) in (1,2,3) then 'Q1'
		when month(o.ShippedDate) in (4,5,6) then 'Q2'
		when month(o.ShippedDate) in (7,8,9) then 'Q3'
		when month(o.ShippedDate) in (10,11,12) then 'Q4'
		else 'ERROR'
		end
order by ship_year, ship_quarter
;


-- 2. Utwórz 2 bazy: managers i subordinates. 
-- Utwórz listê pracowników (wybierz 2 kolumny: EmloyeeID, nazwisko i imiê) z obu baz, z oznaczeniem czy jest to prze³o¿ony czy podw³adny
-- Format imienia i nazwiska pracowników: nazwisko oraz imiê pisane du¿ymi literami, imiê oddzielone od nazwiska przecinkiem.
-- np. KOWALSKI, JAN


-- tworzymy bazê z danymi managerow
use master;
GO

create database managers;
GO

use managers
GO

-- tworzymy tabelê z danymi managerów
select
	*
into
	managers
from 
	[Northwind].[dbo].[Employees]
where				-- wybieramy ID pracowników, do których raportuj¹ inni pracownicy
	EmployeeID in 
	(
	select
	distinct 
	ReportsTo
	from [Northwind].[dbo].[Employees]
	where ReportsTo is not null			-- wybieramy pracowników, którzy maj¹ prze³o¿onych
	) 
;

--sprawdzamy co zosta³o wpisane do tabeli managers
select
	*
from managers
;


-- tworzymy bazê z danymi podw³adnych

use master;
GO

create database subordinates;
GO

use subordinates
GO

-- tworzymy tabelê z danymi subordinates
select
	*
into
	subordinates
from 
	[Northwind].[dbo].[Employees]
where				-- wybieramy ID pracowników, do których raportuj¹ inni pracownicy
	EmployeeID not in 
	(
	select
	distinct 
	ReportsTo
	from [Northwind].[dbo].[Employees]
	where ReportsTo is not null			-- wybieramy pracowników, którzy maj¹ prze³o¿onych
	) 
;

-- sprawdzamy co jest w tabeli subordinates
select 
	*
from subordinates
;

-- tworzymy tabelê finaln¹

use subordinates
GO

select
	s.EmployeeID
	--u¿ywamy funkcji UPPER, aby imiê i nazwisko by³o zapisane du¿ymi literami oraz stosujemy konkatenacjê u¿ywaj¹c
	--znaku '+' ³¹cz¹c 3 elementy: nazwisko, przecinak i spacjê, imiê 
	,upper(s.LastName)+', '+upper(s.FirstName) as Name_and_Surname
	,'subordinate' as hierarchy_ind
from [subordinates].[dbo].[subordinates] s
union 
select
	m.EmployeeID
	,upper(m.LastName)+', '+upper(m.FirstName) as Name_and_Surname
	,'manager' as hierarchy_ind
from [managers].[dbo].[managers] m
;


-- 3. Zwroc liste pracownikow, ktorzy obchodzili w 2o18 roku min. 25-lecie zattudnienia i nalicz im premie zgodnie z regula:
--jesli pracuje w firmie 25 lat: 3ooo
--jesli pracuje > niz 25 lat: 5ooo
-- Podaj 3 kolumny: ID pracownika, pierwsza litera imienia i nazwisko (w formacie j_kowalski), premia.
-- Ilu pracownikom w 2018 roku nie nale¿a³a siê premia (przepracowali mniej, ni¿ 25 lat)?

use Northwind
GO


-- sprawdzamy jakie wartoœci przyjmuje kolumna z liczb¹ przepracowanych lat
select distinct
	datediff(year,e.HireDate,'2018-01-01') as years_worked
from 
	Employees e
;

-- finalne zapytanie
SELECT 
	e.EmployeeID
	,SUBSTRING(lower(e.FirstName),1,1)+'_'+lower(e.LastName) as Emp_Name
	,datediff(year,e.HireDate,'2018-01-01') as years_worked
	,case 
		when datediff(year,e.HireDate,'2018-01-01') = 25 then 3000
		when datediff(year,e.HireDate,'2018-01-01') > 25 then 5000
		else 0
		end as bonus_amt
FROM 
	Employees e
WHERE
	datediff(year,e.HireDate,'2018-01-01') >= 25
;


-- zobaczmy ilu pracowników nie dostanie premii
SELECT 
	count(distinct e.EmployeeID) as emp_wo_bonus
FROM 
	Employees e
WHERE
	datediff(year,e.HireDate,'2018-01-01') < 25
;


--4. utworz matryce kategorii produktow i ich zamowien (uwzgledniajac wielkosc zamowienia) w danym kwartale 1997 roku, 
--gdzie kwartaly maja byc przedstawione w kolumnach w postaci 'Q1' (liczy siê data zamówienia). Uzyj funkcji PIVOT

-- najpierw utworzymy tabelê z wynikami w postaci d³ugiej
SELECT
	cast(year(o.OrderDate) as varchar) + '-' +
		case
			when month(o.OrderDate) in (1,2,3) then 'Q1'
			when month(o.OrderDate) in (4,5,6) then 'Q2'
			when month(o.OrderDate) in (7,8,9) then 'Q3'
			when month(o.OrderDate) in (10,11,12) then 'Q4'
			else 'ERROR'
			end 
	as order_quarter
	,c.CategoryName
	,count(*) as order_cnt
FROM Orders o
	LEFT JOIN [Order Details] od on o.OrderID = od.OrderID
	LEFT JOIN Products p on od.ProductID = p.ProductID
	LEFT JOIN Categories c on p.CategoryID = c.CategoryID
where 
	o.orderDate between '1997-01-01' and '1997-12-31'
GROUP BY
	cast(year(o.OrderDate) as varchar) + '-' +
		case
			when month(o.OrderDate) in (1,2,3) then 'Q1'
			when month(o.OrderDate) in (4,5,6) then 'Q2'
			when month(o.OrderDate) in (7,8,9) then 'Q3'
			when month(o.OrderDate) in (10,11,12) then 'Q4'
			else 'ERROR'
			end
	,c.CategoryName
Order by
	1		-- niezalecana forma wpisywania kolumn. W przypadku zmiany kolejnoœci kolumn w SELECT, wiersze zostan¹ posortowane
-- wed³ug innej kolumny, ni¿ pierwotnie wyznaczono!!! Nale¿y wpisaæ pe³n¹ konkatenacjê 
/*
	cast(year(o.OrderDate) as varchar) + '-' +
		case
			when month(o.OrderDate) in (1,2,3) then 'Q1'
			when month(o.OrderDate) in (4,5,6) then 'Q2'
			when month(o.OrderDate) in (7,8,9) then 'Q3'
			when month(o.OrderDate) in (10,11,12) then 'Q4'
			else 'ERROR'
			end
*/
;

-- u¿ywaj¹c funkcji PIVOT zmieniamy postaæ tabeli wynikowej do postaci szerokiej
SELECT 
	*
FROM 
	(
			SELECT
					cast(year(o.OrderDate) as varchar) + '-' +
					case
						when month(o.OrderDate) in (1,2,3) then 'Q1'
						when month(o.OrderDate) in (4,5,6) then 'Q2'
						when month(o.OrderDate) in (7,8,9) then 'Q3'
						when month(o.OrderDate) in (10,11,12) then 'Q4'
						else 'ERROR'
						end 
				as order_quarter
				,c.CategoryName
				,1 as order_cnt			-- nale¿y zmieniæ count(*) na 1. Zliczanie zamówieñ odbêdzie siê w tabeli PIVOT
			FROM Orders o
				LEFT JOIN [Order Details] od on o.OrderID = od.OrderID
				LEFT JOIN Products p on od.ProductID = p.ProductID
				LEFT JOIN Categories c on p.CategoryID = c.CategoryID
			where 
				o.orderDate between '1997-01-01' and '1997-12-31'
	) t
PIVOT 
	(
		sum(order_cnt)
		FOR order_quarter in 
		([1997-Q1], [1997-Q2], [1997-Q3], [1997-Q4])
	) pivot_table
ORDER BY 
	CategoryName ASC
;
