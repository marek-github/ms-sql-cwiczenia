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






-- 2. Polacz tabele z zadania powyzej aby stanowily jedna tabele ze wszystkimi kolumnami. Dodaj flage, wskazujaca czy dany
	-- dostawca jest leaderem w kraju / kategorii / kraju i kategorii / nie jest leaderem



	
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
	
-- ROZWIAZANIE 2 CZESCI





-- 4. Utworz tabele zawierajaca ID klienta, ID pracownika obslugujacego dane zamowienie klienta
	-- i ID pracownika obslugujacego poprzednie i nastepne zamowienie.

SELECT
	o.CustomerID
	,o.EmployeeID
	,LAG(o.EmployeeID) OVER (PARTITION BY o.CustomerID ORDER BY o.OrderDate asc) as prev_employee
	,LEAD(o.EmployeeID) OVER (PARTITION BY o.CustomerID ORDER BY o.OrderDate asc) as fol_employeeD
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





-- 5a. Dodaj do powyzszego zestawienia liczbe unikalnych klientow. w ktorym decylu jest najmniej, a w ktorym najwiecej klientow?


 

-- 6. Na podstawie tabeli z zamowieniami przygotuj liste pracownikow i klientow (Nazwisko i imie pracownika, nazwa firmy),
	-- oraz przypisanie do jednej z pieciu grup klientow danego pracownika (wyznaczonych na podstawie liczby zamowien).

-- ---------------------------------------------------------------------------
-- | LastName | FirstName | CompanyName        | quantile_number | order_cnt | 
-- ---------------------------------------------------------------------------
-- | Davolio  | Nancy     | Save-a-lot Markets | 1               | 6         |
-- | ...      | ...       | ...                | ...             | ...       |
-- ---------------------------------------------------------------------------
	-- 464 rows
	
			



-- 7. Przygotuj tabele z nazwą klienta, ID i data zamowienia, liczba zamowionych produktow 
	--oraz liczbe produktow z poprzedniego zamowienia.

-- --------------------------------------------------------------------------------------
-- | CompanyName         | OrderID | Order_date | prod_ordered | prev_order_product_cnt |
-- --------------------------------------------------------------------------------------
-- | Alfreds Futterkiste | 11011   | 1998-04-09 | 2            | 2                      |
-- | ...                 | ...     | ...        | ...          | ...                    |
-- --------------------------------------------------------------------------------------
	
	-- 830 rows


	
	
-- 8. Z tabeli Products wybierz wiersze, ktore dotycza produktow dostarczanych przez 3 dostawcow oferujacych najwyzsze ceny.

SELECT
	*
FROM Products p
WHERE EXISTS
	(
	SELECT
		t.SupplierID -- NULL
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
