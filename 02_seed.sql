-- =====================================================================
-- 02_seed.sql · Sample data (INSERT)
-- Lenovo Exclusive Store, Mid Valley · OCC 7 Team 3 · WIA2001
-- Owner:    Peng Yi Hao  ·  Checked by: Yong Jun Onn
-- Run as:   lenovo_store (never SYSTEM), with F5 (Run Script)
-- Rule:     only the owner edits this file; others comment or send fixes.
-- ---------------------------------------------------------------------
-- Runs inside 00_run_all.sql, after 01 and 05. The triggers are already
--   loaded, so purchase lines copy the price, reduce stock and mark serial
--   units Sold as they are inserted.
-- Insert order: staff, customers, suppliers, inventory (opening QtyOnHand),
--   serial units, supply orders, purchases, purchase lines, returns.
-- Rows other scripts depend on: see the top of 03_dml.sql.
-- Rows that give the reports in 04 something to show:
--   P002, P014  have a discount (Q8)
--   P022, P026  are walk-in sales with no customer (BR2)
--   R003        is an approved refund (Q6, Q8)
--   I026        has never been sold (Q11)
-- =====================================================================

-- =====================================================================
-- STAFF (8 rows)
-- S002 is used to approve R001; S003 and S007 are active DML users.
-- =====================================================================
INSERT INTO staff (StaffID, FullName, PhoneNo, Username, PasswordHash, Role, SupervisorID, IncentiveRate, Status)
VALUES ('S001', 'Daniel Tan', '0120000001', 'daniel.manager', 'hash-s001', 'Manager', NULL, 2.00, 'Active');
INSERT INTO staff (StaffID, FullName, PhoneNo, Username, PasswordHash, Role, SupervisorID, IncentiveRate, Status)
VALUES ('S002', 'Alicia Wong', '0120000002', 'alicia.supervisor', 'hash-s002', 'Supervisor', 'S001', 1.50, 'Active');
INSERT INTO staff (StaffID, FullName, PhoneNo, Username, PasswordHash, Role, SupervisorID, IncentiveRate, Status)
VALUES ('S003', 'Brian Lee', '0120000003', 'brian.cashier', 'hash-s003', 'Cashier', 'S002', 1.00, 'Active');
INSERT INTO staff (StaffID, FullName, PhoneNo, Username, PasswordHash, Role, SupervisorID, IncentiveRate, Status)
VALUES ('S004', 'Chloe Lim', '0120000004', 'chloe.cashier', 'hash-s004', 'Cashier', 'S002', 1.00, 'Active');
INSERT INTO staff (StaffID, FullName, PhoneNo, Username, PasswordHash, Role, SupervisorID, IncentiveRate, Status)
VALUES ('S005', 'Ethan Goh', '0120000005', 'ethan.storekeeper', 'hash-s005', 'Storekeeper', 'S002', 0.50, 'Active');
INSERT INTO staff (StaffID, FullName, PhoneNo, Username, PasswordHash, Role, SupervisorID, IncentiveRate, Status)
VALUES ('S006', 'Farah Aziz', '0120000006', 'farah.cashier', 'hash-s006', 'Cashier', 'S002', 1.00, 'Active');
INSERT INTO staff (StaffID, FullName, PhoneNo, Username, PasswordHash, Role, SupervisorID, IncentiveRate, Status)
VALUES ('S007', 'Grace Ho', '0120000007', 'grace.cashier', 'hash-s007', 'Cashier', 'S002', 1.00, 'Active');
INSERT INTO staff (StaffID, FullName, PhoneNo, Username, PasswordHash, Role, SupervisorID, IncentiveRate, Status)
VALUES ('S008', 'Hafiz Rahman', '0120000008', 'hafiz.storekeeper', 'hash-s008', 'Storekeeper', 'S002', 0.50, 'Active');

