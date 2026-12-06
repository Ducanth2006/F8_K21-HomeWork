-- 2.1
with customer_spending as (
select c.CustomerID,c.FullName,count(o.OrderID) as so_don ,sum(oi.Quantity*oi.UnitPrice) as tong_chi_tieu from Customers c 
left join Orders o on o.CustomerID= c.CustomerID
left join OrderItems oi on oi.OrderID=o.OrderID
where o.Status="Completed" 
group by c.CustomerID,c.FullName
)
select sp.FullName, tong_chi_tieu from customer_spending sp 
left  join Customers c on c.CustomerID=sp.CustomerID
having tong_chi_tieu >= ( select avg(tong_chi_tieu) from customer_spending 
)
-- 2.2 
select  p.ProductName 
from Products p
where not exists(
   select * from Orders o 
   join OrderItems oi on o.OrderID=oi.OrderID
   where p.ProductID =oi.ProductID and o.Status="Completed"
)
-- 2.3. Với mỗi danh mục, tìm sản phẩm có giá cao nhất. Bắt buộc dùng correlated subquery.
-- CategoryName |  ProductName | Price 
-- những bảng cần dùng là Products , Categories 
-- subquery là dùng cho thằng nào 
select c.CategoryName , p.ProductName, p.Price from  Categories c
join Products p  on c.CategoryID = p.CategoryID
where p.Price = (
	select max(p2.Price)
    from Products p2 
    where p2.CategoryID =c.CategoryID
)
 ;
-- 2.4 
CREATE TEMPORARY TABLE customer_summary (
    CustomerID INT PRIMARY KEY,
    FullName VARCHAR(100),
    TotalOrders INT DEFAULT 0,
    TotalSpent DECIMAL(15,2) DEFAULT 0,
    LastOrderDate DATETIME,
    Tier VARCHAR(20) DEFAULT NULL
);
insert into customer_summary ( 
CustomerID,FullName,TotalOrders,TotalSpent,LastOrderDate
)
select c.CustomerID, c.FullName,count(distinct o.OrderID) as TotalOrders ,coalesce(sum(oi.UnitPrice * oi.Quantity),0) as TotalSpent ,max(o.OrderDate) as LastOrderDate  from Customers c 
left join Orders o on o.CustomerID=c.CustomerID and o.Status="Completed"
left  join OrderItems oi on oi.OrderID=o.OrderID
group by c.CustomerID, c.FullName

SET SQL_SAFE_UPDATES = 0;
update customer_summary cs 
set Tier = case 
	when TotalSpent >=50000000 then 'VIP'
    when TotalSpent >=20000000 then 'Gold'
    else 'Normal'
end     ;

DROP TEMPORARY TABLE IF EXISTS customer_summary;