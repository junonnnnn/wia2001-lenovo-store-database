-- =====================================================================
-- 06_tests.sql · Tests: one pass and one fail per rule
-- Lenovo Exclusive Store, Mid Valley · OCC 7 Team 3 · WIA2001
-- Owner:    Yughendraa Karmukilan  ·  Checked by: Kan Hoi Yeng (Janesa)
-- Run as:   lenovo_store (never SYSTEM), with F5 (Run Script)
-- Rule:     only the owner edits this file; others comment or send fixes.
-- ---------------------------------------------------------------------
-- How to use:
--   1. Rebuild first: run 00_run_all.sql.
--   2. Run SECTION 0 (test data) once. It creates a few rows whose IDs all start
--      with ZT, so they never clash with 02_seed.sql, and it COMMITs them.
--   3. Run each test block on its own: highlight from its "-- Txx" line down to
--      its ROLLBACK; and press F5. Take the screenshot (T05.png etc.).
--   4. At the very end, run SECTION 99 (clean-up) to remove the ZT rows.
--   Every test that changes data ends with ROLLBACK; so the next test starts clean.
--   Expected errors are meant to happen. They are the evidence for the report.
-- =====================================================================

SET SERVEROUTPUT ON
SET ECHO ON

-- =====================================================================
-- SECTION 0 · Test data (run once, after a rebuild)
-- =====================================================================
INSERT INTO staff (StaffID, FullName, PhoneNo, Username, PasswordHash, Role, SupervisorID)
VALUES ('ZTM', 'Test Manager',    '0100000001', 'zt_manager',    'x', 'Manager',    NULL);
INSERT INTO staff (StaffID, FullName, PhoneNo, Username, PasswordHash, Role, SupervisorID)
VALUES ('ZTS', 'Test Supervisor', '0100000002', 'zt_supervisor', 'x', 'Supervisor', 'ZTM');
INSERT INTO staff (StaffID, FullName, PhoneNo, Username, PasswordHash, Role, SupervisorID)
VALUES ('ZTC', 'Test Cashier',    '0100000003', 'zt_cashier',    'x', 'Cashier',    'ZTS');
INSERT INTO staff (StaffID, FullName, PhoneNo, Username, PasswordHash, Role, SupervisorID, Status)
VALUES ('ZTI', 'Test Inactive',   '0100000004', 'zt_inactive',   'x', 'Cashier',    'ZTS', 'Inactive');

INSERT INTO customer (CustomerID, FullName, PhoneNo) VALUES ('ZTCU1', 'Test Customer', '0190000001');

INSERT INTO supplier (SupplierID, SupplierName, PhoneNo) VALUES ('ZTSUP', 'Test Supplier', '0380000001');

-- ZTLAP = serialised laptop (RM 3000, 10 in stock); ZTACC = accessory (RM 50, 10 in stock)
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel)
VALUES ('ZTLAP', 'ZTBAR1', 'Test Laptop',    'ZT-L1', 'Laptop',    'Y', 3000, 10, 3);
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel)
VALUES ('ZTACC', 'ZTBAR2', 'Test Accessory', 'ZT-A1', 'Accessory', 'N', 50,   10, 3);

INSERT INTO serial_unit (SerialNo, ItemID) VALUES ('ZTSN1', 'ZTLAP');
INSERT INTO serial_unit (SerialNo, ItemID) VALUES ('ZTSN2', 'ZTLAP');

INSERT INTO supply_order (SupplyOrderID, SupplierInvoiceNo, SupplierID, ItemID, QtyOrdered, QtyReceived, UnitCost)
VALUES ('ZTSO1', 'ZTINV1', 'ZTSUP', 'ZTLAP', 5, 0, 2000);
COMMIT;

-- =====================================================================
-- CUSTOMER / KEY TESTS
-- =====================================================================

-- T01 · Primary key · expect ORA-00001 (PK_CUSTOMER)
INSERT INTO customer (CustomerID, FullName, PhoneNo) VALUES ('ZTCU1', 'Duplicate Id', '0190000099');
ROLLBACK;

-- T02 · Unique phone (customer) · expect ORA-00001 (UQ_CUSTOMER_PHONE)
INSERT INTO customer (CustomerID, FullName, PhoneNo) VALUES ('ZTCU2', 'Duplicate Phone', '0190000001');
ROLLBACK;

