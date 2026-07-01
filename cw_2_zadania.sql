------------------------------
--  LACZENIA TABEL - JOINy  --
------------------------------

-----------------
-- I.SKLADNIA: -- 	--> slajdy
-----------------


use Northwind
GO

-- CWICZENIA

-- 1. Przygotuj liste produktow z nazwa ich dostawcow (ID i nazwa produktu i suppliera).

--  ---------------------------------------------------------
--  | ProductID | ProductName | SupplierID | Supplier_name  |
--  ---------------------------------------------------------
--  | 1         | Chai        | 1          | Exotic Liquids |
--  | 2         | Chang       | 1          | Exotic Liquids |
--  |...        | ...         | ...        | ...            |
--  ---------------------------------------------------------





-- 2. Przygotuj zestawienie dostawcow z liczba produktow, ktore oferuja.

--  -----------------------------------------------
--  | SupplierID | CompanyName    | product_count |
--  -----------------------------------------------
--  | 1          | Exotic Liquids | 3             |
--  | ...        | ...            | ...           | 
--  -----------------------------------------------





-- 3. Przygotuj zestawienie pokazujace ID, nazwisko, imie pracownika oraz region (z tabeli Region). Podpowiedz: do tabeli Region nalezy sie polaczyc przez 2 inne tabele.

--  ---------------------------------------------------------
--  | EmployeeID | LastName | FirstName | RegionDescription |
--  ---------------------------------------------------------
--  | 1          | Daviolo  | Nancy     | Eastern           |
--  |...         | ...      | ...       | ...               |
--  ---------------------------------------------------------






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


		
		



-- 7a. Do tabeli z zadania 7 dodaj region, za ktory jest odpowiedzialny dany pracownik

--  --------------------------------------------------------------------------------------------------------------------------------------------------------------
--  | EmployeeID | LastName | FirstName | RegionDescription | slodycze_napoje_ordered_quantity | mieso_nabial_ryby_ordered_quantity | pozostale_ordered_quantity |
--  --------------------------------------------------------------------------------------------------------------------------------------------------------------
--  | 1          | Davolio  | Nancy     | Eastern           | 2940                             | 3307                               | 1565                       | 
--  |...         | ...      | ...       | ...               | ...                              | ...                                | ...                        |
--  --------------------------------------------------------------------------------------------------------------------------------------------------------------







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
	

	
	





-- 9. Ilu produktów w danej kategorii nie jesteśmy w stanie obejrzeć na stronie internetowej dostawcy (brak strony w bazie)?
		-- Uszereguj kategorie malejąco według liczby produktów.

-- --------------------------------
-- | CategoryName | product_count |
-- --------------------------------
-- | Confections  | 13            |
-- | ...          | ...           |
-- --------------------------------


