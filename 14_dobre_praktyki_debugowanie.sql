----------------------------------------
-- DOBRE PRAKTYKI PISANIA ZAPYTAN SQL --
----------------------------------------

-- przypomnijmy, ze analityk baz danych ma dwa podstawowe cele:

-- 1) pobraæ dane poprawnie (get your data right)
-- 2) pobrac dane mozliwie szybko (get your data fast)

-- to s¹ dwa najwa¿niejsze cele, ale jesli analityk pracuje w grupie,
-- kluczowym staje sie rowniez:

-- 3) pisanie zapytan w sposób przejrzysty.

-- Jest to jednak równie¿ istotne gdy piszemy "dla siebie", bo powrot 
-- do zlozonego zapytania po kilku tygodniach i proba odtworzenia jego
-- logiki bywa bardzo trudna i jest te¿ niepotrzebn¹ strat¹ czasu.

-- na dzisiejszych zajêciach poznamy wiec dobre (i z³e) praktyki wp³ywaj¹ce na
-- poprawnoœæ wyników, wydajnoœæ i czytelnoœæ zapytañ.



--------------------
-- dobre praktyki --
--------------------

 0) Uzywaj profesjonalnych edytorów tekstu dla programistów

-- warto korzystac z dedykowanych edytorów tekstu dla programistów.
-- Ja w pracy i w domu u¿ywam Notepad++ (darmowy dla Windows)
-- Tego typu oprpgramowanie pomaga w pisaniu kodu, poniewa¿:

-- podœwietla s³owa kluczowe (np. SELECT, FROM etc.)
-- podpowiada s³owa kluczowe lub frazy (mniejsze ryzyko literówek)
-- pozwala na grupowanie list, podzapytañ
-- ma zaawansowane funkcje przeszukiwania
-- umo¿liwia numerowanie wierszy co u³atwia nawigacjê oraz porozumiewanie siê
-- pomiêdzy osobami wspó³tworz¹cymi kod



 1) U¿ywaj komentarzy w trakcie zapytan

-- Na pocz¹tku mozesz napisac o co chodzi w zapytaniu, dla kogo jest przygotowywane,
-- kto i kiedy go napisa³.

-- W samym tekscie warto napisac komentarz za kazdym razem gdy:
--	a) rozpoczynasz pod-zapytanie (opisz co siê w nim dzieje)
--	b) uzywasz zlozonego wzoru lub przekszta³cenia, na ktore nie jest latwo wpasc 
--	c) uzywasz pola/tabeli utworzonej innym zapytaniem korego nie ma w danym dokumencie
--	   np. uzywasz pola 'uzytkownnik_premium' z tabeli ktora sam stworzyles jakis czas temu.
--	   W takim wypadku warto opisac skad pochodzi, jak sie go liczy, lub wstawic sciezke do pliku
--	   z zapytaniem tworz¹cym.
--	d) gdy w trakcie tworzenia zapytania odkryles/odkrylas cos nietypowego (np. nietypowe
--	   wartosci albo braki danych, albo zduplikowane wiersze). Nawet jesli to zostalo naprawione
--	   warto aby pozostal slad po tej ingerencji.

-- Warto opisac rowniez na koncu zapytania (zwlaszcza zlozonego) jaki byl
-- czas jego wykonywania i ile wierszy zosta³o zwroconych/utworzonych oraz
-- kiedy bylo ostatnio uruchomione (zwlaszcza dla zapytan tworz¹cych).


 2) Pamietaj o wciêciach w tekscie.
--    Wciêcia powinny odznaczaæ nastêpuj¹ce elementy zapytania:
--    a) slowa kluczowe kontrukcji zapytania SELECT, FROM, WHERE
--    b) podzapytania (ka¿dy kolejny poziom "g³êbokoœci" zapytania
--       powinien byæ wciêty w stosunku do nadrzêdnego zapytania. 
--		 Jesli podzapytania ³¹czy UNION, nie jest konieczne kolejne wciêcie.


-- przyk³adowy schemat wciêæ:

-- zapytanie potrójnie z³o¿one

-- zapytanie nadrzêdne
SELECT
	t1.col1
	,t1.col2
FROM
	table1 t1
	LEFT JOIN
	(
	-- podzapytanie 1: cel podzapytania
	SELECT
		col1
	FROM
		table2
	WHERE
		col1 IN 
		(
		-- podzapytanie 2: cel podzapytania
		SELECT
			col1
		FROM
			table3
		WHERE
			col4 IS NOT NULL
		-- koniec podzapytania 2
		)
	-- koniec podzapytania 1
	) t2
WHERE
	t1.col1 = 'abc'
	and t1.col2 between 1 and 15
	;


-- zapytanie z³o¿one z UNION

-- zapytanie nadrzêdne
SELECT
	t1.col1
	,t1.col2
FROM
	table1 t1
	LEFT JOIN
	(
	-- podzapytanie 1: cel podzapytania
	SELECT
		col1
	FROM
		table2
		
	UNION ALL -- zlozenie tabeli z kolejna

	SELECT
		col1
	FROM
		table3
	-- koniec podzapytania 1
	) t2
WHERE
	t1.col1 = 'abc'
	;



 3) wymieniaj pola, tabele, warunki logiczne w nowych wierszach

