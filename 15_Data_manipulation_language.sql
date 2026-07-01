--------------------------------------
--      wybrane podstawy DML        --
--                                  --
-- DML - data manipulation language --
--                                  --
-- tworzenie/zmienienianie/usuwanie --
--------------------------------------

-- na tych zajêciach zostan¹ omowione popularne i proste postacie manipulacji obiektami
-- w wielu przypadkach, analityk baz danych nie posiada pe³nych uprawnien
-- do tworzenia, zmieniania czy usuwania obiektow baz danych. Bardzo czêsto posiada on
-- co najwyzej mozliwosc manipulacji obiektami utworzonymi przez siebie, a i one podlegaj¹
-- nierzadko pewnym ograniczeniom (np. rozmiar lub miejsce tworzenia).


-- Cele DML - data manipulation language

-- 1) tworzenie obiektow (np. baz/tabel/widoków) (CREATE)

-- UWAGA: Aby utworzyc tabelê, potrzebujemy bazy oraz odpowiednich uprawnieñ. Nadaje je administrator bazy.

-- U¿yjmy bazy domyœlnej: master, tu mamy uprawnienia 

USE master;
GO

-- Aby zachowaæ porz¹dek w bazach, stworzmy na potrzebê tych cwiczen now¹ bazê: 'cwiczenia7'

CREATE DATABASE cwiczenia_7
GO

-- a nastepnie polaczmy sie z ni¹ poleceniem USE

USE cwiczenia_7
GO

-- podstawowe informacje o nowo utworzonej bazie poznamy po uruchomieniu polecenia:

EXEC sp_helpdb cwiczenia_7;

Sp_tables;

-- niektore z opcji widocznych w wyniku mozna zdefiniowac na etapie jej tworzenia, 
-- ale wykracza to po za ramy kursu.

--		a) tworzenie tabeli

-- teraz stworzmy tabelê (jej schemat), bez danych.

-- stworzymy 3 kolumny o roznym typie danych

USE cwiczenia_7
GO
CREATE TABLE cwiczenie_1
(
	ID INT,
	Nazwa VARCHAR(30),
	Data_wprowadzenia DATE
)
;

-- tabela poki co jest pusta, a jej kolumny nie podlegaj¹ zadnym ogrniczeniom

--		b) ograniczenia w tabelach (constraints)

-- Jednym z najczêœciej stosowanych ograniczeñ w tabeli jest uniemozliwieniu
-- wprowadzania wartosci NULL w kolumnie stanowi¹cej klucz g³ówny tabeli. Domyslnie
-- taka wartosc jest mozliwa dla kazdej utworzonej kolumny.

-- Mozemy dodac ograniczenia do tworzonej tabeli zarowno w trakcie jej tworzenia,
-- jak i po jej utworzeniu.

-- w trakcie tworzenia

USE cwiczenia_7
GO
CREATE TABLE cwiczenie_2
(
	ID INT NOT NULL, -- nie dopuszczamy wartosci NULL w tej kolumnie, nie uda nam sie dodac rekordu z NULL
	Nazwa VARCHAR(30),
	Data_wprowadzenia DATE
)
;

-- po utworzeniu przy pomocy funkcji ALTER
-- powiedzmy ze chcemy tez wymusic niebrakuj¹ce informacje w nazwie

ALTER TABLE cwiczenie_2
ALTER COLUMN Nazwa VARCHAR(30) NOT NULL
;


--		c) tworzenie spin-off'u tabeli

-- Zalozmy ze chcemy skopiowac zawartosc i strukture juz istniejacej tabeli, albo 
-- przynajmniej czesc wierszy z tej tabeli.

-- Wygodnie jest wtedy skorzystac ze skladni SELECT INTO FROM (tzw. spin-off tabeli)

-- stworzmy kopie tabeli Products i nazwijmy ja Products_alternative

USE cwiczenia_7;
GO
SELECT
	*
INTO
	Products_alternative -- nowa tabela
FROM
	[Northwind].[dbo].[Products] -- tabela stara (wzorzec)
;

--		d) tworzenie tabeli jako wyniku zapytania

-- w ramach definicji spin-offu tabeli mozemy od razu dodawac nowe kolumny
-- Na przyklad mozemy zakodowac slownie status produktu

USE cwiczenia_7;
GO
SELECT
	* -- wszystko z tabeli oryginalne, plus to co ponizej:
	,CASE
		WHEN Discontinued = 1 then 'Discontinued'
		ELSE 'Active'
		END as Product_status
INTO
	Products_extended -- nowa tabela
FROM
	[Northwind].[dbo].[Products] -- istniejaca wzorcowa tabela
