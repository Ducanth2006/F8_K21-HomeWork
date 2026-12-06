-- b1.1
select CustomerID , upper(FullName),substring(Email,instr(Email,'@')),datediff(curdate(),CreatedAt) from Customers 
-- b1.2
with revenue as (select OrderID,sum(Quantity*UnitPrice) as Tong_tien from OrderItems group by(OrderId))
select month(OrderDate) as Thang,count(o.OrderID) as So_Luong ,format(sum(revenue.Tong_tien),0),format(round(avg(revenue.Tong_tien)),0) as Doanh_thu
from Orders o 
left join revenue on revenue.OrderID = o.OrderID
where o.status ='Completed' and o.OrderDate >= '2026-01-01' and o.OrderDate < '2027-01-01'
group by(month(o.OrderDate));
-- b1.3
with category_sales as (
select c.CategoryName,sum(oi.quantity) as Tong_so_luong ,sum(oi.Quantity*oi.UnitPrice) as Tong_doanh_thu
from OrderItems oi
join Orders o on o.OrderID=oi.OrderID
join Products p on oi.ProductID=p.ProductID
join Categories c on c.CategoryID=p.CategoryID
where o.status ='Completed'
group by (c.CategoryName))
select * from category_sales ca
where ca.Tong_so_luong >=3 and ca.Tong_doanh_thu >= 20000000
-- b1.4
with completed_customer as (
select c.City, count(distinct o.CustomerID) as so_luong_khach 
from Customers c
join Orders o on o.CustomerID= c.CustomerID
where o.Status='Completed'  
group by (c.City)
)
select City from completed_customer c
where c.so_luong_khach >= 2