-- CUSTOMER (15 rows; C015 intentionally has no purchases for D07)
INSERT INTO customer (CustomerID, FullName, PhoneNo, Email, Status) VALUES ('C001', 'Adam Wong', '0131000001', 'adam.wong@example.com', 'Active');
INSERT INTO customer (CustomerID, FullName, PhoneNo, Email, Status) VALUES ('C002', 'Bella Tan', '0131000002', 'bella.tan@example.com', 'Active');
INSERT INTO customer (CustomerID, FullName, PhoneNo, Email, Status) VALUES ('C003', 'Caleb Lim', '0131000003', 'caleb.lim@example.com', 'Active');
INSERT INTO customer (CustomerID, FullName, PhoneNo, Email, Status) VALUES ('C004', 'Diana Lee', '0131000004', 'diana.lee@example.com', 'Active');
INSERT INTO customer (CustomerID, FullName, PhoneNo, Email, Status) VALUES ('C005', 'Eugene Goh', '0131000005', 'eugene.goh@example.com', 'Active');
INSERT INTO customer (CustomerID, FullName, PhoneNo, Email, Status) VALUES ('C006', 'Fiona Aziz', '0131000006', 'fiona.aziz@example.com', 'Active');
INSERT INTO customer (CustomerID, FullName, PhoneNo, Email, Status) VALUES ('C007', 'George Ho', '0131000007', 'george.ho@example.com', 'Active');
INSERT INTO customer (CustomerID, FullName, PhoneNo, Email, Status) VALUES ('C008', 'Hannah Rahman', '0131000008', 'hannah.rahman@example.com', 'Active');
INSERT INTO customer (CustomerID, FullName, PhoneNo, Email, Status) VALUES ('C009', 'Ivan Chong', '0131000009', 'ivan.chong@example.com', 'Active');
INSERT INTO customer (CustomerID, FullName, PhoneNo, Email, Status) VALUES ('C010', 'Jasmine Ng', '0131000010', 'jasmine.ng@example.com', 'Active');
INSERT INTO customer (CustomerID, FullName, PhoneNo, Email, Status) VALUES ('C011', 'Kevin Yap', '0131000011', 'kevin.yap@example.com', 'Active');
INSERT INTO customer (CustomerID, FullName, PhoneNo, Email, Status) VALUES ('C012', 'Lydia Chai', '0131000012', 'lydia.chai@example.com', 'Active');
INSERT INTO customer (CustomerID, FullName, PhoneNo, Email, Status) VALUES ('C013', 'Marcus Teh', '0131000013', 'marcus.teh@example.com', 'Active');
INSERT INTO customer (CustomerID, FullName, PhoneNo, Email, Status) VALUES ('C014', 'Nadia Yusof', '0131000014', 'nadia.yusof@example.com', 'Active');
INSERT INTO customer (CustomerID, FullName, PhoneNo, Email, Status) VALUES ('C015', 'Oliver Wong', '0131000015', 'oliver.wong@example.com', 'Active');

-- SUPPLIER (6 rows)
INSERT INTO supplier (SupplierID, SupplierName, PhoneNo, Email) VALUES ('SUP001', 'Lenovo Malaysia', '0370001001', 'sales@lenovo.example.com');
INSERT INTO supplier (SupplierID, SupplierName, PhoneNo, Email) VALUES ('SUP002', 'Tech Distribution Hub', '0370001002', 'orders@techhub.example.com');
INSERT INTO supplier (SupplierID, SupplierName, PhoneNo, Email) VALUES ('SUP003', 'Digital Components Sdn Bhd', '0370001003', 'sales@digitalcomponents.example.com');
INSERT INTO supplier (SupplierID, SupplierName, PhoneNo, Email) VALUES ('SUP004', 'Metro IT Supplies', '0370001004', 'hello@metroitsupplies.example.com');
INSERT INTO supplier (SupplierID, SupplierName, PhoneNo, Email) VALUES ('SUP005', 'Apex Accessories', '0370001005', 'orders@apexaccessories.example.com');
INSERT INTO supplier (SupplierID, SupplierName, PhoneNo, Email) VALUES ('SUP006', 'Smart Office Solutions', '0370001006', 'contact@smartoffice.example.com');

