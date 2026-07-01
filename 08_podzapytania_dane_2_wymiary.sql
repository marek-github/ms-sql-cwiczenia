--Zadanie 1
--Stworzyæ zapytanie aby uzyskaæ poni¿szy wynik:
--Czyli numer doradcy i liczbê decyzji przez niego podjêtych na TAK i na NIE
--Policz w dwóch oddzielnych zapytaniach ile zosta³o wydanych decyzji na TAK (13), a ile
--na NIE (15)
select count(*) from dbo.dane1 where decyzja='TAK' (13)
select count(*) from dbo.dane1 where decyzja='NIE' (15) 

select NrDoradcy,
(select count(*) from dbo.dane1 where decyzja='TAK' and NrDoradcy=z1.NrDoradcy) TAK,
(select count(*) from dbo.dane1 where decyzja='NIE' and NrDoradcy=z1.NrDoradcy) NIE
from dbo.dane1 z1 
