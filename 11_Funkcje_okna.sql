---------------------------------------
--  FUNKCJE OKIENKOWE i PODZAPYTANIA --
---------------------------------------

-----------------
-- I.SKLADNIA: -- 	--> slajdy o funkcjach okna
-----------------

use Northwind
GO



-- PODZAPYTANIA wykorzystujemy, gdy:

	-- a. tworzymy tabele na ktorej pracujemy

SELECT
	max(stock_prod_cnt)
FROM -- tabela z iloscia danego produktu w magazynie
	(
	SELECT
		p.ProductID
		,sum(p.UnitsInStock ) stock_prod_cnt
	FROM Products p
	group by
		p.ProductID
	) t
;

	-- b. tworzymy tabele, do ktorej sie laczymy 
		-- Przydatne, jesli laczenie do calej tabeli jest zbyt ciezkie. Dzieki wybraniu potrzebnych kolumn i wierszy mozemy 
		-- przyspieszyc realizacje zapytania.

SELECT
	s.CompanyName
	,t.stock_prod_cnt
FROM Suppliers s
INNER JOIN	-- tabela z zestawieniem dostawcow i ilosci produktow w magazynie. 
	(
	SELECT
		p.SupplierID
		,sum(p.UnitsInStock) stock_prod_cnt
	FROM Products p
	group by
		p.SupplierID
	) t on s.SupplierID = t.SupplierID and t.stock_prod_cnt >= 150 -- pokazujemy dostawcow, ktorych produktow jest w magazynie wiecej niz 150
;	


	-- c. tworzymy tabele, wedlug ktorej filtrujemy wartosci, ale nie potrzebujemy jej wynikow w select
	
SELECT
	s.SupplierID
	,s.CompanyName
FROM Suppliers s
WHERE s.SupplierID in
	-- tabela z ID dostawcow, ktorych produkty znajduja sie w magazynie w ilosci > 80 
	(
	SELECT 
		p.SupplierID
	FROM Products p
	WHERE p.UnitsInStock >= 100
	) 
;
	



-- CWICZENIA


--1. Utworz zestawienie klientow. Podaj liczbe wszystkich zamowien klienta oraz wszystkich klinetow, 
	--a takze udzial jaki dany klient mial w zamowieniach. Mowimy o zamowieniach z 1997 roku.


	-- 1 wersja z funkcja okna
	
SELECT distinct 
	c.CompanyName
	,c.Country
	,c.City
	,SUM(od.Quantity) OVER (PARTITION BY c.CompanyName) as order_quantity
	
		-- funkcje okienkowe: liczba wszystkich zamowien i udzial 
	,SUM(od.Quantity) OVER() as total_orders
	
		-- funkcja cast jest potrzebna aby zmienic typ danych. W przeciwnym wypadku mamy dzielenie INT przez INT, co daje nam INT
	,SUM( cast(od.Quantity as decimal(19,2) )) OVER (PARTITION BY c.CompanyName) / ( SUM(od.Quantity) OVER () ) * 100 as share_in_orders
	
FROM Customers c
	LEFT JOIN Orders o on c.CustomerID = o.CustomerID and o.OrderDate between '1997-01-01' and '1997-12-31'
	LEFT JOIN [Order Details] od on o.OrderID = od.OrderID 

-- niepotrzebny GROUP BY
	
ORDER BY
	c.CompanyName
;


-- 2 wersja z podzapytaniem
SELECT
	t.*
	,t2.total_order_quantity
	,cast(t.order_quantity as decimal(19,2)) / (t2.total_order_quantity) * 100 as share_in_orders
FROM
	-- Pierwsza tabela z wynikami per klient
	(
	SELECT
		c.CompanyName
		,c.City
		,c.Country
		,SUM(od.Quantity) as order_quantity
	FROM Customers c
	LEFT JOIN Orders o on c.CustomerID = o.CustomerID and o.OrderDate between '1997-01-01' and '1997-12-31'
	LEFT JOIN [Order Details] od on o.OrderID = od.OrderID 
	group by
		c.CompanyName
		,c.City
		,c.Country
	) t
	-- Druga tabela z calkowita liczba zamowien
	,(
	SELECT
		SUM(od.Quantity) as total_order_quantity
	FROM Orders o 
	LEFT JOIN [Order Details] od on o.OrderID = od.OrderID 
	WHERE 1=1
		and o.OrderDate between '1997-01-01' and '1997-12-31'
	) t2
ORDER BY
	t.CompanyName
;