-- INVENTORY (26 rows; I026 intentionally has no sales for Q11)
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I001', 'BAR-I001', 'Lenovo ThinkPad X1 Carbon', '21HM0001MY', 'Laptop', 'Lenovo', 'Y', 4299.00, 4, 3, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I002', 'BAR-I002', 'Lenovo Legion 5', '83DG0002MY', 'Laptop', 'Lenovo', 'Y', 4999.00, 4, 3, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I003', 'BAR-I003', 'Lenovo 65W USB-C Charger', 'GX20Z46240', 'Accessory', 'Lenovo', 'N', 199.00, 60, 4, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I004', 'BAR-I004', 'Lenovo L24e Monitor', '66BCKAC6MY', 'Monitor', 'Lenovo', 'N', 899.00, 30, 4, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I005', 'BAR-I005', 'Lenovo ThinkVision T24i', '63CFMAT6MY', 'Monitor', 'Lenovo', 'Y', 1099.00, 4, 3, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I006', 'BAR-I006', 'Lenovo ThinkCentre Neo', '12B10006MY', 'Desktop', 'Lenovo', 'N', 2899.00, 20, 3, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I007', 'BAR-I007', 'Lenovo Tab P12', 'ZACH0007MY', 'Tablet', 'Lenovo', 'Y', 1599.00, 4, 3, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I008', 'BAR-I008', 'Lenovo Wireless Mouse', '4Y51C21208', 'Accessory', 'Lenovo', 'N', 89.00, 35, 4, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I009', 'BAR-I009', 'Lenovo Yoga 7', '83E30009MY', 'Laptop', 'Lenovo', 'Y', 3599.00, 4, 3, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I010', 'BAR-I010', 'Lenovo IdeaPad Slim 5', '83HL0010MY', 'Laptop', 'Lenovo', 'Y', 3799.00, 4, 3, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I011', 'BAR-I011', 'Lenovo G27 Monitor', '66E90011MY', 'Monitor', 'Lenovo', 'N', 1299.00, 25, 4, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I012', 'BAR-I012', 'Lenovo HDMI Cable', '0A001012MY', 'Accessory', 'Lenovo', 'N', 49.00, 30, 4, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I013', 'BAR-I013', 'Lenovo ThinkPad E14', '21E30013MY', 'Laptop', 'Lenovo', 'Y', 4499.00, 4, 3, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I014', 'BAR-I014', 'Lenovo ThinkCentre M70', '11T40014MY', 'Desktop', 'Lenovo', 'Y', 3199.00, 4, 3, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I015', 'BAR-I015', 'Lenovo Tab M11', 'ZADA0015MY', 'Tablet', 'Lenovo', 'N', 999.00, 20, 4, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I016', 'BAR-I016', 'Lenovo Laptop Sleeve', '4X400016MY', 'Accessory', 'Lenovo', 'N', 129.00, 30, 4, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I017', 'BAR-I017', 'Lenovo ThinkVision P27', '63A20017MY', 'Monitor', 'Lenovo', 'Y', 1799.00, 4, 3, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I018', 'BAR-I018', 'Lenovo ThinkPad L14', '21C10018MY', 'Laptop', 'Lenovo', 'Y', 4299.00, 4, 3, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I019', 'BAR-I019', 'Lenovo ThinkStation P3', '30GS0019MY', 'Desktop', 'Lenovo', 'N', 5499.00, 25, 3, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I020', 'BAR-I020', 'Lenovo USB-C Hub', '4X900020MY', 'Accessory', 'Lenovo', 'N', 179.00, 30, 4, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I021', 'BAR-I021', 'Lenovo ThinkPad T14', '21K30021MY', 'Laptop', 'Lenovo', 'Y', 5299.00, 4, 3, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I022', 'BAR-I022', 'Lenovo L27 Monitor', '66C10022MY', 'Monitor', 'Lenovo', 'N', 999.00, 25, 4, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I023', 'BAR-I023', 'Lenovo Tab M10', 'ZAAJ0023MY', 'Tablet', 'Lenovo', 'N', 799.00, 20, 4, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I024', 'BAR-I024', 'Lenovo Backpack', 'GX41C024MY', 'Accessory', 'Lenovo', 'N', 199.00, 30, 4, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I025', 'BAR-I025', 'Lenovo ThinkCentre M90', '11T70025MY', 'Desktop', 'Lenovo', 'N', 4299.00, 20, 3, 'Active');
INSERT INTO inventory (ItemID, Barcode, ItemName, ModelNumber, Category, Brand, IsSerialised, UnitPrice, QtyOnHand, ReorderLevel, Status) VALUES ('I026', 'BAR-I026', 'Lenovo Webcam', '4XC1026MY', 'Accessory', 'Lenovo', 'N', 259.00, 10, 4, 'Active');

