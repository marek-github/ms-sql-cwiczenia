-----------------------------------------
--  FUNKCJE WARUNKOWE: IIF, CASE WHEN  --
-----------------------------------------

-----------------
-- I.SKŁADNIA: --
-----------------

	-- condtition - może być złożony z wielu warunków połączonych AND/OR
	-- value_if_true - może nią być kolejna funkcja warunkowa, funkcja obliczeniowa, wartość stała
	-- value_if_false - może nią być kolejna funkcja warunkowa, funkcja obliczeniowa, wartość stała

	
	
	-- IIF(condition, value_if_true, value_if_false) as column_name
		-- https://www.w3schools.com/sql/func_sqlserver_iif.asp
	
	
	-- CASE 
		--WHEN condition_A | condition_A1 AND condition_A2 ... | condition_A1 OR condition_A2 ... THEN value_if_true_A
		--WHEN condition_B | condition_B1 AND condition_B2 ... | condition_B1 OR condition_B2 ... THEN value_if_true_B
		-- ...
		--ELSE value_if_false
	-- END AS column_name
	
		-- https://www.w3schools.com/sql/sql_ref_case.asp
	
	
	
-- ĆWICZENIA (spróbuj w każdym ćwiczeniu wykorzystać obie funkcje: IIF i CASE WHEN lub przygotuj obie wersje i sprawdź czy dają takie same wyniki)
	
-- 1. Na podstawie tabeli Suppliers (baza Northwind) przygotuj proste zestawienie pokazujące liczbę dostawców pochodzących 
--		z Ameryki Północnej (kraje: Kanada i USA) i spoza tego kontynentu.
-- 		2 kolumny: country_fl i suppliers_count.


--	-----------------------------------
--	| country_fl    | suppliers_count |
--  -----------------------------------
--  | North_America | 6               |
--  | other_region  | 23              |
--  -----------------------------------

use Northwind
GO



select
	case when s.country in ('Canada', 'USA') then 'North_America'
		else 'other_region'
		end as country_fl,
	count(*) as suppliers_count
from Suppliers s
group by
	case when s.country in ('Canada', 'USA') then 'North_America'
		else 'other_region'
		end
;


select
	IIF(s.country in ('Canada', 'USA'),'North_America','other_region') as country_fl,
	count(*) as suppliers_count
from Suppliers s
group by
	IIF(s.country in ('Canada', 'USA'),'North_America','other_region')
;




-- 2. Na podstawie tabeli Products utwórz zestawienie (w postaci długiej) prezentujące liczbę produktów w danym category ID, których stan zapasów:
	-- wynosi 0,
	-- jest mniejszy od 10,
	-- wynosi 10 lub więcej.
	
--	---------------------------------------------------
--	| CategoryID    | stan_zapasow | liczba_produktow |
--  ---------------------------------------------------
--  | 2             | brak_zapasow | 1                |
--  | 4             | brak_zapasow | 1                |
--  | ...           | ...          | ...              |
--  ---------------------------------------------------
-- 16 rows

select
	p.CategoryID
	,case when p.UnitsInStock = 0 then 'brak_zapasow'
		  when p.UnitsInStock < 10 then 'zapas_ponizej_10'
		  else 'zapas_10_i_więcej'
		  end as stan_zapasow
	,count(*) as liczba_produktow
from Products p
group by
	p.CategoryID
	,case when p.UnitsInStock = 0 then 'brak_zapasow'
		  when p.UnitsInStock < 10 then 'zapas_ponizej_10'
		  else 'zapas_10_i_więcej'
		  end
;



select
	p.CategoryID
	,IIF(p.UnitsInStock = 0, 'brak_zapasow',
		  IIF(p.UnitsInStock < 10,'zapas_ponizej_10','zapas_10_i_więcej')
		  ) as stan_zapasow
	,count(*) as liczba_produktow
from Products p
group by
	p.CategoryID
	,IIF(p.UnitsInStock = 0, 'brak_zapasow',
		  IIF(p.UnitsInStock < 10,'zapas_ponizej_10','zapas_10_i_więcej')
		  ) 
