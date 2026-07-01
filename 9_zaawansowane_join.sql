------------------------------
--  LACZENIA TABEL - JOINy  --
------------------------------

-----------------
-- I.SKLADNIA: -- 	--> slajdy
-----------------


use Northwind
GO

-- CWICZENIA (przyjmijmy, ze kolejnosc laczenia tabel ma znaczenie, jesli ma to wplyw na wynik koncowy)

-- 1. Przygotuj liste produktow z nazwa ich dostawcow (ID i nazwa produktu i suppliera).

--  ---------------------------------------------------------
--  | ProductID | ProductName | SupplierID | Supplier_name  |
--  ---------------------------------------------------------
--  | 1         | Chai        | 1          | Exotic Liquids |
--  | 2         | Chang       | 1          | Exotic Liquids |
--  |...        | ...         | ...        | ...            |
--  ---------------------------------------------------------

select 
	p.ProductID
	,p.ProductName
	,p.SupplierID
	,s.CompanyName
from Products p
left join Suppliers s on p.SupplierID = s.SupplierID
;



-- 2. Przygotuj zestawienie dostawcow z liczba produktow, ktore oferuja.

--  -----------------------------------------------
--  | SupplierID | CompanyName    | product_count |
--  -----------------------------------------------
--  | 1          | Exotic Liquids | 3             |
--  | ...        | ...            | ...           | 
--  -----------------------------------------------

select 
	s.SupplierID
	,s.CompanyName
	,count(distinct p.ProductID) as product_count
from Suppliers s
left join Products p on s.SupplierID = p.SupplierID
group by
	s.SupplierID
	,s.CompanyName
;



-- 3. Przygotuj zestawienie pokazujace ID, nazwisko, imie pracownika oraz region (z tabeli Region). Podpowiedz: do tabeli Region nalezy sie polaczyc przez 2 inne tabele.

--  ---------------------------------------------------------
--  | EmployeeID | LastName | FirstName | RegionDescription |
--  ---------------------------------------------------------
--  | 1          | Daviolo  | Nancy     | Eastern           |
--  |...         | ...      | ...       | ...               |
--  ---------------------------------------------------------


select distinct 
	e.EmployeeID
	,e.LastName
	,e.FirstName  
	,r.RegionDescription
from Employees e
left join EmployeeTerritories et on e.EmployeeID = et.EmployeeID
left join Territories t on et.TerritoryID = t.TerritoryID
left join Region r on t.RegionID = r.RegionID
;



-- 4. Utworz zestawienie zamowien zawierajace:
	-- ID zamowienia
	-- ID klienta
	-- date zamowienia (mozliwie bez godziny*)
	-- ID produktu
	-- ilosc/liczbe zamowionego produktu
	-- ilosc/liczbe produktu w magazynie
	-- ID i nazwe dostawcy
	-- oznaczenie czy w magazynie jest wystarczajaca ilosc produktu czy nie.

--  ---------------------------------------------------------------------------------------------------------------------------------------
--  | OrderID | CustomerID | Order_date | ProductID    | Quantity | UnitsInStock | SupplierID | CompanyName    | stock_status             |
--  ---------------------------------------------------------------------------------------------------------------------------------------
--  | 10248   | VINET      | 1996-07-04 | 11           | 12       | 22           | 5          | Cooperativa... | enough_quantity_in_stock |
--  |...      | ...        | ...        | ...          | ...      | ...          | ...        | ...            | ...                      |
--  ---------------------------------------------------------------------------------------------------------------------------------------


select 
	o.OrderID
	,o.CustomerID
	,format(o.OrderDate, 'yyyy-MM-dd') as Order_date
	,od.ProductID
	,od.Quantity
	,p.UnitsInStock
	,s.SupplierID
	,s.CompanyName
	,case when od.Quantity <= p.UnitsInStock then 'enough_quantity_in_stock'
		else 'lack_of_stock'
		end as stock_status
from Orders o
left join [Order Details] od on o.OrderID = od.OrderID
left join Products p on od.ProductID = p.ProductID
left join Suppliers s on p.SupplierID = s.SupplierID
--where od.Quantity > p.UnitsInStock -- filtrowanie zamowien, dla ktorych nie wa wystarczajacej ilosci produktow w magazynie
;