-- SERIAL_UNIT (44 rows; one row per serialised physical unit)
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I001-01', 'I001', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I001-02', 'I001', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I001-03', 'I001', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I001-04', 'I001', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I002-01', 'I002', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I002-02', 'I002', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I002-03', 'I002', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I002-04', 'I002', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I005-01', 'I005', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I005-02', 'I005', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I005-03', 'I005', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I005-04', 'I005', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I007-01', 'I007', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I007-02', 'I007', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I007-03', 'I007', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I007-04', 'I007', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I009-01', 'I009', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I009-02', 'I009', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I009-03', 'I009', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I009-04', 'I009', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I010-01', 'I010', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I010-02', 'I010', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I010-03', 'I010', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I010-04', 'I010', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I013-01', 'I013', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I013-02', 'I013', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I013-03', 'I013', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I013-04', 'I013', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I014-01', 'I014', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I014-02', 'I014', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I014-03', 'I014', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I014-04', 'I014', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I017-01', 'I017', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I017-02', 'I017', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I017-03', 'I017', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I017-04', 'I017', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I018-01', 'I018', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I018-02', 'I018', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I018-03', 'I018', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I018-04', 'I018', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I021-01', 'I021', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I021-02', 'I021', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I021-03', 'I021', 'In stock');
INSERT INTO serial_unit (SerialNo, ItemID, Status) VALUES ('LNV-I021-04', 'I021', 'In stock');

