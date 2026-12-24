-- =====================================================================
-- 04_queries.sql · Search, tracking and report queries (SELECT)
-- Lenovo Exclusive Store, Mid Valley · OCC 7 Team 3 · WIA2001
-- Owner:    Kan Hoi Yeng (Janesa)  ·  Checked by: Chu Xuan Pei
-- Run as:   lenovo_store (never SYSTEM)
-- Rule:     only the owner edits this file; others comment or send fixes.
-- ---------------------------------------------------------------------
-- How to run:
--   1. Rebuild first with 00_run_all.sql.
--   2. Click inside one query and press Ctrl+Enter, so the result shows as
--      a grid. Screenshot it as Q01.png to Q11.png.
--   Nothing here changes data, so the queries can run in any order.
--
-- Contents (at least one query per user requirement):
--   Search   Q1 serial number · Q2 products · Q3 customer records
--   Track    Q4 low stock · Q5 stock against serial units · Q6 returns
--   Report   Q7 daily sales · Q8 net daily sales · Q9 staff incentives
--            Q10 above-average customers · Q11 items never sold
-- =====================================================================


-- =====================================================================
-- SEARCH
-- =====================================================================

-- Q1 · Serial number lookup: which item, its status, and who bought it
-- Shows: 4 joins. LEFT JOIN keeps units that have not been sold yet.
SELECT su.SerialNo, i.ItemName, i.ModelNumber, su.Status,
       pl.PurchaseID AS InvoiceNo, p.PurchaseDateTime, c.FullName AS Customer, c.PhoneNo
FROM   serial_unit su
JOIN   inventory i          ON i.ItemID      = su.ItemID
LEFT JOIN purchase_line pl  ON pl.SerialNo   = su.SerialNo
LEFT JOIN purchase p        ON p.PurchaseID  = pl.PurchaseID
LEFT JOIN customer c        ON c.CustomerID  = p.CustomerID
WHERE  su.SerialNo = 'LNV-I001-02';

-- Q2 · Product search by name, barcode, category or brand
-- Shows: LIKE with OR. UPPER makes the search ignore capital letters.
SELECT ItemID, Barcode, ItemName, Category, Brand, UnitPrice, QtyOnHand
FROM   inventory
WHERE  UPPER(ItemName) LIKE '%THINKPAD%'
   OR  UPPER(Barcode)  LIKE '%THINKPAD%'
   OR  UPPER(Category) LIKE '%THINKPAD%'
   OR  UPPER(Brand)    LIKE '%THINKPAD%'
ORDER  BY ItemName;

-- Q3 · Customer search by name or phone, with their number of purchases
-- Shows: LEFT JOIN with COUNT and GROUP BY, so a customer with 0 purchases still appears.
SELECT c.CustomerID, c.FullName, c.PhoneNo, c.Email,
       COUNT(p.PurchaseID) AS Purchases, MAX(p.PurchaseDateTime) AS LastPurchase
FROM   customer c
LEFT JOIN purchase p ON p.CustomerID = c.CustomerID
WHERE  UPPER(c.FullName) LIKE '%WONG%' OR c.PhoneNo = '0131000002'
GROUP  BY c.CustomerID, c.FullName, c.PhoneNo, c.Email
ORDER  BY c.CustomerID;


-- =====================================================================
-- TRACK
-- =====================================================================

-- Q4 · Low-stock alerts: active items at or below their reorder level (BR5)
-- Shows: a query on the view v_low_stock.
SELECT * FROM v_low_stock ORDER BY QtyOnHand, ItemID;

-- Q5 · Stock against serial units: the two counts should always agree
-- Shows: a grouped subquery, LEFT JOIN, NVL and CASE.
SELECT i.ItemID, i.ItemName, i.QtyOnHand, NVL(u.InStock, 0) AS UnitsInStock,
       CASE WHEN i.QtyOnHand = NVL(u.InStock, 0) THEN 'OK' ELSE 'MISMATCH' END AS StockCheck
FROM   inventory i
LEFT JOIN (SELECT ItemID, COUNT(*) AS InStock
           FROM   serial_unit
           WHERE  Status = 'In stock'
           GROUP  BY ItemID) u ON u.ItemID = i.ItemID
WHERE  i.IsSerialised = 'Y'
ORDER  BY i.ItemID;