-- porównaj poni¿sze zapytania. W którym ³atwiej znaleŸ informacjê 
-- czy wynik zawiera kolumnê 'City' oraz ile warunkow jest w klauzuli where?

-- wersja a

select s.CompanyName ,s.Phone as phone_num
,s.Country,s.City, s.CompanyName, s.Fax
from Suppliers s
where lower(s.country) like '%usa%' and 
lower(s.CompanyName) like 'new%' 
and (s.Fax is not null or s.City = 'New Orleans');

-- wersja b

select 
	s.CompanyName 
	,s.Phone as phone_num
	,s.Country
	,s.City
	,s.CompanyName
	,s.Fax
from 
	Suppliers s
where 
	lower(s.country) like '%usa%'
	and lower(s.CompanyName) like 'new%' 
	and (
		s.Fax is not null	
		or s.City = 'New Orleans'
		)
		;

		
		
		
 4) "£am" linie tak aby ³atwo ogarn¹æ wzrokiem tekst równania albo
--	  skomplikowanego warunku. £amanie powinno odbywac sie w miejscu wstawiania
--    nawiasu lub s³owa kluczowego.


-- przyklad a) 

SELECT 
ProductID ,ProductName
,UnitsInStock ,Discontinued
,CASE WHEN Discontinued = 0 then 'Active' WHEN UnitsInStock <= 0 then 'Disccontinued - bez zapasu'
WHEN UnitsInStock > 0 then 'Disccontinued - z zapasem' ELSE '--- error (check for missing data) ---' END as Status_category
FROM Products
;


-- przyklad b) zapytanie ze "zlamanymi" wierszami

SELECT 
	ProductID
	,ProductName
	,UnitsInStock
	,Discontinued
	,CASE
		WHEN Discontinued = 0 then 'Active'
		WHEN UnitsInStock <= 0 then 'Disccontinued - bez zapasu' -- te produkty ktos oznacza jako ABVC
		WHEN UnitsInStock > 0 then 'Disccontinued - z zapasem' -- to jest produkt ktorey bedziemy przeceniac
		ELSE '--- error (check for missing data) ---' -- sa trylko dwa takie w 2020 i to w dziale XYZ, 
		END as Status_category
FROM 
	Products
;






 5) Grupowanie listowanie i nazewnictwo:

--		a) funkcje agreguj¹ce na koniec, to pomaga zachowaæ spójnoœæ pomiêdzy select a group by

SELECT 
	CategoryID
	,Discontinued
	,COUNT(*) as products_count
	,SUM(UnitsOnOrder) as units_in_order
	,SUM(UnitsInStock) as units_in_stock
FROM 
	Products p
GROUP BY
	CategoryID
	,Discontinued
;


-- Uwaga na niepotrzebne group by! Mo¿e podzielic wynik 
-- nawet jeœli nie zwraca kolumny wg ktorej nastepuje grupowanie!

SELECT 
	Discontinued
	,COUNT(*) as products_count
	,SUM(UnitsOnOrder) as units_in_order
	,SUM(UnitsInStock) as units_in_stock
FROM 
	Products
GROUP BY
	Discontinued
	,CategoryID -- nadmiarowa kolumna w group by
	
;

--		b) przecinki przed kolumn¹, taka formu³a ulatwia usuwanie ostatnich kolumn
--		 z klauzuli select, co zdarza siê najczêœciej przy edycji zapytania


select
	p.ProductID
	,p.ProductName
	,p.Discontinued
from
	Products p




--		c) where 1=1. Taka formu³a formatowania umozliwia swobodniejsze usuwanie/
--		wykomentowywanie pierwszego warunku z zapytania