-- SUPPLY_ORDER (15 rows; SO010 is the receiving scenario for 03_dml.sql)
INSERT INTO supply_order (SupplyOrderID, SupplierInvoiceNo, SupplierID, ItemID, OrderDate, QtyOrdered, QtyReceived, UnitCost, Status) VALUES ('SO001', 'SUP-INV-001', 'SUP001', 'I003', TO_DATE('2026-09-01','YYYY-MM-DD'), 20, 20, 120.00, 'Received');
INSERT INTO supply_order (SupplyOrderID, SupplierInvoiceNo, SupplierID, ItemID, OrderDate, QtyOrdered, QtyReceived, UnitCost, Status) VALUES ('SO002', 'SUP-INV-002', 'SUP002', 'I004', TO_DATE('2026-09-03','YYYY-MM-DD'), 10, 10, 650.00, 'Received');
INSERT INTO supply_order (SupplyOrderID, SupplierInvoiceNo, SupplierID, ItemID, OrderDate, QtyOrdered, QtyReceived, UnitCost, Status) VALUES ('SO003', NULL, 'SUP003', 'I006', TO_DATE('2026-09-05','YYYY-MM-DD'), 8, 0, 2100.00, 'Ordered');
INSERT INTO supply_order (SupplyOrderID, SupplierInvoiceNo, SupplierID, ItemID, OrderDate, QtyOrdered, QtyReceived, UnitCost, Status) VALUES ('SO004', NULL, 'SUP004', 'I008', TO_DATE('2026-09-08','YYYY-MM-DD'), 15, 0, 55.00, 'Ordered');
INSERT INTO supply_order (SupplyOrderID, SupplierInvoiceNo, SupplierID, ItemID, OrderDate, QtyOrdered, QtyReceived, UnitCost, Status) VALUES ('SO005', NULL, 'SUP005', 'I012', TO_DATE('2026-09-10','YYYY-MM-DD'), 12, 0, 25.00, 'Cancelled');
INSERT INTO supply_order (SupplyOrderID, SupplierInvoiceNo, SupplierID, ItemID, OrderDate, QtyOrdered, QtyReceived, UnitCost, Status) VALUES ('SO006', 'SUP-INV-006', 'SUP006', 'I015', TO_DATE('2026-09-12','YYYY-MM-DD'), 10, 10, 700.00, 'Received');
INSERT INTO supply_order (SupplyOrderID, SupplierInvoiceNo, SupplierID, ItemID, OrderDate, QtyOrdered, QtyReceived, UnitCost, Status) VALUES ('SO007', NULL, 'SUP001', 'I017', TO_DATE('2026-09-15','YYYY-MM-DD'), 4, 0, 1250.00, 'Ordered');
INSERT INTO supply_order (SupplyOrderID, SupplierInvoiceNo, SupplierID, ItemID, OrderDate, QtyOrdered, QtyReceived, UnitCost, Status) VALUES ('SO008', 'SUP-INV-008', 'SUP002', 'I019', TO_DATE('2026-09-18','YYYY-MM-DD'), 8, 8, 4200.00, 'Received');
INSERT INTO supply_order (SupplyOrderID, SupplierInvoiceNo, SupplierID, ItemID, OrderDate, QtyOrdered, QtyReceived, UnitCost, Status) VALUES ('SO009', NULL, 'SUP003', 'I020', TO_DATE('2026-09-20','YYYY-MM-DD'), 10, 0, 110.00, 'Ordered');
INSERT INTO supply_order (SupplyOrderID, SupplierInvoiceNo, SupplierID, ItemID, OrderDate, QtyOrdered, QtyReceived, UnitCost, Status) VALUES ('SO010', NULL, 'SUP004', 'I002', TO_DATE('2026-10-01','YYYY-MM-DD'), 2, 0, 3700.00, 'Ordered');
INSERT INTO supply_order (SupplyOrderID, SupplierInvoiceNo, SupplierID, ItemID, OrderDate, QtyOrdered, QtyReceived, UnitCost, Status) VALUES ('SO011', NULL, 'SUP005', 'I024', TO_DATE('2026-10-05','YYYY-MM-DD'), 10, 0, 120.00, 'Ordered');
INSERT INTO supply_order (SupplyOrderID, SupplierInvoiceNo, SupplierID, ItemID, OrderDate, QtyOrdered, QtyReceived, UnitCost, Status) VALUES ('SO012', 'SUP-INV-012', 'SUP006', 'I005', TO_DATE('2026-10-08','YYYY-MM-DD'), 4, 4, 800.00, 'Received');
INSERT INTO supply_order (SupplyOrderID, SupplierInvoiceNo, SupplierID, ItemID, OrderDate, QtyOrdered, QtyReceived, UnitCost, Status) VALUES ('SO013', NULL, 'SUP001', 'I022', TO_DATE('2026-10-12','YYYY-MM-DD'), 10, 0, 700.00, 'Ordered');
INSERT INTO supply_order (SupplyOrderID, SupplierInvoiceNo, SupplierID, ItemID, OrderDate, QtyOrdered, QtyReceived, UnitCost, Status) VALUES ('SO014', 'SUP-INV-014', 'SUP002', 'I007', TO_DATE('2026-10-15','YYYY-MM-DD'), 4, 4, 1100.00, 'Received');
INSERT INTO supply_order (SupplyOrderID, SupplierInvoiceNo, SupplierID, ItemID, OrderDate, QtyOrdered, QtyReceived, UnitCost, Status) VALUES ('SO015', NULL, 'SUP003', 'I025', TO_DATE('2026-10-18','YYYY-MM-DD'), 5, 0, 3200.00, 'Cancelled');

