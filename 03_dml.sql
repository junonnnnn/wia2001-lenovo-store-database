-- =====================================================================
-- 03_dml.sql · Business scenarios (UPDATE / DELETE / INSERT)
-- Lenovo Exclusive Store, Mid Valley · OCC 7 Team 3 · WIA2001
-- Owner:    Chu Xuan Pei  ·  Checked by: Peng Yi Hao
-- Run as:   lenovo_store (never SYSTEM), with F5 (Run Script)
-- Rule:     only the owner edits this file; others comment or send fixes.
-- ---------------------------------------------------------------------
-- How to run:
--   1. Rebuild first with 00_run_all.sql.
--   2. Run the SETUP block once, then run one scenario at a time
--      (highlight it, press F5) and screenshot it: D01.png to D07.png.
--   Each scenario can run only once per rebuild. To repeat, run 00 again.
--
-- Rows this file needs from 02_seed.sql:
--   staff         S002 (Supervisor or Manager), S003 and S007 (Active)
--   customer      C001; C015 with no purchases
--   inventory     I001 Laptop, serialised, at least 1 in stock
--                 I002 Laptop, serialised
--                 I003 Accessory, not serialised, at least 2 in stock
--                 I004 Monitor that has already been sold
--   serial_unit   LNV-I001-01 (item I001, 'In stock')
--   supply_order  SO010 (item I002, QtyOrdered 2, QtyReceived 0, 'Ordered')
--                 at least one 'Cancelled' order
--   return_refund R001 ('Pending', ItemCondition 'Defective'),
--                 for a laptop sold at RM4299 or more
-- Must NOT be in 02_seed.sql, because this file creates them:
--   purchase INV9001, serial units LNV-I002-91 and LNV-I002-92
-- =====================================================================

-- SETUP: keeps the output columns narrow enough for screenshots
SET LINESIZE 150
COLUMN Stage    FORMAT A7
COLUMN ItemName FORMAT A32
COLUMN FullName FORMAT A24


-- =====================================================================
-- D01 · Make a sale
-- Shows: BR1 (sale with payment), BR2 (laptop has a customer), BR3 (serial no.)
-- Expect: I001 stock -1, I003 stock -2, serial unit becomes Sold.
--         UnitPrice is left out: trg_line_sale copies it from inventory.
-- =====================================================================
SELECT 'BEFORE' AS Stage, ItemID, ItemName, QtyOnHand FROM inventory WHERE ItemID IN ('I001','I003') ORDER BY ItemID;
SELECT 'BEFORE' AS Stage, SerialNo, Status FROM serial_unit WHERE SerialNo = 'LNV-I001-01';

INSERT INTO purchase (PurchaseID, CustomerID, StaffID, PaymentMethod)
VALUES ('INV9001', 'C001', 'S003', 'Card');
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity)
VALUES ('INV9001', 1, 'I001', 'LNV-I001-01', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity)
VALUES ('INV9001', 2, 'I003', 2);
COMMIT;

SELECT 'AFTER' AS Stage, ItemID, ItemName, QtyOnHand FROM inventory WHERE ItemID IN ('I001','I003') ORDER BY ItemID;
SELECT 'AFTER' AS Stage, SerialNo, Status FROM serial_unit WHERE SerialNo = 'LNV-I001-01';


-- =====================================================================
-- D02 · Receive a supply order
-- Shows: BR4 (stock is added on receipt), BR3 (each unit has its own serial no.)
-- Expect: I002 stock +2, order becomes Received, 2 new serial units.
-- =====================================================================
SELECT 'BEFORE' AS Stage, o.SupplyOrderID, o.QtyOrdered, o.QtyReceived, o.Status, i.ItemID, i.QtyOnHand
FROM   supply_order o JOIN inventory i ON i.ItemID = o.ItemID
WHERE  o.SupplyOrderID = 'SO010';

UPDATE supply_order
SET    QtyReceived = QtyOrdered, SupplierInvoiceNo = 'INV-0889'
WHERE  SupplyOrderID = 'SO010';
INSERT INTO serial_unit (SerialNo, ItemID) VALUES ('LNV-I002-91', 'I002');
INSERT INTO serial_unit (SerialNo, ItemID) VALUES ('LNV-I002-92', 'I002');
COMMIT;

SELECT 'AFTER' AS Stage, o.SupplyOrderID, o.QtyOrdered, o.QtyReceived, o.Status, i.ItemID, i.QtyOnHand
FROM   supply_order o JOIN inventory i ON i.ItemID = o.ItemID
WHERE  o.SupplyOrderID = 'SO010';
SELECT SerialNo, ItemID, Status FROM serial_unit WHERE SerialNo IN ('LNV-I002-91','LNV-I002-92') ORDER BY SerialNo;