;

select * from Products_extended

-- mozemy wrecz stworzyc nowe ujecie danych (np agregacje) i od razu uzyc tej definicji do stworzenia tabeli.
-- stworzmy tabele z zapasem produktów wg kategorii

USE Northwind
GO
SELECT
	p.CategoryID
	,c.CategoryName
	,sum(p.UnitsInStock) as Zapas -- tu mamy przetworzenie (agregacje) kolumny
INTO
	Sprzedaz_kategorii
FROM
	Products p
	LEFT JOIN Categories c ON (p.CategoryID=c.CategoryID)
GROUP BY
	p.CategoryID
	,c.CategoryName
	;

SELECT * FROM Sprzedaz_kategorii;



-- inny sposob na tworzenie tabeli na podstawie wyniku zapytania
-- wg tzw CTAS (create table as select...) w linku ponizej:
-- https://docs.microsoft.com/en-us/azure/sql-data-warehouse/sql-data-warehouse-develop-ctas



--		e) tworzenie widoku

-- czym jest tabela a czym widok?

-- Tabela posiada fizyczn¹ strukturê i zapisane w niej dane. Jako taka potrzebuje miejsca na dysku.
-- W zwi¹zku z oszczêdzaniem miejsca i zapewnieniem mozliwe latwego utrzymania spojnosci
-- stosuje sie normalizacjê. Oznacza ona jendak czêsto rozproszenie danych i trudniejsz¹ analizê.
-- Analityk wielokrotnie musi wiec pisac skomplikowane zapytania, aby "sprowadzic" rozproszone
-- dane w jedno miejsce i w postaci kolumnowej poddac je analizie.
-- Aby nie musiec tego robic kazdorazowo, moze raz stworzone zapytanie zapisac, ale bez zapisywania
-- danych ktore to zapytanie zwroci³o. To jest w³aœnie w uproszczeniu "widok".

-- Widok to zapisane (pod nazw¹) zapytanie odwo³uj¹ce siê do tabel.
-- Widok nie przechowuje danych zapisanych w tabelach do ktorych sie odwoluje. 
-- Do widoku mozna odwolac sie jak do tabeli, przypomocy instrukcji SELECT.
-- Gdy odwo³amy sie w zapytaniu do widoku, wowczas w ramach wykonywania tego zapytania
-- zostanie wykonane pod-zapytanie ktore opisane jest w ramach definicji widoku.

-- tworzenie widoku:

-- tworzymy zapytanie, ktore podaje statystyki zamowien dla kategorii:
-- dla 3 lat osobno i ³¹cznie (postac szeroka)

USE cwiczenia_7
GO
CREATE VIEW Products_sales_3y -- nazwa widoku
AS
SELECT
	c.CategoryID
	,c.CategoryName
	,SUM(CASE 
		WHEN YEAR(o.OrderDate) = 1996 THEN 1 ELSE 0 END)
		as zamowienia_1996
	,SUM(CASE 
		WHEN YEAR(o.OrderDate) = 1997 THEN 1 ELSE 0 END)
		as zamowienia_1997
	,SUM(CASE 
		WHEN YEAR(o.OrderDate) = 1998 THEN 1 ELSE 0 END)
		as zamowienia_1998
	,count(o.OrderID) as liczba_zamowien_3y
FROM
	Northwind.dbo.Orders o
	LEFT JOIN Northwind.dbo.[Order Details] od ON (o.OrderID=od.OrderID) -- dostajemy tu info o product ID
	LEFT JOIN Northwind.dbo.Products p ON (od.ProductID=p.ProductID) -- dodajemy tu info o ID kategorii
	LEFT JOIN Northwind.dbo.Categories c ON (p.CategoryID=c.CategoryID) -- tu wreszcie dope³niamy ci¹g³osci z³¹czenia zamowienie-kategoria
GROUP BY
	c.CategoryID
	,c.CategoryName
	;

-- teraz mozemy odwolac sie do tego widoku w zapytaniu

SELECT
	*
FROM
	Products_sales_3y
where
	CategoryName in ('Beverages','Condiments')
	;

-- Gdybysmy spojrzeli teraz na koszt wykonania zapytania wewn¹trz widoku, jest on taki sam
-- jak koszt odwo³ania siê do utworzonego widoku, gdyz tak jak napisalismy odwolanie sie
-- do widoku, uruchamia zapytanie w nim zapisane.

-- Du¿¹ zalet¹ widoku jest fakt, ze nie przechowuje danych a wiec nie zajmuje miejsca na dysku.
-- Jego sotosowanie znacz¹co upraszcza z³o¿one zapytania. Odwo³anie siê do widoku zamiast
-- przepisywania za kazdym razem zlozonych z³¹czen uczytelnia zapytanie.