-- 2. Zmodyfikuj zapytanie z poprzedniego zadania tak, aby pokazywalo udzial klienta w zamowieniach kraju, z ktorego pochodzi.

	-- Pierwsza wersja, z funkcja okna

SELECT distinct 
	c.CompanyName
	,c.Country
	,c.City
	,SUM(od.Quantity) OVER (PARTITION BY c.CompanyName) as order_quantity
	-- funkcje okienkowe: liczba wszystkich zamowien i udzial 
	,SUM(od.Quantity) OVER(PARTITION BY c.Country) as total_country_orders
	-- funkcja cast jest potrzebna aby zmienic typ danych. W przeciwnym wypadku mamy dzielenie INT przez INT, co daje nam INT
	,SUM( cast(od.Quantity as decimal(19,2) )) OVER (PARTITION BY c.CompanyName) / ( SUM(od.Quantity) OVER (PARTITION BY c.Country) ) * 100 as share_in_orders
FROM Customers c
	LEFT JOIN Orders o on c.CustomerID = o.CustomerID and o.OrderDate between '1997-01-01' and '1997-12-31'
	LEFT JOIN [Order Details] od on o.OrderID = od.OrderID 
ORDER BY
	c.Country
;



	-- 2 wersja z podzapytaniem 
	
SELECT
	t.*
	,t2.total_country_quantity
	,cast(t.order_quantity as decimal(19,2)) / (t2.total_country_quantity) * 100 as share_in_orders
FROM
	-- Pierwsza tabela z wynikami per klient
	(
	SELECT
		c.CompanyName
		,c.City
		,c.Country
		,SUM(od.Quantity) as order_quantity
	FROM Customers c
	LEFT JOIN Orders o on c.CustomerID = o.CustomerID and o.OrderDate between '1997-01-01' and '1997-12-31'
	LEFT JOIN [Order Details] od on o.OrderID = od.OrderID 
	group by
		c.CompanyName
		,c.City
		,c.Country
	) t
	-- Druga tabela z calkowita liczba zamowien
LEFT JOIN 
	(
	SELECT
		c.Country
		,SUM(od.Quantity) as total_country_quantity
	FROM Customers c
	LEFT JOIN Orders o on c.CustomerID = o.CustomerID and o.OrderDate between '1997-01-01' and '1997-12-31'
	LEFT JOIN [Order Details] od on o.OrderID = od.OrderID 
	GROUP BY
		c.Country
	) t2 on t.Country = t2.Country
ORDER BY
	t.Country
;



--3. Przygotuj zestawienie zawierajace nazwe produktu, ID kategorii, wartosci danego produktu w magazynie, 
	-- wartosc produktow danej kategorii w magazynie, wartosc wszystkich produktow w magazynie oraz
	-- udzial wartosci stocku danego produktu w kategorii oraz w wartosci wszystkich produktow w magazynie.
	
-- -----------------------------------------------------------------------------------------------------------------------------------------
-- | ProductName | CategoryID | stock_value | category_stock_value | whole_stock_value | shr_in_cat_stock_value | shr_in_whole_stock_value |
-- -----------------------------------------------------------------------------------------------------------------------------------------
-- | Chai        | 1          | 702.00      | 12480.25             | 74050.85          | 5.62                   | 0.94                     |
-- | ...         | ...        | ...         | ...                  | ...               | ...                    | ...                      |  
-- -----------------------------------------------------------------------------------------------------------------------------------------



SELECT
	p.ProductName
	,p.CategoryID
	-- wartosci nominalne
	,SUM(p.UnitPrice * p.UnitsInStock) OVER (PARTITION BY p.ProductName) as stock_value
	,SUM(p.UnitPrice * p.UnitsInStock) OVER (PARTITION BY p.CategoryID) as category_stock_value
	,SUM(p.UnitPrice * p.UnitsInStock) OVER () as whole_stock_value
	-- wartosci procentowe
	,SUM(p.UnitPrice * p.UnitsInStock) OVER (PARTITION BY p.ProductName) / 
		SUM(p.UnitPrice * p.UnitsInStock) OVER (PARTITION BY p.CategoryID) * 100 as shr_in_cat_stock_value
	,SUM(p.UnitPrice * p.UnitsInStock) OVER (PARTITION BY p.ProductName) / 
		SUM(p.UnitPrice * p.UnitsInStock) OVER () * 100 as shr_in_whole_stock_value
FROM Products p
;