;





-- 3. W tabeli Products sprawdź rozkład cen (min, avg, max) dla poszczególnych dostawców i wybierz 3 ID supplierów o najwyższych wartościach maksymalnych.

	-- Zdefiniowane są następujące grupy kategorii produktów:
		-- słodycze i napoje: categoryID 1 i 3
		-- mięso, nabiał i ryby: cateogy ID 4, 6, 8
		-- pozostałe.
		
	-- Przygotuj listę produktów z przypisaniem grupy kategorii produktu oraz oznaczeniem czy prosukt jest premium czy non-premium.
	-- Przyjmij, że produkty premium należą do kategorii mięso,nabiał,ryby i są dostarczane przez top3 suppierów (wpisanych "na sztywno") o najwyższych cenach maksymalnych
	-- lub należą do kategorii słodycze i napoje (bez względu na dostawcę).
-- 77 rows

select
	p.SupplierID
	,min(p.UnitPrice) as cena_min
	,avg(p.UnitPrice) as cena_avg
	,max(p.UnitPrice) as cena_max
from Products p
group by p.SupplierID
order by 
max(p.UnitPrice) desc
;	
	-- 18,12,4
	
	
select
	p.ProductName
	,case when p.CategoryID in (1, 3) then 'slodycze_napoje'
		when p.CategoryID in (4, 6, 8) then 'mieso_nabial_ryby'
		else 'pozostale'
		end as kategoria_produktu
	,case when p.CategoryID in (1,3) then 'premium' 
		when p.CategoryID in (4, 6, 8) and p.SupplierID in (4,12,18) then 'premium'
		else 'non-premium'
		end as product_type
	,p.CategoryID 	-- do sprawdzenia poprawności kategoryzacji
	,p.SupplierID	-- do sprawdzenia poprawności kategoryzacji
from Products p
;


select
	p.ProductName
	,IIF(p.CategoryID in (1, 3),'slodycze_napoje',
			IIF(p.CategoryID in (4, 6, 8),'mieso_nabial_ryby','pozostale')
		 ) as kategoria_produktu
	,IIF(p.CategoryID in (1,3) OR (p.CategoryID in (4, 6, 8) and p.SupplierID in (4,12,18)) 
				 ,'premium','non-premium') as product_type
	,p.CategoryID 	-- do sprawdzenia poprawności kategoryzacji
	,p.SupplierID	-- do sprawdzenia poprawności kategoryzacji
from Products p
;



-----------------------------------------------------
-- II. KOLEJNOŚĆ WARUNKÓW i NIEOCZEKIWANE WARTOŚCI --
-----------------------------------------------------

-- Komentarz: podczas grupowania dobrze jest utworzyć osobne grupy dla nieoczekiwanych wartości lub wartości skrajnych
-- np. w przypadku grupowania wartości wydatków -> utworzenie osobnej grupy dla wartości ujemnych (zwroty)
-- w przypadku wystąpienia błędów/nieoczekiwanych wartości -> utworzenie grupy z "alertem" np. 'ERROR' / '!---not found---!'

-- Jeśli sortowanie grup nie jest możliwe w sposób domyślny, warto dodać do nazw '1. ...', '2. ...' aby móc zastosować ORDER BY według utworzonych grup.



	-- ĆWICZENIA (przygotuj 1 wersję, ze składnią CASE WHEN)

	
-- 4. Tabela Orders. Policz zamówienia, które zostały dostarczone w następujących okresach:
	-- '1. before_1997': przed 1 stycznia 1997
	-- '2. year_1997'  : w roku 1997
	-- '3. after_1997' : od 1 stycznia 1998.
-- Czy są zamówienia, które nie zostaną przypisane do żadnej z powyższych grup? Jeśli tak, nadaj im dodatkowe oznaczenie.