-- Brak danych jest jednak rownie¿ wad¹ widoku. Jeœli zapytanie zdefiniowane w widoku jest
-- skomplikowane, jego wykonanie moze byc dlugie i kosztowne.

-- Widoki mozna konstruowac na tabelach, ale tez na innych widokach. Mowimy wowczas o tzw 
-- widokach zagnie¿dzonych.

-- UWAGA!: w ramach definicji widoku, nie mozna stosowac polecenia ORDER BY


-- 2) modyfikowanie obiektów (ALTER/INSERT, UPDATE, DELETE)


--		a) dodawanie klucza/indeksu

-- W tabeli cwiczenie_2 ustanowilismy ograniczenie wartosci NULL w kolumnie ID i nazwa.
-- Sprawmy jeszcze zeby ID bylo kluczem podstawowym tej tabeli (wymog unikalnosci).


ALTER TABLE cwiczenie_2
ADD CONSTRAINT PK_cwiczenie_2 PRIMARY KEY (ID)
-- kolumne tworzaca klucz glowny wpisujemy w nawiasie

--		b) ADD/DROP dodawanie/usuwanie kolumn

-- uwaga: kolumna nie bedzie jeszcze wypelniona danymi

-- dodawanie:
ALTER TABLE cwiczenie_2
ADD Producent VARCHAR(30)
;

SELECT * FROM cwiczenie_2;

-- usuwanie:
ALTER TABLE cwiczenie_2
DROP COLUMN Producent
;

SELECT * FROM cwiczenie_2;


--		c) INSERT: dodawanie (tworzenie) wierszy

-- wypelnijmy teraz tabele cwiczenia_2 danymi, pamiêtaj¹c o ograniczeniach.

INSERT INTO cwiczenie_2
VALUES
(1,'a','2019-01-01'), -- tu definijemy pierwszy wiersz
(2,'b','2019-01-01'), -- tu definiujemy drugi wiersz itd...
(3,'c','2019-01-01'),
(4,'d','2019-01-01'),
(5,'e','2019-01-01');  -- w ramach ostatniego wiersza, nie konczymy przecinkiem lecz jak kazde wyrazenie, srednikiem


-- W powy¿szym zapytaniu, kolumny beda uzupleniane w takiej kolejnosci
-- w jakiej s¹ w tabeli. Mozemy tez wybrac ktore kolumny chcemy uzupelniac. 
-- Wymieniamy je wtedy w nazwiasie kwadratowym

INSERT INTO cwiczenie_2 [(ID),(Nazwa)]
VALUES ...

-- UWAGA!!!: jesli w ramach jednej transakcji wykonacie zarowno tworzenie i dodanie wierszy
-- do tabeli, to polecenie wykona siê poprawnie.
-- Jesli jednak powtorzycie ten zabieg ponownie bez uprzedniego usuniêcia tabeli, wowczas
-- ponowne utworzenie tabeli nie powiedzie siê, ale wiersze zostan¹ dodane, co skutkowac
-- bêdzie multiplikacj¹ wierszy!
-- potencjalne rozwi¹zanie:
-- https://stackoverflow.com/questions/7887011/how-to-drop-a-table-if-it-exists-in-sql-server
-- lub w sql server 2016 DROP TABLE IF EXISTS

-- Mozemy tez dodac nowe wiersze jako wynik zapytania. Byla o tym mowa przy tzw. spin-offie tabeli.


--		d) warunkowa zmiana wierszy

-- Zalozmy ze mamy jakas tabele, ale chcemy zmienic w niej kilka wierszy
-- na przyklad chcemy skorygowac jakies wartosci, dla wybranych wierszy.
-- Mozemy wskazac te wiersze (ID w kluczy g³ównym) lub wskazac warunki,
-- ktore musz¹ byc spelnione jesli wartosc ma byc zmieniona.
-- Zalozmy np. ze w tabeli products chcemy zmienic ceny. Mamy juz tabelê alternatywn¹
-- z poprzedniego cwiczenia. Wykorzystajmy wiec tabele Products_alternative

-- Zadanie: zmniejsz ceny wycofanych produktow z niezerowym zapasem o 50%

-- zobaczmy ile jest takich produktów:

SELECT
	*
FROM
	Products_alternative
WHERE
	Discontinued = 1
	and UnitsInStock > 0
	;

-- a teraz zmienmy ich ceny