-- 5. Ponizsze zapytania prezentuja liste ID niedostarczonych zamowien, gdzie zamiowiona ilosc przekracza 50. Dlaczego nie zwracaja tego samego wyniku?

select distinct
	o.OrderID
from Orders o
left join [Order Details] od on o.OrderID = od.OrderID and od.Quantity > 50
where 1=1
	and o.ShippedDate is NULL
;


select distinct
	o.OrderID
from Orders o
left join [Order Details] od on o.OrderID = od.OrderID
where 1=1
	and od.Quantity > 50
	and o.ShippedDate is NULL
;

	-- Odpowiedz: pierwsze zapytanie jest LEFT JOINem tabeli juz ograniczonej do zamowien o wielkosci powyzej 50 
		-- (czyli pokazuje tez zamowienia, gdzie LEFT JOIN zwraca NULL, co z kolei oznacza, ze zapytanie zwraca wszystkie zamowienia jeszcze niedostarczone).
		-- Drugie zapytanie najpierw laczy tabele, potem filtruje wiersze gdzie liczba zamowien przekracza 50.
		
		-- Rozwiazanie pierwszego typu jest wykorzystywane jesli tabele mapujace sa historyzowane, tzn. sa tam nie tylko aktualne wartosci ale tez poprzednie.
		-- Dzieki specjalnej kolumnie, w ktorej jest oznaczenie czy jest to aktualnie obowiazujacy wiersz w tabeli mapujacej, mozemy zrobic poprawne laczenie, bez multiplikacji wierszy
		-- a jednoczesnie zatrzymac wiersze ktore nie zostaly zmapowane (po polaczeniu sa NULLe zamiast wartosci z tabeli mapujacej).
		


		
-- 6. Utworz liste klientow (nazwa i miasto) z wielkoscia zlozonych przez nich zamowien, wedlug kategorii produktow. 
	--Uszereguj liste wedlug nazwy firmy (rosnaco) oraz wielkosci zamowien (malejaco). Czy są klienci, którzy niczego nie zamówili?

--  -----------------------------------------------------------
--  | CompanyName  | City   | CategoryName | ordered_quantity |
--  -----------------------------------------------------------
--  | Alfreds F... | Berlin | Condiments   | 44               |
--  |...           | ...    | ...          | ...              |
--  -----------------------------------------------------------	
	
	
SELECT
	c.CompanyName
	,c.City
	,cat.CategoryName
	,SUM(od.Quantity) as ordered_quantity
FROM Orders o
FULL JOIN Customers c on o.CustomerID = c.CustomerID
LEFT JOIN [Order Details] od on o.OrderID = od.OrderID
LEFT JOIN Products p on od.ProductID = p.ProductID
LEFT JOIN Categories cat on p.CategoryID = cat.CategoryID
GROUP BY
	c.CompanyName
	,c.City
	,cat.CategoryName
ORDER BY
	c.CompanyName asc		
	,SUM(od.Quantity) desc	
;		
	

-- 7. Utworz tabele prezentujaca dane pracownika (ID, imie, nazwisko) oraz ilosc zamowionych produktow w zaleznosci od kategorii. 
	-- Kategorie sa zdefiniowane jak ponizej (jak na pierwszych zajeciach)
	-- Dla kazdej kategorii zaprezentuj wynik w osobnej kolumnie.

	-- Zdefiniowane są następujące grupy kategorii produktów:
		-- słodycze i napoje: categoryID 1 i 3
		-- mięso, nabiał i ryby: cateogy ID 4, 6, 8
		-- pozostałe.

--  ------------------------------------------------------------------------------------------------------------------------------------------
--  | EmployeeID | LastName | FirstName | slodycze_napoje_ordered_quantity | mieso_nabial_ryby_ordered_quantity | pozostale_ordered_quantity |
--  ------------------------------------------------------------------------------------------------------------------------------------------
--  | 1          | Davolio  | Nancy     | 2940                             | 3307                               | 1565                       | 
--  |...         | ...      | ...       | ...                              | ...                                | ...                        |
--  ------------------------------------------------------------------------------------------------------------------------------------------


		
		
select 
	o.EmployeeID
	,e.LastName
	,e.FirstName
	,sum(case when p.CategoryID in (1, 3) then od.Quantity else 0 end) as slodycze_napoje_ordered_quantity
	,sum(case when p.CategoryID in (4, 6, 8) then od.Quantity else 0 end) as mieso_nabial_ryby_ordered_quantity
	,sum(case when p.CategoryID not in (1,3,4,6,8) then od.Quantity else 0 end) as pozostale_ordered_quantity
