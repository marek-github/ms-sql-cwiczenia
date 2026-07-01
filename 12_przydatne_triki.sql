--------------------------------------------
--  FUNKCJE OKIENKOWE i PODZAPYTANIA - cd --
--------------------------------------------

use Northwind
GO


-- CWICZENIA

	-- zadania z poprzednich zajec do dokonczenia
	
-- 1. Przygotuj tabele prezentujace dostawcow:
	-- a) Kraj, miasto, nazwe firmy, liczbe dostarczanych produktow,
	-- ranking dostawcy w kraju, pod wzgledem liczby dostarczanych produktow
	
	-- b) Kraj, miasto, nazwe firmy, nazwa kategorii, liczbe dostarczanych produktow,
	-- ranking dostawcy w ramach kategorii, pod wzgledem liczby dostarczanych produktow


SELECT 
	s.Country
	,s.City
	,s.CompanyName
	,COUNT(distinct p.ProductID) as product_cnt
	,DENSE_RANK() OVER(PARTITION BY s.Country ORDER BY COUNT(distinct p.ProductID) desc) country_rank
FROM Suppliers s
LEFT JOIN Products p on s.SupplierID = p.SupplierID
GROUP BY
	s.Country
	,s.City
	,s.CompanyName
ORDER BY
	s.Country
;


SELECT 
	s.Country
	,s.City
	,s.CompanyName
	,cat.CategoryName
	,COUNT(distinct p.ProductID) as product_cnt
	,DENSE_RANK() OVER(PARTITION BY cat.CategoryName ORDER BY COUNT(distinct p.ProductID) desc) category_rank
FROM Suppliers s
LEFT JOIN Products p on s.SupplierID = p.SupplierID
LEFT JOIN Categories cat on p.CategoryID = cat.CategoryID
GROUP BY
	s.Country
	,s.City
	,s.CompanyName
	,cat.CategoryName
ORDER BY
	cat.CategoryName	
;



-- 2. Polacz tabele z zadania powyzej aby stanowily jedna tabele ze wszystkimi kolumnami. Dodaj flage, wskazujaca czy dany
	-- dostawca jest leaderem w kraju / kategorii / kraju i kategorii / nie jest leaderem


SELECT 
	s.Country
	,s.City
	,s.CompanyName
	,cat.CategoryName
	,COUNT(distinct p.ProductID) as product_cnt
	,DENSE_RANK() OVER(PARTITION BY cat.CategoryName ORDER BY COUNT(distinct p.ProductID) desc) as category_rank
	,r.country_rank
	,CASE WHEN r.country_rank = 1 
			AND DENSE_RANK() OVER(PARTITION BY cat.CategoryName ORDER BY COUNT(distinct p.ProductID) desc) = 1
			THEN 'leader_in_category_and_country'
		  WHEN r.country_rank != 1 
			AND DENSE_RANK() OVER(PARTITION BY cat.CategoryName ORDER BY COUNT(distinct p.ProductID) desc) = 1
			THEN 'leader_in_category'
		  WHEN r.country_rank = 1 
			AND DENSE_RANK() OVER(PARTITION BY cat.CategoryName ORDER BY COUNT(distinct p.ProductID) desc) != 1
			THEN 'leader_in_country'
		  ELSE 'other_supplier'
		  end as leader_fl
FROM Suppliers s
LEFT JOIN Products p on s.SupplierID = p.SupplierID
LEFT JOIN Categories cat on p.CategoryID = cat.CategoryID
LEFT JOIN
	(
	SELECT 
		s.Country
		,s.City
		,s.CompanyName
		,s.SupplierID
		,COUNT(distinct p.ProductID) as product_cnt
		,DENSE_RANK() OVER(PARTITION BY s.Country ORDER BY COUNT(distinct p.ProductID) desc) country_rank
	FROM Suppliers s
	LEFT JOIN Products p on s.SupplierID = p.SupplierID
	GROUP BY
		s.Country
		,s.City
		,s.CompanyName
		,s.SupplierID
	) r on s.SupplierID = r.SupplierID