-- PURCHASE (30 rows; dates cover September, October and November)
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P001', TO_DATE('2026-11-20 14:05','YYYY-MM-DD HH24:MI'), 'C001', 'S003', 'Card');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod, DiscountAmount) VALUES ('P002', TO_DATE('2026-11-18 11:20','YYYY-MM-DD HH24:MI'), 'C002', 'S004', 'Cash', 100.00);
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P003', TO_DATE('2026-11-15 16:40','YYYY-MM-DD HH24:MI'), 'C003', 'S003', 'E-wallet');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P004', TO_DATE('2026-11-12 10:15','YYYY-MM-DD HH24:MI'), 'C004', 'S005', 'Card');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P005', TO_DATE('2026-10-15 13:30','YYYY-MM-DD HH24:MI'), 'C005', 'S006', 'Online banking');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P006', TO_DATE('2026-10-10 17:05','YYYY-MM-DD HH24:MI'), 'C006', 'S007', 'Card');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P007', TO_DATE('2026-10-05 12:10','YYYY-MM-DD HH24:MI'), 'C007', 'S003', 'Cash');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P008', TO_DATE('2026-10-01 15:25','YYYY-MM-DD HH24:MI'), 'C008', 'S004', 'E-wallet');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P009', TO_DATE('2026-09-28 09:45','YYYY-MM-DD HH24:MI'), 'C009', 'S005', 'Card');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P010', TO_DATE('2026-09-05 14:50','YYYY-MM-DD HH24:MI'), 'C010', 'S006', 'Cash');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P011', TO_DATE('2026-11-10 10:05','YYYY-MM-DD HH24:MI'), 'C011', 'S007', 'Card');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P012', TO_DATE('2026-11-08 16:20','YYYY-MM-DD HH24:MI'), 'C012', 'S003', 'E-wallet');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P013', TO_DATE('2026-11-05 11:35','YYYY-MM-DD HH24:MI'), 'C013', 'S004', 'Online banking');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod, DiscountAmount) VALUES ('P014', TO_DATE('2026-11-02 13:15','YYYY-MM-DD HH24:MI'), 'C014', 'S005', 'Card', 50.00);
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P015', TO_DATE('2026-10-28 18:00','YYYY-MM-DD HH24:MI'), 'C001', 'S006', 'Cash');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P016', TO_DATE('2026-10-25 09:30','YYYY-MM-DD HH24:MI'), 'C002', 'S007', 'Card');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P017', TO_DATE('2026-10-22 14:45','YYYY-MM-DD HH24:MI'), 'C003', 'S003', 'E-wallet');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P018', TO_DATE('2026-10-20 12:25','YYYY-MM-DD HH24:MI'), 'C004', 'S004', 'Card');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P019', TO_DATE('2026-10-18 15:10','YYYY-MM-DD HH24:MI'), 'C005', 'S005', 'Cash');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P020', TO_DATE('2026-10-15 10:40','YYYY-MM-DD HH24:MI'), 'C006', 'S006', 'Online banking');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P021', TO_DATE('2026-10-12 16:55','YYYY-MM-DD HH24:MI'), 'C007', 'S007', 'Card');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P022', TO_DATE('2026-10-08 11:05','YYYY-MM-DD HH24:MI'), NULL, 'S003', 'Cash');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P023', TO_DATE('2026-10-05 13:50','YYYY-MM-DD HH24:MI'), 'C009', 'S004', 'E-wallet');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P024', TO_DATE('2026-10-01 17:30','YYYY-MM-DD HH24:MI'), 'C010', 'S005', 'Card');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P025', TO_DATE('2026-09-28 12:00','YYYY-MM-DD HH24:MI'), 'C011', 'S006', 'Cash');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P026', TO_DATE('2026-09-25 09:15','YYYY-MM-DD HH24:MI'), NULL, 'S007', 'Card');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P027', TO_DATE('2026-09-22 14:20','YYYY-MM-DD HH24:MI'), 'C013', 'S003', 'E-wallet');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P028', TO_DATE('2026-09-20 10:50','YYYY-MM-DD HH24:MI'), 'C014', 'S004', 'Card');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P029', TO_DATE('2026-09-18 16:10','YYYY-MM-DD HH24:MI'), 'C001', 'S005', 'Cash');
INSERT INTO purchase (PurchaseID, PurchaseDateTime, CustomerID, StaffID, PaymentMethod) VALUES ('P030', TO_DATE('2026-09-15 11:45','YYYY-MM-DD HH24:MI'), 'C002', 'S006', 'Online banking');