-- 4. Przygotuj ranking klientow według liczby zamowien zlozonych w roku 1997. Ranking w całej liscie oraz w ramach kraju klienta.
	-- Czy sa klienci zajmujacy miejsce ex aequo? Gdzie w rankingu sa klienci bez zamowien? 
	-- Jaka jest roznica miedzy RANK() a DENSE_RANK()?

-- ------------------------------------------------------------------------------------------------------------------------------------------
-- | CompanyName | City | Country | order_quantity | customer_country_ranking | customer_ranking | customer_ranking_dense | total_row_count |
-- ------------------------------------------------------------------------------------------------------------------------------------------


SELECT
	c.CompanyName
	,c.City
	,c.Country
	,SUM(od.Quantity) as order_quantity
	-- ranking w ramach danego kraju
	,RANK() OVER(PARTITION BY c.Country order by SUM(od.Quantity) desc) as customer_country_ranking
	-- ranking w ramach calej bazy klientow
	,RANK() OVER(order by SUM(od.Quantity) desc) as customer_ranking -- miejsca ex aequo, numeracja z pominieciem "powtorzonych" wierszy 
	,DENSE_RANK() OVER(order by SUM(od.Quantity) desc) as customer_ranking_dense  -- miejsca ex aequo, numeracja ciagla
	,ROW_NUMBER() OVER(order by SUM(od.Quantity) desc /*, c.Country asc*/) as total_row_count -- kazdy wiersz dostaje osobny numer
FROM Customers c
-- tabele dotyczace zamowien
LEFT JOIN Orders o on c.CustomerID = o.CustomerID and o.OrderDate between '1997-01-01' and '1997-12-31'
LEFT JOIN [Order Details] od on o.OrderID = od.OrderID
group by
	c.CompanyName
	,c.City
	,c.Country
ORDER BY
	ROW_NUMBER() OVER(order by SUM(od.Quantity) desc) asc
;





--MOJA NOTATKA
--	,RANK() OVER(PARTITION BY c.Country order by isnull(SUM(od.Quantity),0) asc) as customer_country_ranking



-- 5. Zdefiniowane są następujące grupy kategorii produktów:
		-- słodycze i napoje: categoryID 1 i 3
		-- mięso, nabiał i ryby: cateogy ID 4, 6, 8
		-- pozostałe.

		
	-- Przygotuj listę produktów z przypisaniem grupy kategorii produktu oraz oznaczeniem czy produkt jest premium czy non-premium.
	-- Przyjmij, że produkty premium należą do kategorii mięso,nabiał,ryby i są dostarczane przez top3 suppierów o najwyższych cenach maksymalnych
	-- lub należą do kategorii słodycze i napoje (bez względu na dostawcę).

-- 77 rows


select
	p.ProductName
	,case when p.CategoryID in (1, 3) then 'slodycze_napoje'
		when p.CategoryID in (4, 6, 8) then 'mieso_nabial_ryby'
		else 'pozostale'
		end as kategoria_produktu
	,case when p.CategoryID in (1,3) then 'premium' 
		when p.CategoryID in (4, 6, 8) and ps.SupplierID is not NULL then 'premium'
		else 'non-premium'
		end as product_type
	--,p.CategoryID 	-- do sprawdzenia poprawnosci kategoryzacji
	--,p.SupplierID	-- do sprawdzenia poprawnosci kategoryzacji
from Products p
-- podzapytanie z ID
LEFT JOIN 
	(
	select
	p.SupplierID
		--,max(p.UnitPrice) as cena_max	-- do sprawdzenia poprawnosci
		,RANK() OVER (ORDER BY max(p.UnitPrice) desc) as supplier_rank
	from Products p
	group by p.SupplierID
	) ps on p.SupplierID = ps.SupplierID and ps.supplier_rank <= 3 --w laczeniu od razu ograniczamy tabele do 3 pierwszych miejsc w rankingu 
	-- warto sprawdzic samo podzapytanie zeby sprawdzic jak wyglada ranking
;


-- 6. Przygotuj tabele prezentujace dostawcow:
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



-- 7. Polacz tabele z zadania powyzej aby stanowily jedna tabele ze wszystkimi kolumnami. Dodaj flage, wskazujaca czy dany
	-- dostawca jest leaderem w kraju / kategorii / kraju i kategorii / nie jest leaderem


SELECT 
	s.Country
	,s.City
	,s.CompanyName
	,cat.CategoryName
	,COUNT(distinct p.ProductID) as product_cnt
	,DENSE_RANK() OVER(PARTITION BY cat.CategoryName ORDER BY COUNT(distinct p.ProductID) desc) category_rank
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