-- sprawdzenie poprawności przypisania okresu do daty
select distinct
	case when o.ShippedDate < '1997-01-01' then '1. before_1997'
		when o.ShippedDate >= '1997-01-01' and o.ShippedDate < '1998-01-01' then '2. year_1997'
		when o.ShippedDate >= '1998-01-01' then '3. after_1997'
		else '---!error-check-if-shipped!---'
		end as date_fl
		,format(o.ShippedDate, 'yyyy-MM-dd')
from Orders o
;



select
	case when o.ShippedDate < '1997-01-01' then '1. before_1997'
		when o.ShippedDate >= '1997-01-01' and o.ShippedDate < '1998-01-01' then '2. year_1997'
		when o.ShippedDate >= '1998-01-01' then '3. after_1997'
		else '---!error-check-if-shipped!---'
		end as date_fl
		,count(*) as order_count
from Orders o
group by
	case when o.ShippedDate < '1997-01-01' then '1. before_1997'
		when o.ShippedDate >= '1997-01-01' and o.ShippedDate < '1998-01-01' then '2. year_1997'
		when o.ShippedDate >= '1998-01-01' then '3. after_1997'
		else '---!error-check-if-shipped!---'
		end
order by
	case when o.ShippedDate < '1997-01-01' then '1. before_1997'
		when o.ShippedDate >= '1997-01-01' and o.ShippedDate < '1998-01-01' then '2. year_1997'
		when o.ShippedDate >= '1998-01-01' then '3. after_1997'
		else '---!error-check-if-shipped!---'
		end		
;


----------------------------------------------------------------------------------------
-- III. WARUNKOWANIE OBLICZEŃ i PRZEKSZTAŁCANIE TABELI WYNIKOWEJ DO POSTACI SZEROKIEJ --
----------------------------------------------------------------------------------------


-- Komentarz: możemy dokonywać obliczeń na wybranych wierszach, np. analizując 2 lata, możemy pokazać wynik dla każdego roku w osobnej kolumnie.
-- Zmieniając tym samym postać tabeli z długiej do szerokiej.
-- Składnia: function(CASE WHEN ... THEN value | column ELSE value | column END) AS column_name
-- e.g. SUM(CASE WHEN year = 2020 then 1 else 0 end) as clients_2020
-- e.g. AVG(CASE WHEN city like '%sopot%' then order_value else 0 end) as avg_order_value_sopot


-- Postać długa

--  ------------------------
--  | Sklep | Rok  | Wynik |
--  ------------------------
--  | ABC   | 2018 | 100   |
--  | ABC   | 2019 | 108   |
--  | ABC   | 2020 | 122   |
--  | DEF   | 2018 |  36   |
--  | DEF   | 2019 |  28   |
--  | DEF   | 2020 |  38   |
--  ------------------------

-- Postać szeroka

--  ------------------------------------------------ 
--  | Sklep | Wynik_2018 | Wynik_2019 | Wynik_2020 |
--  ------------------------------------------------
--  | ABC   | 100        | 108        | 122        |
--  | DEF   |  36        |  28        |  38        |
--  ------------------------------------------------



	-- ĆWICZENIA (przygotuj 1 wersję, ze składnią CASE WHEN)
	
-- 5. Przekształć tabele z zadania 2 do postaci szerokiej, kolumny niech oznaczają stan magazynowy


--  -----------------------------------------------------------------------------------------------------------------------
--  | CategoryID | produkty_bez_zapasow | produkty_zapas_ponizej_10 | produkty_zapas_10_i_więcej | liczba_produktow_total |
--  -----------------------------------------------------------------------------------------------------------------------
--  | 1          | 0                    | 0                         | 12                         | 12                     |
--  | ...        | ...                  | ...                       | ...                        | ...                    |
--  -----------------------------------------------------------------------------------------------------------------------

-- 8 rows


select
	p.CategoryID
	,SUM(case when p.UnitsInStock = 0 then 1 else 0 end) as produkty_bez_zapasow
	,SUM(case when p.UnitsInStock > 0 and p.UnitsInStock < 10 then 1 else 0 end) as produkty_zapas_ponizej_10
	,SUM(case when p.UnitsInStock >= 10 then 1 else 0 end) as produkty_zapas_10_i_więcej
	-- jesli sa nieoczekiwane wartosci, to suma wartosci z 3 pierwszych kolumn bedzie inna niz wartość w kolumnie ostatniej (w totalu)
	--,sum(case when p.UnitsInStock < 0 or p.UnitsInStock is NULL then 1 else 0 end) as 'error' -- dodatkowa kolumna z ewentualnymi blednymi wartosciami.
	,count(*) as liczba_produktow_total