-- T03 · Foreign key · expect ORA-02291 (FK_PURCHASE_STAFF), parent key not found
INSERT INTO purchase (PurchaseID, CustomerID, StaffID, PaymentMethod)
VALUES ('ZTP03', 'ZTCU1', 'S999', 'Cash');
ROLLBACK;

-- T04 · Can't delete with history · expect ORA-02292 (FK_PURCHASE_CUSTOMER), child record found
INSERT INTO purchase (PurchaseID, CustomerID, StaffID, PaymentMethod)
VALUES ('ZTP04', 'ZTCU1', 'ZTC', 'Cash');
DELETE FROM customer WHERE CustomerID = 'ZTCU1';
ROLLBACK;

-- =====================================================================
-- CHECK CONSTRAINTS
-- =====================================================================

-- T05 · Positive quantity · expect ORA-02290 (CK_LINE_QTY)
INSERT INTO purchase (PurchaseID, CustomerID, StaffID, PaymentMethod)
VALUES ('ZTP05', NULL, 'ZTC', 'Cash');
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity, UnitPrice)
VALUES ('ZTP05', 1, 'ZTACC', NULL, 0, 50);
ROLLBACK;

-- T06 · Received <= ordered · expect ORA-02290 (CK_SO_RECEIVED)
UPDATE supply_order SET QtyReceived = QtyOrdered + 1 WHERE SupplyOrderID = 'ZTSO1';
ROLLBACK;

-- T07 · Reorder level 3-5 (BR5) · expect ORA-02290 (CK_INV_REORDER)
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel)
VALUES ('ZTBAD', 'ZTBAR9', 'Bad Reorder', 'ZT-B1', 'Accessory', 'N', 20, 5, 10);
ROLLBACK;

-- T08 · Only the manager has no supervisor (BR8) · expect ORA-02290 (CK_STAFF_MANAGER)
INSERT INTO staff (StaffID, FullName, PhoneNo, Username, PasswordHash, Role, SupervisorID)
VALUES ('ZTX', 'Cashier No Boss', '0100000009', 'zt_nosup', 'x', 'Cashier', NULL);
ROLLBACK;

-- =====================================================================
-- SALES (triggers)
-- =====================================================================

-- T09 · Sale reduces stock (pass) · expect QtyOnHand 10 -> 8 (drops by exactly 2)
SELECT ItemID, QtyOnHand FROM inventory WHERE ItemID = 'ZTACC';
INSERT INTO purchase (PurchaseID, CustomerID, StaffID, PaymentMethod)
VALUES ('ZTP09', NULL, 'ZTC', 'Cash');
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity, UnitPrice)
VALUES ('ZTP09', 1, 'ZTACC', NULL, 2, 50);
SELECT ItemID, QtyOnHand FROM inventory WHERE ItemID = 'ZTACC';
ROLLBACK;

-- T10 · Serial unit marked Sold (pass) · expect Status 'In stock' -> 'Sold'
SELECT SerialNo, Status FROM serial_unit WHERE SerialNo = 'ZTSN1';
INSERT INTO purchase (PurchaseID, CustomerID, StaffID, PaymentMethod)
VALUES ('ZTP10', 'ZTCU1', 'ZTC', 'Card');
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity, UnitPrice)
VALUES ('ZTP10', 1, 'ZTLAP', 'ZTSN1', 1, 3000);
SELECT SerialNo, Status FROM serial_unit WHERE SerialNo = 'ZTSN1';
ROLLBACK;

-- T11 · Can't sell a sold unit · expect ORA-20004 on the second line
INSERT INTO purchase (PurchaseID, CustomerID, StaffID, PaymentMethod)
VALUES ('ZTP11', 'ZTCU1', 'ZTC', 'Card');
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity, UnitPrice)
VALUES ('ZTP11', 1, 'ZTLAP', 'ZTSN1', 1, 3000);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity, UnitPrice)
VALUES ('ZTP11', 2, 'ZTLAP', 'ZTSN1', 1, 3000);
ROLLBACK;