WHERE 1=1
	and condition1
	and condition2
	and (
		condition3
		or condition 4
		)

-- d) AND i OR w tej samej linii co warunek - rowniez latwiejszy do wykomentowania/usuniêcia

-- zly/niewygodny zapis wymagaj¹cy usuwania 2 wierszy zamiast jednego

WHERE
	condition1
	--and condition2
	and 
		(
		condition3
		or 
		condition 4
		)


--		e) unikaj nazwania tabel/widoków/aliasów generycznymi, nic nie znacz¹cymi nazwami
--      np. a,b,c,d albo tab1, tab2 tab3. Zamiast tego uzywaj skroconych nazw, najlepiej
--      w ustalony z innymi analitykami sposób. Np. widok z datami ostatnich wizyt na stronie
--      moze nazywac sie lst_web_event (alias lwe) a ekstrakt z tabeli Users, z datami
--      rejestracji, liczb¹ odwiedzin, datami wizyt moze nazywac sie u_ext (od users_extract),
--      jesli zas podzapytanie zawiera UNION, mozesz uzyc w nazwie okreslenia cmb (od: combined)

--		f) nazywaj pola w znacz¹cy sposob. Jesli worzysz date pierwszej transakcji,
--      nazwij j¹ pierwsza_transakcja zamiast po prostu transakcja
--      gdy laczysz tabele i w kazdej z nich jest kolumna 'sprzedaz', opisz w aliasie 
--      z ktorej z nich pochodzi albo co oznacza. Np. sprzedaz_biezacy_rok, sprzedaz_poprzedni_rok
--      Jesli tworzysz kolumne zlozona z wieku warunkow, sprobuj opisac ja mozliwie dokladnie.
--      Np. jesli tworzysz kolumne z informacja, czy dany czlowiek dokonal zakupu produktu X w 2018 roku
--      Niech nazwa brzmi np. product_X_user_in_2018 a nie na przyklad 'sprzedaz_produkt'.




 6) Efektywne filtrowanie wierszy (SARGE, Serarch ARGument ABLE)

-- Aby wyszukiwanie/filtrowanie wierszy by³o ekfektywne stosujemy indeksowanie
-- kolumn. Aby jednak miec pewnosc ze te indeksy bêd¹ na poziomie egzekucji zapytania
-- by³y wykorzystane, musimy zadbac o to, aby nasze kryteria wyszukiwania by³y
-- SARGEable - czyli miec odpowiednie argumenty wyszukiwania.

-- Jakie elementy zapytania w WHERE sprawiaj¹, ¿e filtrowanie NIE JEST SARGEable?

-- a) wykorzystanie funkcji operujacej na filtrowanym polu (np. WHERE LOWER(col1) = 'abc') 
-- b) wykorzystanie funkcji arytmetycznej w ramach WHERE, np. WHERE col1 / 100 = 0.5
-- c) uzycie wyszykiwania z mask¹ (widcart) np. WHERE col1 LIKE '%abc%' 

-- Przyklady efektywnych zapytan i zapytan nie wykorzystujacych indeksow.

-- Przyklady z ksi¹¿ki: Mistrzowski SQL, 61 technik pisania wydajnego kodu SQL
-- strona 138-139.

-- przyklad: wykorzystanie ISNULL w zapytaniu sargeable

-- NIE-sergable

SELECT
	*
FROM
	Products
WHERE
	ISNULL(ProductName,'Tofu') = 'Tofu'

-- TAK: sergable

SELECT
	*
FROM
	Products
WHERE
	ProductName = 'Tofu'
	or ProductName IS NULL
	;

-- przyklad: wykorzystanie przekszta³cenia w ramach WHERE

-- zadanie: znalezc produkty, ktore po obni¿ce ceny o 50% wci¹¿ bêd¹ kosztowa³y powyzej 100 z³

-- NIE-sergable

SELECT
	*
FROM
	Products
WHERE
	UnitPrice * 0.5 > 100;

-- TAK sergable

SELECT
	*
FROM
	Products
WHERE
	UnitPrice > 200; -- 


-- zadanie: znalezc zamowienia z 1995 roku
-- NIE-sergable

SELECT
	*
FROM
	Orders
WHERE
	year(OrderDate) = 1996

-- TAK sergable


SELECT
	*
FROM
	Orders
WHERE
	OrderDate between '1996-01-01' and '1996-12-31';


-- 7. Roztropne u¿ywanie ELSE i kodowanie braków/wartoœci nietypowych w ramch CASE WHEN

use cwiczenia_2
go

