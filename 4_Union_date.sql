--1) Podaj zamówienia dla których cena jednostkowa jest z przedia³u <100,200> (22).
--Give orders for which Unit Price is in the range of <100,200> (including these
--values)(22). 
select OrderID
from dbo.[Order Details] o
where UnitPrice between 100 and 200 

--2)Give orders for which Quantity is equal to 10 or 20 (433).
select OrderID
from dbo.[Order Details] o
where Quantity in(10,20) 

--3)Give orders for which Unit Price is in the range of <100,200> (including these
--values)and for which Quantityis equal to 10 or 20 (7).
select OrderID
from dbo.[Order Details] o
where(UnitPrice between 100 and 200)and Quantity in(10,20)
--4)Give orders for which Unit Price is in the range of <100,200> (including these
--values)or Quantityis equal 10 or 20. Sort the records in anascending order by OrdesID
--(448).
--UWAGA: Zwróæ uwagê na powtarzaj¹ siê rekordy
select OrderID
from dbo.[Order Details] o
where(UnitPrice between 100 and 200)or Quantity in(10,20)
order by OrderID

--5)Give orders for which Unit Price is in the range of <100,200> (including these
--values)or Quantityis equal 10 or 20. Sort the records in ascending order by OrdesID.
--Use DISTINCT operator (360).
Select distinct OrderID
from dbo.[Order Details] o
where(UnitPrice between 100 and 200)or Quantity in(10,20)
order by OrderID

--Podaj zamówienia dla których cena jednostkowa jest z przedia³u <100,200> lub iloœæ
--równa siê 10 lub 20. Posortuj rekordy rosn¹co po ID zamówienia. U¿yj operatora UNION
--ALL bez DISTNICT (455)

--Give orders for which Unit Price is in the range of <100,200> (including these values)
--or Quantityis equal to 10 or 20. Sort the records in ascending order by OrdesID.
--Use UNION ALL operator without DISTINCT (455).
select OrderID
from dbo.[Order Details] o
where UnitPrice between 100 and 200
UNION ALL
select OrderID
from dbo.[Order Details] p
where Quantity in(10,20) 

--Podaj zamówienia dla których cena jednostkowa jest z przedia³u <100,200> lub iloœæ
--równa siê 10 lub 20. Posortuj rekordy rosn¹co po ID zamówienia. U¿yj operatora UNION
--bez DISTNICT (360)

--Give orders for which Unit Price is in the range of <100,200> (including these values)
--or Quantity is equal to 10 or 20. Sort the records in ascending order by OrdesID.
--Use UNION operator without DISTINCT (360).
select OrderID
from dbo.[Order Details] o
where UnitPrice between 100 and 200
UNION
select OrderID
from dbo.[Order Details] o

--Give CustomerID, CompanyName, City and Country of customers who come from the countries
--whose names begin with B letter (11).
select CustomerID, CompanyName, City, Country
from dbo.Customers
where Country like'B%' 



--DATEDIFF
--DATEDIFF (datepart, startdate, enddate ) – ró¿nica pomiêdzy dwiema datami.
--*datepart - tu wstawiamy dd/mm/yy w zaleznoœci w jakich jednostkach chcemy uzyskaæ wynik
--*startdate - tu wstawiamy datê pocz¹tkow¹
--*startdate - tu wstawiamy datê koñcow¹
--Funkcja GETDATE() - zwraca datê dzisiejsz¹
SELECT FirstName, LastName, BirthDate, DATEDIFF ( dd , BirthDate , GETDATE() ) as
'Wiek w dniach'
FROM dbo.Employees
SELECT FirstName, LastName, BirthDate, DATEDIFF ( mm , BirthDate , GETDATE() ) as
'Wiek w miesi¹cach'
FROM dbo.Employees
SELECT FirstName, LastName, BirthDate, DATEDIFF ( yy , BirthDate , GETDATE() ) as
'Wiek w latach'
FROM dbo.Employees