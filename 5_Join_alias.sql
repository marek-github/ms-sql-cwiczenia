--Proszê wybraæ wartoœci CategoryName z tabeli Categories oraz ProductName,
--UnitPrice, UnitsInStock z tabeli Products z bazy Northwind dla produktów,
--których stan (UnitsInStock) jest równy 0.
select CategoryName, ProductName, UnitPrice, UnitsInStock from categories,
products where categories.CategoryId = products.CategoryID and UnitsInStock = 0

-- Proszê wybraæ wartoœci CategoryName z tabeli Categories oraz ProductName,
--UnitPrice, UnitsInStock z tabeli Products z bazy Northwind dla produktów,
--których stan w magazynie jest równy 0 (5)
select CategoryName, ProductName, UnitPrice, UnitsInStock from categories 
inner join products on categories.CategoryId = products.CategoryID where
UnitsInStock = 0

--Proszê podaæ imiê i nazwisko pracowników oraz terytoria, na których oni pracuj¹.
--Wskazówka: Po³¹czenie danych pracowników i opisu terytorium nale¿y zrobiæ
--poprzez tabelê employeeterritories (49)
select LastName, FirstName, TerritoryDescription from employees inner join
employeeterritories on employees.EmployeeID = employeeterritories.EmployeeID
inner join territories on employeeterritories.TerritoryID = territories.TerritoryID

--Podaj imiê i nazwisko pracowników którzy obs³ugiwali klientów z USA lub Londynu (9)
select distinct LastName, FirstName, [Employees].[Country], [Employees].[City]
from employees inner join orders on [dbo].[Employees].[EmployeeID] =
[dbo].[Orders].[EmployeeID]
inner join [dbo].[Customers] on
[dbo].[Customers].[CustomerID]=[dbo].[Orders].[CustomerID]
Where [dbo].[Customers].[Country]= 'USA' or [dbo].[Customers].[City] = 'London'

--Proszê wybraæ wartoœci CompanyName, ContactName, Phone z tabeli Suppliers
--oraz ProductName, UnitPrice, UnitsInStock z tabeli Products z bazy Northwind dla
--produktów, których stan jest równy 0 (5)
select CompanyName, ContactName, Phone, ProductName, UnitPrice,
UnitsInStock from suppliers inner join products on suppliers.SupplierId =
products.SupplierID where UnitsInStock = 0

--Proszê wybraæ wszystkie wartoœci z tabeli Territories oraz z tabeli Region z bazy
--Northwind i z³¹czyæ je lewostronnie (53).
select territories.*, region.* from territories left outer join region on
territories.RegionId = region.RegionID

--Proszê wybraæ wszystkie wartoœci z tabeli Territories oraz z tabeli Region z bazy
--Northwind i z³¹czyæ je prawostronnie.
select territories.*, region.* from territories right join region on
territories.RegionId = region.RegionID

--Proszê wybraæ wszystkie wartoœci z tabeli Territories oraz z tabeli Region z bazy
--Northwind i z³¹czyæ je prawostronnie nadaj¹c tabelom w³asne nazwy.
select t.*, r.* from territories t right join region r on
t.RegionId = r.RegionID