SELECT 
	ProductID
	,ProductName
	,UnitPrice
	,CASE
		WHEN UnitPrice <= 0 then '<=0' -- na wypadek podejrzenia nieprawid³owych cen
		WHEN UnitPrice between 0.01 and 10 then 'between 0.01 and 10'
		WHEN UnitPrice between 10.01 and 20 then 'between 10.01 and 20'
		WHEN UnitPrice between 20.01 and 30 then 'between 20.01 and 30'
		WHEN UnitPrice between 30.01 and 40 then 'between 30.01 and 40'
		WHEN UnitPrice > 40 then '>40'
		ELSE '!!!!----ERROR ----!!!!' -- na przyk³ad na wypadek braków danych (NULL nie jest > od 40 ani mniejszy od 0)
		END as Price_interval
FROM 
	Products_z_bledami
;


-- 8. Prawid³owa obs³uga wartoœci brakuj¹cych (NULL)

-- Niektore przyklady pochodz¹ z ksi¹¿ki: Antywzorce jêzyka SQL. Jak unikaæ pu³apek podczas 
-- programowania baz danych - Bill Karwin
-- strona: 204

-- "W poni¿szej tabeli opisano wybrane przypadki, w których wielu programistów
-- oczekuje jednego wyniku, a otrzymuje coœ zupe³nie innego"

-- NULL = 0 --wynik: NULL NULL to nie zero.
-- NULL = 12345 --wynik: NULL Nie wiadomo, czy nieznana wartoœæ jest równa danej wartoœci.
-- NULL <> 12345 --wynik: NULL Nie wiadomo, czy obie wartoœci s¹ ró¿ne.
-- NULL + 12345 --wynik: NULL to nie zero.
-- NULL || ’³añcuch’ --wynik: NULL nie jest pustym ³añcuchem.
-- NULL = NULL --wynik NULL: Nie wiadomo, czy jedna nieznana wartoœæ jest równa drugiej nieznanej wartoœci.
-- NULL <> NULL --wynik NULL: Nie wiadomo te¿, czy obie wartoœci s¹ od siebie ró¿ne.

-- inny nieintuicyjny przyk³ad:
-- wyszukiwanie kolmny z NULL

-- mamy tebelê z nullami w nazwie, i chcemy wyswietlic liste wierszy
-- dla ktorych wartoœc pewnej kolumny nie rowna siê '1' lub '2'
-- WHERE != 'wartosc' nie zwraca NULL??


-- najpierw obejrzyjmy tabelê

use cwiczenia_1
go
select
	*
from
	lewa_z_nullem

-- a teraz wyswietlmy elementy, ktore nie maj¹ 1 lub 2 w polu foreign_key

use cwiczenia_1
go
select
	*
from
	lewa_z_nullem
where
	foreign_key not in (1,2)

-- czemu brakuje NULL?

use cwiczenia_1
go
select
	*
from
	lewa_z_nullem
where
	foreign_key not in (1,2) -- brakowalo nulli bo nie spelaniaj one warunku nierownosci, sa nieokreslone
	or foreign_key is null



	
	
	
	
-- 9. Unikaj konwersji typu/modyfikacja kolumny w definicji klucza

-- prawid³owo

SELECT
	col1
	,col2
FROM
	tab1 t1
	JOIN tab2 t2 ON (t1.col1=t2.col2) -- brak konwersji w definicji klucza

-- zle/niewydajnie

SELECT
	col1
	,col2
FROM
	tab1 t1
	JOIN tab2 t2 ON (t1.col1=cast(t2.col2 as numeric)) -- konwersja w definicji klucza

	
	
	
	
	
-- 10. Respektuj typu danych w kolumnie w klauzuli WHERE

-- Podobnie jak w przypadku punktu 6 i 10, konwersja typu (nawet niewidoczna!) mo¿e
-- spowolniæ zapytanie:

use cwiczenia_1
go
select
	*
from
	transakcje_zly_format
where
	userid = 1

select
	*
from
	transakcje_zly_format
where
	userid = '1' -- w przypadku tej tabeli, userid jest VARCHARem, wiec powinno byc = '1'

	
	
	
	
-- 11. Pamiêtaj o nawiasach w WHERE przy operatorze OR

-- przyklad: chcemy wyswietlic parametry dla firm z USA, zawierajacych w nazwie
-- slowo 'New', stacjonuj¹ycch w Bostonie lub maj¹cych NULL w numerze faxu.