-- T12 · Not enough stock · expect ORA-20002
INSERT INTO purchase (PurchaseID, CustomerID, StaffID, PaymentMethod)
VALUES ('ZTP12', NULL, 'ZTC', 'Cash');
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity, UnitPrice)
VALUES ('ZTP12', 1, 'ZTACC', NULL, 999, 50);
ROLLBACK;

-- T13 · Laptop needs a customer (BR2) · expect ORA-20006
INSERT INTO purchase (PurchaseID, CustomerID, StaffID, PaymentMethod)
VALUES ('ZTP13', NULL, 'ZTC', 'Cash');
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity, UnitPrice)
VALUES ('ZTP13', 1, 'ZTLAP', 'ZTSN2', 1, 3000);
ROLLBACK;

-- T14 · Accessory without a customer (pass) · expect both rows inserted
INSERT INTO purchase (PurchaseID, CustomerID, StaffID, PaymentMethod)
VALUES ('ZTP14', NULL, 'ZTC', 'Cash');
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity, UnitPrice)
VALUES ('ZTP14', 1, 'ZTACC', NULL, 1, 50);
SELECT PurchaseID, CustomerID, TotalAmount FROM v_invoice_total WHERE PurchaseID = 'ZTP14';
ROLLBACK;

-- T15 · Price copied (pass) · expect the old invoice total unchanged after a price change
-- The line price is left NULL on purpose: the trigger copies today's price (RM 50) onto the line.
INSERT INTO purchase (PurchaseID, CustomerID, StaffID, PaymentMethod)
VALUES ('ZTP15', NULL, 'ZTC', 'Cash');
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity, UnitPrice)
VALUES ('ZTP15', 1, 'ZTACC', NULL, 2, NULL);
SELECT PurchaseID, TotalAmount FROM v_invoice_total WHERE PurchaseID = 'ZTP15';   -- before: 100
UPDATE inventory SET UnitPrice = 60 WHERE ItemID = 'ZTACC';
SELECT PurchaseID, TotalAmount FROM v_invoice_total WHERE PurchaseID = 'ZTP15';   -- after: still 100
ROLLBACK;

-- =====================================================================
-- SUPPLY
-- =====================================================================

-- T16 · Receiving adds stock (BR4) (pass) · expect QtyOnHand 10 -> 15 and Status 'Received'
SELECT QtyOnHand FROM inventory WHERE ItemID = 'ZTLAP';
UPDATE supply_order SET QtyReceived = QtyOrdered WHERE SupplyOrderID = 'ZTSO1';
SELECT QtyOnHand FROM inventory WHERE ItemID = 'ZTLAP';
SELECT SupplyOrderID, QtyOrdered, QtyReceived, Status FROM supply_order WHERE SupplyOrderID = 'ZTSO1';
ROLLBACK;

-- =====================================================================
-- RETURN & REFUND
-- =====================================================================

-- T17 · 7-day return (BR6) · expect ORA-20011 (purchase dated 8 days ago)
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod)
VALUES ('ZTP17', SYSDATE - 8, 'ZTCU1', 'ZTC', 'Card');
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity, UnitPrice)
VALUES ('ZTP17', 1, 'ZTLAP', 'ZTSN1', 1, 3000);
INSERT INTO return_refund (ReturnID, PurchaseID, LineNo, ReturnDate, QtyReturned, Reason, ItemCondition, Status)
VALUES ('ZTR17', 'ZTP17', 1, SYSDATE, 1, 'Defective', 'Defective', 'Pending');
ROLLBACK;

-- T18 · Laptops only (BR6) · expect ORA-20010 (returning an accessory line)
INSERT INTO purchase (PurchaseID, CustomerID, StaffID, PaymentMethod)
VALUES ('ZTP18', NULL, 'ZTC', 'Cash');
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity, UnitPrice)
VALUES ('ZTP18', 1, 'ZTACC', NULL, 1, 50);
INSERT INTO return_refund (ReturnID, PurchaseID, LineNo, ReturnDate, QtyReturned, Reason, ItemCondition, Status)
VALUES ('ZTR18', 'ZTP18', 1, SYSDATE, 1, 'Defective', 'Defective', 'Pending');
ROLLBACK;