GROUP BY
	s.Country
	,s.City
	,s.CompanyName
	,cat.CategoryName
	,r.country_rank
ORDER BY
	cat.CategoryName	
;

	-- nowe zadania
	
-- 3. Utworz zestawienie klientow zwierajace nazwe i ID firmy, liczbe zamowien oraz przypisanie do decyli 
	--(zbior klientow podzielony na 10 rownych podzbiorow) utworzonych na podstawie liczby zamowien malejaco.

	-- Sprawdz ilu klientow przypisano do każdego decyla.
	
-- ----------------------------------------------------------------------
-- | Customer_name      | CustomerID | order_cnt | decile_total_orders |
-- ----------------------------------------------------------------------
-- | Save-a-lot Markets | SAVEA      | 31        | 1                    |
-- | ...                | ...        | ...       | ...                  |
-- ----------------------------------------------------------------------

-- 91 rows


SELECT
	c.CompanyName as Customer_name
	,c.CustomerID
	,count(o.OrderID) as order_cnt
	,NTILE(10) OVER(ORDER BY count(o.OrderID) desc) as decile_total_orders
FROM Customers c
LEFT JOIN Orders o on c.CustomerID = o.CustomerID
GROUP BY
	c.CompanyName
	,c.CustomerID
ORDER BY
	count(o.OrderID) desc
;	


-- 10 rows

SELECT
	a.decile_total_orders
	,count(*)
FROM
	(
	SELECT
		c.CompanyName as Customer_name
		,c.CustomerID
		,count(o.OrderID) as order_cnt
		,NTILE(10) OVER(ORDER BY count(distinct o.OrderID) desc) as decile_total_orders
	FROM Customers c
	LEFT JOIN Orders o on c.CustomerID = o.CustomerID
	GROUP BY
		c.CompanyName
		,c.CustomerID
	) a
GROUP BY
	a.decile_total_orders
;	


-- 4. Utworz tabele zawierajaca ID klienta, ID pracownika obslugujacego dane zamowienie klienta
	-- i ID pracownika obslugujacego poprzednie i nastepne zamowienie.

SELECT
	o.CustomerID
	,o.EmployeeID
	,LAG(o.EmployeeID) OVER (PARTITION BY o.CustomerID ORDER BY o.OrderDate asc) as prev_employeeID
	,LEAD(o.EmployeeID) OVER (PARTITION BY o.CustomerID ORDER BY o.OrderDate asc) as fol_employeeID
FROM Orders o
ORDER BY
	o.CustomerID
	,o.OrderDate
--OFFSET 3 rows
--FETCH NEXT 3 ROWS ONLY
;



-- 5. Przygotuj tabele pokazujaca minimalna, srednia i maksymalna wartosc zamowienia dla kazdego decyla,
	-- gdzie decyle wyznaczono na podstawie wartosci zamowienia.

-- -----------------------------------------------------------------------------------
-- | decile_number | min_order_value | avg_order_value | max_order_value | order_cnt |
-- -----------------------------------------------------------------------------------
-- | 1             | 1368,00         | 2726,4458       | 15810,00        | 216       |
-- | ...           | ...             | ...             | ...             | ...       |
-- -----------------------------------------------------------------------------------



SELECT
	d.decile_number
	,min(d.order_value) as min_order_value
	,avg(d.order_value) as avg_order_value
	,max(d.order_value) as max_order_value
	,count(*) as order_cnt
FROM
(
SELECT
	o.OrderID
	,od.UnitPrice * od.Quantity as order_value
	,NTILE(10) OVER(ORDER BY od.UnitPrice * od.Quantity desc) decile_number
FROM Orders o
INNER JOIN [Order Details] od on o.OrderID = od.OrderID
) d
GROUP BY
	d.decile_number
;


-- 5a. Dodaj do powyzszego zestawienia liczbe unikalnych klientow. w ktorym decylu jest najmniej, a w ktorym najwiecej klientow?

SELECT
	d.decile_number
	,min(d.order_value) as min_order_value
	,avg(d.order_value) as avg_order_value
	,max(d.order_value) as max_order_value
	,count(*) as order_cnt
	,count(distinct d.CustomerID) as customer_cnt