select 
	s.CompanyName 
	,s.Phone as phone_num
	,s.Country
	,s.City
	,s.CompanyName
	,s.Fax
from 
	Suppliers s
where 
	lower(s.country) like '%usa%'
	and lower(s.CompanyName) like '%new%' 
	and (	
		s.City = 'Boston'
		OR s.Fax is null -- ten warunek rozpatrywany jest tylko jesli ten dotyczacyc kraju i nazwy jest spelniony
		)
		;

-- dosc czestym bledem jest jednak zapominanie o nawiazie w przypadku OR, co wowczas?

select 
	s.CompanyName 
	,s.Phone as phone_num
	,s.Country
	,s.City
	,s.CompanyName
	,s.Fax
from 
	Suppliers s
where 
	lower(s.country) like '%usa%'
	and lower(s.CompanyName) like '%new%' 
	and s.City = 'Boston'
	OR s.Fax is null -- ten warunek jest rozpatrywany pomimo wszystkich poprzednich
		;



-- OGÓLNE UWAGI:

-- Jesli w zapytaniu cos poszlo nie tak, to najczêstszymi winowajcami s¹:

-- a) Z£¥CZENIA. 

-- np. jesli mamy za duzo wierszy, pewnie klucz glowny 
-- nie jest kluczem glownym (jesli nieunikalny) i otrzymalismy 
-- zmultiplikowane rekordy. 

-- Jesli wierszy jest za ma³o, byc moze
-- zrobilismy INNER zamiast OUTER join albo przy OUTER join zrobilismy
-- warunek na 'prawej' tabeli.

-- b) WHERE

-- Byæ moze mamy wykluczaj¹ce siê warunki.

-- Czasem zdarza siê tez ze wartosci brakuj¹c nie s¹ nullami tylko znakiem ''
-- albo spacjami albo maj¹ wpisan¹ wartoœæ 'MISSING'
-- mozemy to odkryc tylko badaj¹c rozklady czêstosci unikalnych wartosci kolumny.

-- Czasem zdarza siê uzyc warunku z OR bez nawiasu
-- albo warunkow wykluczajacych
-- albo warunkow spoza spektrym wartosci

-- c) Wartosci NULL

-- jesli wynikiem jakiegos dzialania jest nieoczekiwanie NULLem, prawdopodobnie
-- jednen z jego skladowych jest NULLem i nie jest to odpowiednio zakodowane w zapytaniu

-- czasdem tez w ramach wyszukiwania zapominamy ze NULL nie spelnia warunku nierownosci




-- JAK DEBUGOWAC ZAPYTANIA:

-- jesli w wyniku zapytania otrzymujemy podejrzane lub b³êdne wyniki, 
-- a wzrokowwo nie jestesmy w stanie wychwycic b³êdu, wowczas mozna 
-- wykorzystac trzy strategie:

-- 1) eliminacja zlozonych elementow
--    a) warunkow, sprobuj usuwac warunki aby zobaczyc jak zmieniaja wynik
--    b) z³¹czen, zrobuj usuwac zlaczenia aby zobaczyc ktore dodaje/wycina wiersze

-- 2) dekompozycja: uruchamianie podzapytan samodzielnie
--    mozesz wowczas zobaczyc jak wygladaja tabele skladowe,
--    czy nie s¹ puste, czy s¹ np. odpowiednio posortowane
--    czy zawieraj¹ oczekiwane dane

-- 3) znalezenie, stworzenie nietypowego, nieoczywistego przypadku i sprawdzenie
--    czy otrzymujemy oczekiwany wynik. Jesli nie - przesledzmy co poszczególne
--    elementy zapytania/procedury robi¹ z tym przypadkiem.



---------------
-- przyk³ady --
---------------

-- Przyklad na koniec - zlozone zapytanie w formie powtorzenia:

-- Zadanie: 
-- wybranie top 5 produktów z ka¿dej kategorii, pod wzglêdem liczby zamówien w ktorych znalazl sie produkt.
-- podaj nazwe produku, nazwe kategorii oraz jaka pozycje w rankingu zamowien danej
-- kategorii on zajmuje.

use Northwind
go

-- przyk³ad dobrze napisanego zapytania z³o¿onego:

-- Marek Kolano, utworzono: 2019-05-14
-- zapytanie: lista top 5 najczesciej zamawianych produktow w kategorii
-- uwaga! mozliwe rangi wi¹zane (kilka produktow ma tê sam¹ pozycjê i liczbê zamówien)
-- zwrocono: 45 wierszy <1 sek.