-- T19 · Approver role (BR7) · expect ORA-20013 (a Cashier tries to approve)
INSERT INTO purchase (PurchaseID, CustomerID, StaffID, PaymentMethod)
VALUES ('ZTP19', 'ZTCU1', 'ZTC', 'Card');
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity, UnitPrice)
VALUES ('ZTP19', 1, 'ZTLAP', 'ZTSN1', 1, 3000);
INSERT INTO return_refund (ReturnID, PurchaseID, LineNo, ReturnDate, QtyReturned, Reason, ItemCondition, Status, ApprovedBy, RefundAmount)
VALUES ('ZTR19', 'ZTP19', 1, SYSDATE, 1, 'Defective', 'Defective', 'Approved', 'ZTC', 3000);
ROLLBACK;

-- T20 · Refund only when approved (BR7) · expect ORA-02290 (CK_RR_APPROVAL)
INSERT INTO purchase (PurchaseID, CustomerID, StaffID, PaymentMethod)
VALUES ('ZTP20', 'ZTCU1', 'ZTC', 'Card');
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity, UnitPrice)
VALUES ('ZTP20', 1, 'ZTLAP', 'ZTSN1', 1, 3000);
INSERT INTO return_refund (ReturnID, PurchaseID, LineNo, ReturnDate, QtyReturned, Reason, ItemCondition, Status, RefundAmount)
VALUES ('ZTR20', 'ZTP20', 1, SYSDATE, 1, 'Defective', 'Defective', 'Pending', 3000);
ROLLBACK;

-- =====================================================================
-- STAFF
-- =====================================================================

-- T21 · Inactive staff · expect ORA-20020
INSERT INTO purchase (PurchaseID, CustomerID, StaffID, PaymentMethod)
VALUES ('ZTP21', NULL, 'ZTI', 'Cash');
ROLLBACK;

-- =====================================================================
-- REPORTS
-- =====================================================================

-- T22 · Reports add up (pass) · expect Q8's NetSales for today = the manual figure
-- Makes one sale today (RM 100 less RM 10 discount) and compares Q8's logic with a manual SUM.
INSERT INTO purchase (PurchaseID, CustomerID, StaffID, PaymentMethod, DiscountAmount)
VALUES ('ZTP22', NULL, 'ZTC', 'Cash', 10);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity, UnitPrice)
VALUES ('ZTP22', 1, 'ZTACC', NULL, 2, 50);

-- (a) Q8 logic, for today only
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
WHERE NVL(d.SaleDate, r.RefundDate) = TRUNC(SYSDATE);

-- (b) manual SUM straight from the base tables, same day
SELECT (SELECT SUM(l.Quantity * l.UnitPrice)
        FROM purchase_line l JOIN purchase p ON p.PurchaseID = l.PurchaseID
        WHERE TRUNC(p.PurchaseDateTime) = TRUNC(SYSDATE))
     - (SELECT SUM(p.DiscountAmount)
        FROM purchase p
        WHERE TRUNC(p.PurchaseDateTime) = TRUNC(SYSDATE)
          AND EXISTS (SELECT 1 FROM purchase_line l WHERE l.PurchaseID = p.PurchaseID))
     - (SELECT NVL(SUM(RefundAmount), 0)
        FROM return_refund
        WHERE Status = 'Approved' AND TRUNC(ReturnDate) = TRUNC(SYSDATE)) AS ManualNet
FROM dual;
ROLLBACK;

-- =====================================================================
-- SECTION 99 · Clean-up (run once, after all screenshots are taken)
-- =====================================================================
DELETE FROM supply_order WHERE SupplyOrderID = 'ZTSO1';
DELETE FROM serial_unit  WHERE SerialNo IN ('ZTSN1', 'ZTSN2');
DELETE FROM inventory    WHERE ItemID IN ('ZTLAP', 'ZTACC');
DELETE FROM supplier     WHERE SupplierID = 'ZTSUP';
DELETE FROM customer     WHERE CustomerID = 'ZTCU1';
DELETE FROM staff        WHERE StaffID IN ('ZTC', 'ZTI');
DELETE FROM staff        WHERE StaffID = 'ZTS';
DELETE FROM staff        WHERE StaffID = 'ZTM';
COMMIT;