FROM
(
SELECT
	o.OrderID
	,o.CustomerID
	,od.UnitPrice * od.Quantity as order_value
	,NTILE(10) OVER(ORDER BY od.UnitPrice * od.Quantity desc) decile_number
FROM Orders o
INNER JOIN [Order Details] od on o.OrderID = od.OrderID
) d
GROUP BY
	d.decile_number
ORDER BY
	count(distinct d.CustomerID) desc
;
 

-- 6. Na podstawie tabeli z zamowieniami przygotuj liste pracownikow i klientow (Nazwisko i imie pracownika, nazwa firmy),
	-- oraz przypisanie do jednej z pieciu grup klientow danego pracownika (wyznaczonych na podstawie liczby zamowien).

-- ---------------------------------------------------------------------------
-- | LastName | FirstName | CompanyName        | quantile_number | order_cnt | 
-- ---------------------------------------------------------------------------
-- | Davolio  | Nancy     | Save-a-lot Markets | 1               | 6         |
-- | ...      | ...       | ...                | ...             | ...       |
-- ---------------------------------------------------------------------------
	-- 464 rows
	
SELECT
	e.LastName
	,e.FirstName
	,c.CompanyName
	,NTILE(5) OVER(PARTITION BY t.EmployeeID ORDER BY t.order_cnt desc) quantile_number
	,t.order_cnt
FROM
	(
	SELECT
		o.EmployeeID
		,o.CustomerID
		,count(*) as order_cnt
	FROM Orders o
	GROUP BY
		o.EmployeeID
		,o.CustomerID
	) t
LEFT JOIN Employees e on t.EmployeeID = e.EmployeeID
LEFT JOIN Customers c on t.CustomerID = c.CustomerID
;			



-- 7. Przygotuj tabele z nazwą klienta, ID i data zamowienia, liczba zamowionych produktow 
	--oraz liczbe produktow z poprzedniego zamowienia.

-- --------------------------------------------------------------------------------------
-- | CompanyName         | OrderID | Order_date | prod_ordered | prev_order_product_cnt |
-- --------------------------------------------------------------------------------------
-- | Alfreds Futterkiste | 11011   | 1998-04-09 | 2            | 2                      |
-- | ...                 | ...     | ...        | ...          | ...                    |
-- --------------------------------------------------------------------------------------
	
	
SELECT
	c.CompanyName
	,o.OrderID
	,format(o.OrderDate, 'yyyy-MM-dd') as Order_date
	,count(distinct od.ProductID) as prod_ordered
	,LEAD(count(distinct od.ProductID)) OVER(PARTITION BY c.CompanyName ORDER BY o.OrderDate desc) as prev_order_product_cnt
FROM Orders o
LEFT JOIN [Order Details] od on o.OrderID = od.OrderID
LEFT JOIN Customers c on o.CustomerID = c.CustomerID
GROUP BY
	c.CompanyName
	,o.OrderID
	,o.OrderDate
;


-- 8. Z tabeli Products wybierz wiersze, ktore dotycza produktow dostarczanych przez 3 dostawcow oferujacych najwyzsze ceny.



SELECT
	*
FROM Products p
WHERE EXISTS
	(
	SELECT
		t.SupplierID	-- NULL
	FROM
		(	
		select
			p.SupplierID
			--,max(p.UnitPrice) as cena_max	-- do sprawdzenia poprawnosci
			,RANK() OVER (ORDER BY max(p.UnitPrice) desc) as supplier_rank
		from Products p
		group by p.SupplierID
		) t
	WHERE t.supplier_rank <= 3
	and t.SupplierID = p.SupplierID
	) 
;



-- 9. Wyswietl informacje o pracownikach, ktorzy obslugiwali zamowienia zlozone od maja 1998 roku. Uzyj klauzuli EXISTS.

SELECT
	*
FROM Employees e
WHERE EXISTS
	(
	SELECT
		NULL
	FROM Orders o
	WHERE o.OrderDate >= '1998-05-01'
	and e.EmployeeID = o.EmployeeID
	) 
;