-- jakie kroki potrzebujemy wykonac aby wykonac zapytanie?

-- jesli na cwiczeniach mamy czas, napiszmy je wspolnie.

-- wybranie top 5 produktów z ka¿dej kategorii, pod wzglêdem liczby zamówien w ktorych znalazl sie produkt.
-- podaj nazwe produku, nazwe kategorii oraz jaka pozycje w rankingu zamowien danej
-- kategorii on zajmuje.

-- zamowienia per produkt (ktora tablea? orders? order details? products?)
-- ranking wg, top 5
-- category name
-- product name

select
	prod_rank.* -- dlczego potrzebujemy tego "piêtra" zapytania zewnetrznego? (patrz: where)
from
	(
	-- do statystyk zamowien dodaje funkcje rankingu na bazie liczby zamowien od najwyszego
	select
		p.CategoryID,
		c.CategoryName,
		prod_orders.ProductID,
		p.ProductName,
		prod_orders.liczba_zamowien,
		dense_rank() over(partition by p.categoryID 
						  order by prod_orders.liczba_zamowien desc) as ranking_wg_liczby_zamowien_od_najw_cat,
		dense_rank() over(order by prod_orders.liczba_zamowien desc) as ranking_wg_liczby_zamowien_od_najw
	from
		(
		-- tabela z liczba zamowien per product ID
		select
			od.ProductID,
			count(*) as liczba_zamowien
		from
			[Order Details] od
		group by
			od.ProductID
		) prod_orders
		left join Products p on (prod_orders.ProductID = p.ProductID)
		left join Categories c on (p.CategoryID = c.CategoryID)
	) prod_rank
order by
		CategoryName,
liczba_zamowien desc
--where 
	--ranking_wg_liczby_zamowien_od_najw <=5
	;













SELECT
	prod_rank.CategoryID
	,prod_rank.CategoryName
	,prod_rank.ProductID
	,prod_rank.ProductName
	,prod_rank.lft_number_of_orders
	,prod_rank.lft_total_qty_ordered
	,prod_rank.orders_desc_ranking
FROM
	(
	-- podzapytanie 2: porz¹dkujemy listê poroduktów malej¹co po licznie zamówien
	SELECT
		prod_stats.ProductID
		,p.ProductName
		,p.CategoryID
		,c.CategoryName
		,prod_stats.lft_number_of_orders
		,prod_stats.lft_total_qty_ordered
		,DENSE_RANK() OVER (partition by c.CategoryID 
							order by prod_stats.lft_number_of_orders desc) 
							as orders_desc_ranking
	FROM
		(
		-- podzapytanie 1: pobieramy listê produktow z liczba zamowien i ilosciami zamowionymi
		SELECT
			od.ProductID
			,COUNT(*) as lft_number_of_orders
			,SUM(od.Quantity) as lft_total_qty_ordered
		FROM
			[Order Details] od
		GROUP BY
			od.ProductID
		-- koniec podzapytania 1
		) prod_stats
		LEFT JOIN Products p ON (prod_stats.ProductID=p.ProductID)
		LEFT JOIN Categories c ON (p.CategoryID=c.CategoryID)
	-- koniec podzapytania 2
	) prod_rank
WHERE
	prod_rank.orders_desc_ranking <= 5
ORDER BY
	prod_rank.CategoryID
	,prod_rank.orders_desc_ranking
	;




-- zle napisane zapytanie zlozone. Wynik poprawny, ale zapytanie nieczytelne:

SELECT CategoryID ,CategoryName
,ProductID ,ProductName
,orders ,quantity ,ranking
FROM
(SELECT t1.ProductID ,p.ProductName
,p.CategoryID ,c.CategoryName ,t1.orders
,t1.quantity
,DENSE_RANK() OVER (partition by c.CategoryID order by t1.orders desc) as ranking
FROM
(SELECT od.ProductID
,COUNT(*) as orders
,SUM(od.Quantity) as quantity
FROM [Order Details] od
GROUP BY od.ProductID) t1 LEFT JOIN Products p ON (t1.ProductID=p.ProductID)
LEFT JOIN Categories c ON (p.CategoryID=c.CategoryID) ) t2
WHERE t2.ranking <= 5
ORDER BY t2.CategoryID
,t2.ranking
;


-- czy zapytanie daloby sie napisac prosciej gdybysmy mieli wybrac TOP 5 prpduktow, 
-- ale bez podzialow (np na kategorie czy jakichkolwiek innych?)