-- Q6 · Returns and refunds: item, serial number, customer, approver and refund
-- Shows: 5 joins. LEFT JOIN staff keeps returns that nobody has approved yet.
SELECT r.ReturnID, r.ReturnDate, i.ItemName, l.SerialNo, c.FullName AS Customer,
       r.Reason, r.Status, s.FullName AS HandledBy, r.RefundAmount
FROM   return_refund r
JOIN   purchase_line l ON l.PurchaseID = r.PurchaseID AND l.LineNo = r.LineNo
JOIN   purchase p      ON p.PurchaseID = l.PurchaseID
JOIN   inventory i     ON i.ItemID     = l.ItemID
JOIN   customer c      ON c.CustomerID = p.CustomerID
LEFT JOIN staff s      ON s.StaffID    = r.ApprovedBy
ORDER  BY r.ReturnID;


-- =====================================================================
-- REPORT
-- =====================================================================

-- Q7 · Daily sales by category and payment method, November 2026 (for Accounts)
-- Shows: 2 joins, GROUP BY, COUNT(DISTINCT) and SUM.
SELECT TRUNC(p.PurchaseDateTime) AS SaleDate, i.Category, p.PaymentMethod,
       COUNT(DISTINCT p.PurchaseID) AS Invoices, SUM(l.Quantity) AS UnitsSold,
       SUM(l.Quantity * l.UnitPrice) AS GrossSales
FROM   purchase p
JOIN   purchase_line l ON l.PurchaseID = p.PurchaseID
JOIN   inventory i     ON i.ItemID     = l.ItemID
WHERE  p.PurchaseDateTime >= DATE '2026-11-01' AND p.PurchaseDateTime < DATE '2026-12-01'
GROUP  BY TRUNC(p.PurchaseDateTime), i.Category, p.PaymentMethod
ORDER  BY SaleDate, i.Category;

-- Q8 · Net daily sales for Accounts: gross sales - discounts - approved refunds
-- Shows: two inline subqueries with their own totals, joined by date.
-- FULL OUTER JOIN keeps days that have a refund but no sale.
SELECT NVL(d.SaleDate, r.RefundDate) AS ReportDate,
       NVL(d.GrossSales, 0) AS GrossSales, NVL(d.Discounts, 0) AS Discounts,
       NVL(r.Refunds, 0) AS Refunds,
       NVL(d.GrossSales, 0) - NVL(d.Discounts, 0) - NVL(r.Refunds, 0) AS NetSales
FROM  (SELECT TRUNC(PurchaseDateTime) AS SaleDate,
              SUM(Subtotal) AS GrossSales, SUM(DiscountAmount) AS Discounts
       FROM   v_invoice_total
       GROUP  BY TRUNC(PurchaseDateTime)) d
FULL OUTER JOIN
      (SELECT TRUNC(ReturnDate) AS RefundDate, SUM(RefundAmount) AS Refunds
       FROM   return_refund
       WHERE  Status = 'Approved'
       GROUP  BY TRUNC(ReturnDate)) r
  ON r.RefundDate = d.SaleDate
ORDER BY ReportDate;

-- Q9 · Monthly staff incentives, November 2026 (for the Manager, BR8)
-- Shows: v_staff_incentive, a view built on the view v_invoice_total.
SELECT * FROM v_staff_incentive WHERE SalesMonth = '2026-11' ORDER BY Incentive DESC;

-- Q10 · Customers who spent more than the average customer
-- Shows: HAVING with a nested AVG(SUM(...)). Walk-in sales are left out.
SELECT c.CustomerID, c.FullName, COUNT(*) AS Purchases, SUM(v.TotalAmount) AS TotalSpent
FROM   customer c
JOIN   v_invoice_total v ON v.CustomerID = c.CustomerID
GROUP  BY c.CustomerID, c.FullName
HAVING SUM(v.TotalAmount) > (SELECT AVG(SUM(TotalAmount))
                             FROM   v_invoice_total
                             WHERE  CustomerID IS NOT NULL
                             GROUP  BY CustomerID)
ORDER  BY TotalSpent DESC;

-- Q11 · Items that have never been sold
-- Shows: NOT EXISTS with a correlated subquery.
SELECT i.ItemID, i.ItemName, i.Category, i.UnitPrice, i.QtyOnHand
FROM   inventory i
WHERE  NOT EXISTS (SELECT 1 FROM purchase_line l WHERE l.ItemID = i.ItemID)
ORDER  BY i.ItemID;