-- PURCHASE_LINE (60 rows; UnitPrice is copied by trg_line_sale)
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity) VALUES ('P001', 1, 'I001', 'LNV-I001-02', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P001', 2, 'I003', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity) VALUES ('P002', 1, 'I002', 'LNV-I002-01', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P002', 2, 'I004', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P003', 1, 'I004', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P003', 2, 'I006', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity) VALUES ('P004', 1, 'I005', 'LNV-I005-01', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P004', 2, 'I008', 3);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity) VALUES ('P005', 1, 'I007', 'LNV-I007-01', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity) VALUES ('P005', 2, 'I009', 'LNV-I009-01', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity) VALUES ('P006', 1, 'I010', 'LNV-I010-01', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P006', 2, 'I011', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity) VALUES ('P007', 1, 'I013', 'LNV-I013-01', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P007', 2, 'I012', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity) VALUES ('P008', 1, 'I014', 'LNV-I014-01', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P008', 2, 'I015', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity) VALUES ('P009', 1, 'I017', 'LNV-I017-01', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P009', 2, 'I016', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity) VALUES ('P010', 1, 'I018', 'LNV-I018-01', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P010', 2, 'I019', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, SerialNo, Quantity) VALUES ('P011', 1, 'I021', 'LNV-I021-01', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P011', 2, 'I020', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P012', 1, 'I022', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P012', 2, 'I023', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P013', 1, 'I024', 3);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P013', 2, 'I025', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P014', 1, 'I003', 4);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P014', 2, 'I004', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P015', 1, 'I006', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P015', 2, 'I008', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P016', 1, 'I011', 3);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P016', 2, 'I012', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P017', 1, 'I015', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P017', 2, 'I016', 3);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P018', 1, 'I019', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P018', 2, 'I020', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P019', 1, 'I022', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P019', 2, 'I023', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P020', 1, 'I024', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P020', 2, 'I025', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P021', 1, 'I003', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P021', 2, 'I004', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P022', 1, 'I006', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P022', 2, 'I008', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P023', 1, 'I011', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P023', 2, 'I012', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P024', 1, 'I015', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P024', 2, 'I016', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P025', 1, 'I019', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P025', 2, 'I020', 3);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P026', 1, 'I022', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P026', 2, 'I023', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P027', 1, 'I024', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P027', 2, 'I025', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P028', 1, 'I003', 3);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P028', 2, 'I004', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P029', 1, 'I006', 2);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P029', 2, 'I008', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P030', 1, 'I011', 1);
INSERT INTO purchase_line (PurchaseID, LineNo, ItemID, Quantity) VALUES ('P030', 2, 'I012', 2);

-- RETURN_REFUND (6 rows; R001 is the pending D03 scenario)
-- Every return starts as Pending or Rejected; R003 is approved by the UPDATE below.
INSERT INTO return_refund (ReturnID, PurchaseID, LineNo, ReturnDate, QtyReturned, Reason, ItemCondition, Status, ApprovedBy, RefundAmount)
VALUES ('R001', 'P001', 1, TO_DATE('2026-11-22','YYYY-MM-DD'), 1, 'Defective', 'Defective', 'Pending', NULL, NULL);
INSERT INTO return_refund (ReturnID, PurchaseID, LineNo, ReturnDate, QtyReturned, Reason, ItemCondition, Status, ApprovedBy, RefundAmount)
VALUES ('R002', 'P002', 1, TO_DATE('2026-11-20','YYYY-MM-DD'), 1, 'Wrong item', 'Resaleable', 'Rejected', 'S002', NULL);
INSERT INTO return_refund (ReturnID, PurchaseID, LineNo, ReturnDate, QtyReturned, Reason, ItemCondition, Status, ApprovedBy, RefundAmount)
VALUES ('R003', 'P005', 2, TO_DATE('2026-10-18','YYYY-MM-DD'), 1, 'Defective', 'Defective', 'Pending', NULL, NULL);
INSERT INTO return_refund (ReturnID, PurchaseID, LineNo, ReturnDate, QtyReturned, Reason, ItemCondition, Status, ApprovedBy, RefundAmount)
VALUES ('R004', 'P006', 1, TO_DATE('2026-10-12','YYYY-MM-DD'), 1, 'Damaged', 'Damaged', 'Rejected', 'S002', NULL);
INSERT INTO return_refund (ReturnID, PurchaseID, LineNo, ReturnDate, QtyReturned, Reason, ItemCondition, Status, ApprovedBy, RefundAmount)
VALUES ('R005', 'P007', 1, TO_DATE('2026-10-08','YYYY-MM-DD'), 1, 'Defective', 'Defective', 'Pending', NULL, NULL);
INSERT INTO return_refund (ReturnID, PurchaseID, LineNo, ReturnDate, QtyReturned, Reason, ItemCondition, Status, ApprovedBy, RefundAmount)
VALUES ('R006', 'P010', 1, TO_DATE('2026-09-08','YYYY-MM-DD'), 1, 'Wrong item', 'Resaleable', 'Rejected', 'S002', NULL);

-- Approve R003 with an UPDATE, as the store would, so trg_return_rules checks
-- the approver and marks the serial unit Defective.
UPDATE return_refund SET Status = 'Approved', ApprovedBy = 'S002', RefundAmount = 3599.00 WHERE ReturnID = 'R003';

COMMIT;