-- =====================================================================
-- D03 · Approve a refund
-- Shows: BR6 (defective laptop), BR7 (approved by management before it is paid)
-- Expect: return becomes Approved, serial unit becomes Defective.
--         Stock does not change, because a defective unit can't be resold.
-- =====================================================================
SELECT 'BEFORE' AS Stage, r.ReturnID, r.Status, r.ApprovedBy, r.RefundAmount, u.SerialNo, u.Status AS UnitStatus
FROM   return_refund r
JOIN   purchase_line l ON l.PurchaseID = r.PurchaseID AND l.LineNo = r.LineNo
JOIN   serial_unit u   ON u.SerialNo = l.SerialNo
WHERE  r.ReturnID = 'R001';

UPDATE return_refund
SET    Status = 'Approved', ApprovedBy = 'S002', RefundAmount = 4299
WHERE  ReturnID = 'R001';
COMMIT;

SELECT 'AFTER' AS Stage, r.ReturnID, r.Status, r.ApprovedBy, r.RefundAmount, u.SerialNo, u.Status AS UnitStatus
FROM   return_refund r
JOIN   purchase_line l ON l.PurchaseID = r.PurchaseID AND l.LineNo = r.LineNo
JOIN   serial_unit u   ON u.SerialNo = l.SerialNo
WHERE  r.ReturnID = 'R001';


-- =====================================================================
-- D04 · Change a price (10% off all monitors)
-- Shows: P3 (old invoices keep the price that was charged)
-- Expect: CurrentPrice drops by 10%, InvoicePrice stays the same.
--         The UPDATE changes every monitor; the check shows one (I004).
-- =====================================================================
SELECT 'BEFORE' AS Stage, i.ItemID, i.ItemName, i.UnitPrice AS CurrentPrice, l.PurchaseID, l.UnitPrice AS InvoicePrice
FROM   inventory i JOIN purchase_line l ON l.ItemID = i.ItemID
WHERE  i.ItemID = 'I004'
ORDER  BY i.ItemID, l.PurchaseID;

UPDATE inventory
SET    UnitPrice = ROUND(UnitPrice * 0.9, 2)
WHERE  Category = 'Monitor';
COMMIT;

SELECT 'AFTER' AS Stage, i.ItemID, i.ItemName, i.UnitPrice AS CurrentPrice, l.PurchaseID, l.UnitPrice AS InvoicePrice
FROM   inventory i JOIN purchase_line l ON l.ItemID = i.ItemID
WHERE  i.ItemID = 'I004'
ORDER  BY i.ItemID, l.PurchaseID;


-- =====================================================================
-- D05 · Deactivate a staff member
-- Shows: staff who leave are marked Inactive, not deleted, so their old
--        sales stay on record. Test T21 shows they can no longer sell.
-- Expect: S007 changes from Active to Inactive.
-- =====================================================================
SELECT 'BEFORE' AS Stage, StaffID, FullName, Role, Status FROM staff WHERE StaffID = 'S007';

UPDATE staff
SET    Status = 'Inactive'
WHERE  StaffID = 'S007';
COMMIT;

SELECT 'AFTER' AS Stage, StaffID, FullName, Role, Status FROM staff WHERE StaffID = 'S007';


-- =====================================================================
-- D06 · Delete cancelled supply orders
-- Shows: DELETE with a condition; other orders are not touched.
-- Expect: the Cancelled row disappears, the other counts stay the same.
-- =====================================================================
SELECT 'BEFORE' AS Stage, Status, COUNT(*) AS Orders FROM supply_order GROUP BY Status ORDER BY Status;

DELETE FROM supply_order
WHERE  Status = 'Cancelled';
COMMIT;

SELECT 'AFTER' AS Stage, Status, COUNT(*) AS Orders FROM supply_order GROUP BY Status ORDER BY Status;


-- =====================================================================
-- D07 · Delete a customer with no purchase history
-- Shows: DELETE with a nested query. NOT EXISTS protects customers who
--        have purchases: C001 is also in the list but is not deleted.
-- Expect: 1 row deleted. C015 disappears, C001 stays.
-- =====================================================================
SELECT 'BEFORE' AS Stage, c.CustomerID, c.FullName,
       (SELECT COUNT(*) FROM purchase p WHERE p.CustomerID = c.CustomerID) AS Purchases
FROM   customer c WHERE c.CustomerID IN ('C001','C015') ORDER BY c.CustomerID;

DELETE FROM customer c
WHERE  c.CustomerID IN ('C001','C015')
AND    NOT EXISTS (SELECT 1 FROM purchase p WHERE p.CustomerID = c.CustomerID);
COMMIT;

SELECT 'AFTER' AS Stage, c.CustomerID, c.FullName,
       (SELECT COUNT(*) FROM purchase p WHERE p.CustomerID = c.CustomerID) AS Purchases
FROM   customer c WHERE c.CustomerID IN ('C001','C015') ORDER BY c.CustomerID;