UPDATE Products_alternative -- wskazujemy tabelê w ktorej bedzie zmiana
SET
	UnitPrice = UnitPrice * 0.5 -- definiujemy litera³ lub formu³e wg ktorej ma byc zmieniona wartosc (tutaj ma byc pomniejszona o 50%)
FROM
	Products_alternative
WHERE
	Discontinued = 1
	and UnitsInStock > 0
	;

-- UWAGA: w ten sposob mozna aktualizowac wiersze rowniez na podstawie innych tabel.
-- Wystarczy dodac standardowe z³¹czenie (JOIN) i warunek bez przeszkod
-- moze byc zdefiniowany na innej tabeli.


-- 3) usuwanie obiektów (DELETE/DROP)

--		a) usuwanie wierszy - DELETE, przy zachowaniu tabeli ze struktur¹:

-- usuwanie wszystkich wierszy

USE cwiczenia_7
GO
DELETE FROM Products_extended;

SELECT * FROM Products_extended;

-- alternatywny i szybki sposob "wyczyszczenia" wierszy tabeli bez utraty schematu:

USE cwiczenia_7
GO
TRUNCATE TABLE Products_extended;

-- polecenie TRUNCATE nie umozliwia jednak wskazanie wierszy ktore mialy by byc usuniete.
-- To mozemy osiagnac tylko poprzez operacje DELETE

-- usuwanie wierszy warunkowe

USE cwiczenia_7
GO
DELETE FROM Products_alternative
WHERE Discontinued = 1
;

SELECT * FROM Products_alternative;

-- UWAGA: podczas dodawania I USUWANIA danych sprawdzane s¹ ograniczenia. Jesli usuniecie
-- danych mialoby spowodowac utrate spojnosci (np. powiazania klucz glowny-klucz obcy)
-- wystwietlony bêdzie komunikat o b³êdzie i operacja nie bêdzie ukoñczona.

--		b) usuwanie obiektow (np. tabel) - DROP

-- do usuwania obiektow typu tabela, baza, schemat sluzy polecenie DROP

-- usuwanie tabeli:

DROP TABLE cwiczenie_1

-- to polecenie usuwa nie tylko dane z tabeli, ale rowniez jej schemat.
-- Wowczas, aby ponownie wypelnic tabele nalezy ja od nowa zdefiniowac i utworzyc.


-- 4) CTE - common table expression

-- CTE stosujemy gdy chcemy uproscic skladnie zapytania oraz
-- odwolac sie do wyniku jakiegos pod-zapytania wiecej ni¿ raz.

-- CTE upraszcza zlozone zapytania, poniewaz przenosci zapytanie wewnêtrzne
-- (pod zapytanie) na pocz¹tek skryptu i pozwala odwolac sie do niego po nazwie.

-- CTE jest w pewnym sensie podobny do widoku, bo nie zapisuje fizycznie zadnych danych.
-- CTE pozwala odwolac sie do tymczasowej tabeli kilka razy, tak jak widok, ale
-- w przeciwienstwie do widoku, nie pozwala siê do niego odwolac nikomu poza uzytkownikiem
-- ktory je utworzy³. "Wynik" CTE znika rowniez po zakonczeniu sesji, st¹d jego tymczasowoœæ.


select * from [Sales by Category]

-- CTE rozpoczyna sie od instrukcji WITH

USE Northwind
GO

WITH ranking_produkt_sprzedaz
AS
(
-- definiujemy ranking wg sprzedazy malejaco na widoku sprzedazy produktow z informacja o kategorii
SELECT
	sc.CategoryID
	,sc.CategoryName
	,sc.ProductName
	,sc.ProductSales
	,DENSE_RANK() OVER(PARTITION BY sc.CategoryID
					   ORDER BY sc.ProductSales DESC) as SalesRankDesc
FROM
	[Sales by Category] sc -- odwolujemy sie do widoku podsumowujacego sprzedaz wg produktow
)

-- tu wlasciwe zapytanie odwolujace sie do widoku
SELECT
	*
FROM
	ranking_produkt_sprzedaz -- tu odwolujemy sie do nazwy CTE
WHERE
	SalesRankDesc <= 5







-- 5) BONUS: wczytywanie danych z pliku tekstowego
-- https://www.sqlpedia.pl/bulk-insert-import-danych-z-pliku-do-bazy-sql-server/
-- https://cezarywalenciuk.pl/blog/programing/post/sql-server-odczytywanie-pliku-csv-bulk
-- https://blog.directionstraining.com/microsoft-sql-server-2012/how-to-import-a-text-file-into-sql-server-2012
-- http://sql-server-2012-tutorials.blogspot.com/2013/01/import-text-file-into-sql-server.html