from Products p
group by
	p.CategoryID
;


-- Dlaczego poniższa wersja postaci długiej nie jest poprawna?
select
	p.CategoryID
	,case when p.UnitsInStock < 10 then 'produkty_zapas_ponizej_10'
		when p.UnitsInStock >= 10 then 'produkty_zapas_10_i_więcej'
		when p.UnitsInStock = 0 then 'produkty_bez_zapasow'
		when p.UnitsInStock < 0 or p.UnitsInStock is NULL then 'error'
		end as stan_zapasow
	,count(*) as liczba_produktow_total
from Products p
group by
	p.CategoryID
	,case when p.UnitsInStock < 10 then 'produkty_zapas_ponizej_10'
		when p.UnitsInStock >= 10 then 'produkty_zapas_10_i_więcej'
		when p.UnitsInStock = 0 then 'produkty_bez_zapasow'
		when p.UnitsInStock < 0 or p.UnitsInStock is NULL then 'error'
		end
;

	-- CASE WHEN jest hierarchiczny, sprawdza pierwszy warunek dla wszystkich wierszy. Dlatego produkty, gdzie zapas wynosił 0, 
		-- przypisał do pierwszego spełnionego warunku, czyli 'produkty_zapas_ponizej_10', natomiast pozycji 'produkty_bez_zapasow' nie widać w ogóle.
		
		
		


-- 6. Tabela Products. Dla każdego SupplierID pokaż liczbę produktów i średnią cenę, 
	-- w osobnych kolumnach dla produktu ze statusem Discontinued (p.Discontinued = 1) i pozostałych.
	-- UWAGA! Jeśli nie ma produktów ze statusem Discontinued lub pozostałych, pokaż puste pole w średniej wartości ceny (pamiętaj o typie danych).
	-- Wykorzystaj do tego możliwość zagnieżdżania CASE WHEN.


--  ------------------------------------------------------------------------------------------------------------
--  | SupplierID | Discontinued_prod_cnt | Other_prod_cnt | Discontinued_prod_avg_price | Other_prod_avg_price |
--  ------------------------------------------------------------------------------------------------------------
-- 29 rows

select 
	p.SupplierID
	,sum(case when p.Discontinued = 1 then 1 else 0 end) as Discontinued_prod_cnt
	,sum(case when p.Discontinued != 1 then 1 else 0 end) as Other_prod_cnt
	,case 
		when sum(case when p.Discontinued = 1 then 1 else 0 end) = 0 then ''
		else cast(avg(case when p.Discontinued = 1 then p.UnitPrice end) as varchar)
		end as Discontinued_prod_avg_price
	,case 
		when sum(case when p.Discontinued != 1 then 1 else 0 end) = 0 then ''
		else cast(avg(case when p.Discontinued != 1 then p.UnitPrice end) as varchar)
		end as Other_prod_avg_price
from Products p
group by
	p.SupplierID
;



-- 7.* Tabela Order Details. Utwórz macierz przedstawiającą liczbę zamówień. W wierszach pokaż ProductID, w kolumnach pogrupowane rabaty
		-- 1. without_discount
		-- 2. less than 10%
		-- 3. between 10 and 20%
		-- 20% and more.
		-- (domknięte z lewej)
		
	-- Następnie utwórz drugą tabelę, w której w wierszach zamiast ProductID, będzie cena pogrupowana co 10 lub w następujące grupy:
		-- od 0 do 9.99
		-- do 19.99
		-- do 29.99
		-- do 39.99
		-- do 49.99
		-- od 50 do 99.99
		-- pow 100
		


