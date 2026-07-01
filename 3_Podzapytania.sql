--Wybraæ zamówienia, w których fracht by³ wiêkszy od œredniego. Dane posortuj po
--frachcie (242)
select *
from dbo.Orders
where Freight > (select Avg(Freight)
from dbo.Orders)
order by Freight
--Podaæ te stany magazynu, które s¹ wiêksze od œredniego stanu magazynu. Dane
--posortuj malej¹co po stanie magazynu (25)
select ProductID, UnitsInStock
from dbo.Products
where UnitsInStock > (select Avg(UnitsInStock)
from dbo.Products)
order by UnitsInStock desc
--Podaj koszty przesy³ki do poszczególnych krajów odbiorcy (21)
select ShipCountry, sum(Freight)
from dbo.Orders
group by ShipCountry
--Modyfikacje
select count (OrderID), ShipCountry, avg(Freight),
count(OrderID)*avg(Freight), 0.14*count(OrderID)*avg(Freight)
from dbo.Orders
group by ShipCountry