--Zadanie:1a
--Opisz osoby dodając im nazwę „dojrzaly” jeśli mają powyżej 20 lat i „mlody” w innych
--przypadkach (1300). 
select
case
 when wiek > 20 then 'dojrzaly'
 else 'mlody'
end jaki, Wiek
from dane2
order by wiek asc

--Zadanie:1b
--Opisz osoby dodając im nazwę:
--„mlody” jeśli mają poniżej 20 lat,
--„dojrzaly” jeśli mają od 20 lat włącznie do 40 lat,
--„starszy” jeśli mają od 40 lat włącznie do 60 lat i
--„bardzo stary” w pozostałych przypadkach.
select
case
when wiek < 20 then 'mlody'
when wiek >= 20 and wiek < 40 then 'dojrzaly'
 when wiek >= 40 and wiek < 60 then 'starszy'
else 'bardzo stary'
end jaki, Wiek
from dane2
order by wiek asc 


--Zadanie:1c
--Podaj identyfikatory klientów oraz informację z jakich są dane osoby przedziałów
--wiekowych. Wykorzystaj poniższe przedziały:
--18-25'
--26-40'
--41-60'
--60 i wiecej'
--else 'poza zakresem'
select
case when Wiek between 18 and 25 then ' 18-25'
when Wiek between 26 and 40 then ' 26-40'
when Wiek between 41 and 60 then ' 41-60'
when Wiek > 60 then '60 i wiecej'
else 'poza zakresem'
end przedzial, IdKlienta
from dane2 

--Zadanie:1d – złożone właściwe (wcześniejsze były jako przygotowanie).
--Stworzyć zapytanie w języku SQL, które w wyniku zwróci ilość kont w podziale na
--poniższe przedziały wiekowe klientów: '
select przedzial, count(IdKlienta) ilosc
from
(select
 case when Wiek between 18 and 25 then ' 18-25'
 when Wiek between 26 and 40 then ' 26-40'
 when Wiek between 41 and 60 then ' 41-60'
 when Wiek > 60 then '60 i wiecej'
 else 'poza zakresem'
 end przedzial, IdKlienta
 from dane2) tmp
group by przedzial
order by przedzial 

--Zadanie 2a - przygotowanie
--Nadaj produktom nowe nazwy kategorii jak poniżej wyświetlając nazwę produktu oraz jego
--nową grupę (77):
--'napoje i slodycze'
--'owoce morza i mieso'
--'nabial i produkty zbozowe'
--'pozostale'
select ProductName,
case
when CategoryID in (1,2) then 'napoje i slodycze'
when CategoryID in (6,8) then 'owoce morza i mieso'
when CategoryID in (4,5) then 'nabial i produkty zbozowe'
else 'pozostale'
end kategorie_produktow
from dbo.Products 

--Zadanie 2b - właściwe
--Policz liczbę produktów dla nowych kategorii. Otrzymamy wynik powinien wyglądać jak
--poniżej: 
Select kategorie_produktow 'kategorie produktow', count (ProductName) ilosc
From
(select ProductName,
 case
 when CategoryID in (1,2) then 'napoje i slodycze'
 when CategoryID in (6,8) then 'owoce morza i mieso'
 when CategoryID in (4,5) then 'nabia³ i produkty zbozowe'
 else 'pozostale'
 end kategorie_produktow
from dbo.Products) tmp
Group by kategorie_produktow
order by kategorie_produktow 