from Orders o 
left join [Order Details] od on o.OrderID = od.OrderID
left join Products p on od.ProductID = p.ProductID
left join Employees e on o.EmployeeID = e.EmployeeID
group by
	o.EmployeeID	
	,e.LastName
	,e.FirstName
order by
	o.EmployeeID asc
;


-- 7a. Do tabeli z zadania 7 dodaj region, za ktory jest odpowiedzialny dany pracownik

--  --------------------------------------------------------------------------------------------------------------------------------------------------------------
--  | EmployeeID | LastName | FirstName | RegionDescription | slodycze_napoje_ordered_quantity | mieso_nabial_ryby_ordered_quantity | pozostale_ordered_quantity |
--  --------------------------------------------------------------------------------------------------------------------------------------------------------------
--  | 1          | Davolio  | Nancy     | Eastern           | 2940                             | 3307                               | 1565                       | 
--  |...         | ...      | ...       | ...               | ...                              | ...                                | ...                        |
--  --------------------------------------------------------------------------------------------------------------------------------------------------------------



-- UWAGA - niepoprawna wersja w joinami
select 
	o.EmployeeID
	,e.LastName
	,e.FirstName
	,r.RegionDescription
	,sum(case when p.CategoryID in (1, 3) then od.Quantity else 0 end) as slodycze_napoje_ordered_quantity
	,sum(case when p.CategoryID in (4, 6, 8) then od.Quantity else 0 end) as mieso_nabial_ryby_ordered_quantity
	,sum(case when p.CategoryID not in (1,3,4,6,8) then od.Quantity else 0 end) as pozostale_ordered_quantity
from Orders o 
	-- joiny dotyczace zamowien
left join [Order Details] od on o.OrderID = od.OrderID
left join Products p on od.ProductID = p.ProductID
	-- joiny dotyczace informacji o pracownikach
left join Employees e on o.EmployeeID = e.EmployeeID
left join EmployeeTerritories et on e.EmployeeID = et.EmployeeID
left join Territories t on et.TerritoryID = t.TerritoryID
left join Region r on t.RegionID = r.RegionID
group by
	o.EmployeeID	
	,e.LastName
	,e.FirstName
	,r.RegionDescription
order by
	o.EmployeeID asc
	,sum(od.Quantity) desc
;

-- zastosowanie polaczen przed dodatkowe tabele spowodowalo zmultiplikowanie wierszy, a przez to zwielokrotnienie liczby zamowień oraz zamowionych produktow. Dlaczego?
-- Jesli jeden pracownik jest przypisany do np. 2 terytoriow, to wszystkie wiersze sa pokazane 2 razy, rowniez te z innych polaczonych tabel.
-- Innymi slowy widzimy 2 razy wiersz z kolumnami ze wszystkich tabel, gdzie wszystkie wartosci sa takie same, tylko terytoria sa rozne.
-- Dlatego widzimy sume zamowionych produktow zwielokrotniona tyle razy, do ilu terytoriow jest przypisany pracownik 
-- (porownaj z wartosciami w tabeli z zadania 7 i z liczba przypisanych terytoriow per pracownik).


-- Tabela pokazuje liczbe terytoriow, do ktorych przypisany jest pracownik
select 
	et.EmployeeID
	,count(et.TerritoryID) as employee_territories
from EmployeeTerritories et 
group by
	et.EmployeeID	
;



-- Dlatego zamiast laczyc sie do tabeli Region przez wiele posrednich tabel, zrobimy JOIN do podzapytania, w ktorym utworzymy liste unikalnych wierszy pracownik-region.

select 
	o.EmployeeID
	,eext.LastName
	,eext.FirstName
	,eext.RegionDescription
	,sum(case when p.CategoryID in (1, 3) then od.Quantity else 0 end) as slodycze_napoje_ordered_quantity
	,sum(case when p.CategoryID in (4, 6, 8) then od.Quantity else 0 end) as mieso_nabial_ryby_ordered_quantity
	,sum(case when p.CategoryID not in (1,3,4,6,8) then od.Quantity else 0 end) as pozostale_ordered_quantity
from Orders o 
	-- joiny dotyczace zamowien