-- sprawdzenie poprawności przypisania
select 
	od.Discount
	,sum(case when od.Discount = 0 then od.Quantity else 0 end) as '1. without_discount'
	,sum(case when od.Discount between 0.0001 and 0.0999 then od.Quantity else 0 end) as '2. less than 10%'
	,sum(case when od.Discount between 0.1 and 0.1999 then od.Quantity else 0 end) as '3. between 10 and 20%'
	,sum(case when od.Discount >= 0.2 then od.Quantity else 0 end) as '4. pow 20%' 
from [Order Details] od
group by
	od.Discount
order by 
	od.Discount
;		
		
		
-- Rozwiazanie czesci pierwszej		
select  
	od.ProductID
	,SUM(case when od.Discount = 0 then od.Quantity else 0 end) as '1. without_discount'
	,SUM(case when od.Discount > 0 and od.Discount < 0.1 then od.Quantity else 0 end) as '2. less than 10%'
	,SUM(case when od.Discount >= 0.1 and od.Discount < 0.2 then od.Quantity else 0 end) as '3. between 10 and 20%'
	,SUM(case when od.Discount >= 0.2 then od.Quantity else 0 end) as '4. 20% and more'
	,sum(Quantity) as product_quantity
from [Order Details] od
group by
	od.ProductID
order by 
	od.ProductID
;



-- Rozwiazanie czesci drugiej -- wykomentowane pole UnitPrice sluzy tylko do sprawdzenia, potem jest usuniete z finalnego raportu
select  
	--od.UnitPrice, -- dla sprawdzenia grupowania w buckety
	case when od.UnitPrice between 0 and 9.99 then '1. 0-9.99'
		when od.UnitPrice between 10 and 19.99 then '2. 10-19.99'
		when od.UnitPrice between 20 and 29.99 then '3. 20-29.99'
		when od.UnitPrice between 30 and 39.99 then '4. 30-39.99'
		when od.UnitPrice between 40 and 49.99 then '5. 40-49.99'
		when od.UnitPrice between 50 and 99.99 then '6. 50-99.99'
		else '7. pow 100'
		end as Price_bucket
	--,ROUND((od.UnitPrice-5)/10,0)*10 as left_closed_10_bucket_max -- 2 wersja bucketow, jeśli zrobimy oznaczenie przedziałów co 10
	
	,SUM(case when od.Discount = 0 then od.Quantity else 0 end) as '1. without_discount'
	,SUM(case when od.Discount > 0 and od.Discount < 0.1 then od.Quantity else 0 end) as '2. less than 10%'
	,SUM(case when od.Discount >= 0.1 and od.Discount < 0.2 then od.Quantity else 0 end) as '3. between 10 and 20%'
	,SUM(case when od.Discount >= 0.2 then od.Quantity else 0 end) as '4. 20% and more'
	,sum(Quantity) as product_quantity
from [Order Details] od
group by
	--od.UnitPrice,
	case when od.UnitPrice between 0 and 9.99 then '1. 0-9.99'
		when od.UnitPrice between 10 and 19.99 then '2. 10-19.99'
		when od.UnitPrice between 20 and 29.99 then '3. 20-29.99'
		when od.UnitPrice between 30 and 39.99 then '4. 30-39.99'
		when od.UnitPrice between 40 and 49.99 then '5. 40-49.99'
		when od.UnitPrice between 50 and 99.99 then '6. 50-99.99'
		else '7. pow 100'
		end
		--,ROUND((od.UnitPrice-5)/10,0)*10
order by 
	case when od.UnitPrice between 0 and 9.99 then '1. 0-9.99'
		when od.UnitPrice between 10 and 19.99 then '2. 10-19.99'
		when od.UnitPrice between 20 and 29.99 then '3. 20-29.99'
		when od.UnitPrice between 30 and 39.99 then '4. 30-39.99'
		when od.UnitPrice between 40 and 49.99 then '5. 40-49.99'
		when od.UnitPrice between 50 and 99.99 then '6. 50-99.99'
		else '7. pow 100'
		end
	--,ROUND((od.UnitPrice-5)/10,0)*10
;