left join [Order Details] od on o.OrderID = od.OrderID
left join Products p on od.ProductID = p.ProductID
	-- join do tabeli z informacjami o pracownikach
left join 
	(
	select distinct -- uwaga! Zapytanie bez DISTINCT bedzie nadal zwracalo zwielokrotnione wartosci.
		e.EmployeeID
		,e.LastName
		,e.FirstName  
		,r.RegionDescription
	from Employees e
	left join EmployeeTerritories et on e.EmployeeID = et.EmployeeID
	left join Territories t on et.TerritoryID = t.TerritoryID
	left join Region r on t.RegionID = r.RegionID
	) eext on o.EmployeeID = eext.EmployeeID
group by
	o.EmployeeID	
	,eext.LastName
	,eext.FirstName
	,eext.RegionDescription
order by
	o.EmployeeID asc
	,sum(od.Quantity) desc
;



-- 8. Jaka jest wartość wszystkich zniżek jakie dostali poszczególni klienci a jaki to procent wartości zamówień? 
	--Który klient uzyskał największą wartość zniżek (wartość monetarna)? Który klient uzyskał największy udział zniżek w wartości zamówień (procent)?

--  ---------------------------------------------------------------------------------
--  | Country  | CompanyName        | invoiced_amt | discounts_amt | discounts_perc |
--  ---------------------------------------------------------------------------------
--  | USA      | Save-a-lot Markets | 104361,...   | 11311,...     | 9,778...       |  <-- TOP1 wg wartosci nominalnej
--  |...       | ...                | ...          | ...           | ...            |
--  ---------------------------------------------------------------------------------


--  ----------------------------------------------------------------------------------------
--  | Country  | CompanyName               | invoiced_amt | discounts_amt | discounts_perc |
--  ----------------------------------------------------------------------------------------
--  | Spain    | Bolido Comidas preparadas | 4232,...     | 1064,...     | 20,10 ...       | <-- TOP1 wg wartosci procentowej
--  |...       | ...                       | ...          | ...           | ...            |
--  ----------------------------------------------------------------------------------------
	
	
SELECT
	c.Country	
	,c.CompanyName
	,SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) as invoice_amt
	,SUM(od.Quantity * od.UnitPrice * od.Discount) as discount_amt
	,SUM(od.Quantity * od.UnitPrice * od.Discount) / SUM(od.Quantity * od.UnitPrice) * 100 as discount_perc
FROM Customers c
LEFT JOIN Orders o on c.CustomerID = o.CustomerID
LEFT JOIN [Order Details] od on o.OrderID = od.OrderID
GROUP BY
	c.Country	
	,c.CompanyName
ORDER BY
	SUM(od.Quantity * od.UnitPrice * od.Discount) desc		-- szeregowanie według monetarnej wartosci zniżek
	--SUM(od.Quantity * od.UnitPrice * od.Discount) / SUM(od.Quantity * od.UnitPrice) desc		-- szeregowanie wedlug procentowej wartosci znizek
;



-- 9. Ilu produktów w danej kategorii nie jesteśmy w stanie obejrzeć na stronie internetowej dostawcy (brak strony w bazie)?
		-- Uszereguj kategorie malejąco według liczby produktów.

-- --------------------------------
-- | CategoryName | product_count |
-- --------------------------------
-- | Confections  | 13            |
-- | ...          | ...           |
-- --------------------------------


SELECT
	cat.CategoryName
	,count(distinct p.ProductID) as product_count
FROM Products p
FULL JOIN Categories cat on p.CategoryID = cat.CategoryID
LEFT JOIN Suppliers s on p.SupplierID = s.SupplierID
WHERE s.HomePage is NULL
GROUP BY
	cat.CategoryName
ORDER BY
	count(distinct p.ProductID) desc
;

-- LUB

SELECT
	c.CategoryName
	,count(distinct p.ProductID) as prod_cnt
FROM Products p 
FULL JOIN Categories c on p.CategoryID = c.CategoryID
INNER JOIN Suppliers s on p.SupplierID = s.SupplierID and s.HomePage is NULL -- dzieki zastosowaniu INNER JOIN mozemy uzyc polaczenia do juz ograniczonej filtrem tabeli
GROUP BY
	c.CategoryName
ORDER BY
	count(distinct p.ProductID)	desc
;
