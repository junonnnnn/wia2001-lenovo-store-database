-- =====================================================================
-- 01_ddl.sql · Tables, keys and constraints (DDL)
-- Lenovo Exclusive Store, Mid Valley · OCC 7 Team 3 · WIA2001
-- Owner:    Yong Jun Onn  ·  Checked by: Yughendraa Karmukilan
-- Run as:   lenovo_store (never SYSTEM), with F5 (Run Script)
-- Status:   run in Oracle AI Database 26ai Free without errors.
-- Note:     on the very first run the DROP lines give ORA-00942
--           (table or view does not exist). That is expected.
-- Rule:     any column change goes through the owner, so this file stays
--           the single source of the table design.
-- =====================================================================

-- Drop in reverse dependency order
DROP TABLE return_refund CASCADE CONSTRAINTS;
DROP TABLE purchase_line CASCADE CONSTRAINTS;
DROP TABLE purchase      CASCADE CONSTRAINTS;
DROP TABLE supply_order  CASCADE CONSTRAINTS;
DROP TABLE serial_unit   CASCADE CONSTRAINTS;
DROP TABLE inventory     CASCADE CONSTRAINTS;
DROP TABLE supplier      CASCADE CONSTRAINTS;
DROP TABLE customer      CASCADE CONSTRAINTS;
DROP TABLE staff         CASCADE CONSTRAINTS;

CREATE TABLE staff (
  StaffID        VARCHAR2(10)  CONSTRAINT pk_staff PRIMARY KEY,
  FullName       VARCHAR2(100) NOT NULL,
  PhoneNo        VARCHAR2(15)  NOT NULL CONSTRAINT uq_staff_phone UNIQUE,
  Username       VARCHAR2(30)  NOT NULL CONSTRAINT uq_staff_username UNIQUE,
  PasswordHash   VARCHAR2(255) NOT NULL,
  Role           VARCHAR2(15)  NOT NULL
                 CONSTRAINT ck_staff_role CHECK (Role IN ('Cashier','Storekeeper','Supervisor','Manager')),
  SupervisorID   VARCHAR2(10)  CONSTRAINT fk_staff_supervisor REFERENCES staff (StaffID),
  IncentiveRate  NUMBER(4,2)   DEFAULT 0 NOT NULL CONSTRAINT ck_staff_rate CHECK (IncentiveRate >= 0),
  Status         VARCHAR2(10)  DEFAULT 'Active' NOT NULL
                 CONSTRAINT ck_staff_status CHECK (Status IN ('Active','Inactive')),
  CONSTRAINT ck_staff_not_self CHECK (SupervisorID <> StaffID),
  -- BR8: only the manager reports to no one
  CONSTRAINT ck_staff_manager CHECK (
    (Role = 'Manager' AND SupervisorID IS NULL) OR (Role <> 'Manager' AND SupervisorID IS NOT NULL))
);

CREATE TABLE customer (
  CustomerID  VARCHAR2(10)  CONSTRAINT pk_customer PRIMARY KEY,
  FullName    VARCHAR2(100) NOT NULL,
  PhoneNo     VARCHAR2(15)  NOT NULL CONSTRAINT uq_customer_phone UNIQUE,
  Email       VARCHAR2(100),
  Status      VARCHAR2(10)  DEFAULT 'Active' NOT NULL
              CONSTRAINT ck_customer_status CHECK (Status IN ('Active','Inactive'))
);

CREATE TABLE supplier (
  SupplierID    VARCHAR2(10)  CONSTRAINT pk_supplier PRIMARY KEY,
  SupplierName  VARCHAR2(100) NOT NULL,
  PhoneNo       VARCHAR2(15)  NOT NULL,
  Email         VARCHAR2(100)
);

CREATE TABLE inventory (
  ItemID        VARCHAR2(10)  CONSTRAINT pk_inventory PRIMARY KEY,
  Barcode       VARCHAR2(20)  NOT NULL CONSTRAINT uq_inventory_barcode UNIQUE,
  ItemName      VARCHAR2(100) NOT NULL,
  ModelNumber   VARCHAR2(30)  NOT NULL,
  Category      VARCHAR2(30)  NOT NULL,
  Brand         VARCHAR2(50),
  IsSerialised  CHAR(1)       DEFAULT 'N' NOT NULL CONSTRAINT ck_inv_serialised CHECK (IsSerialised IN ('Y','N')),
  UnitPrice     NUMBER(10,2)  NOT NULL CONSTRAINT ck_inv_price CHECK (UnitPrice > 0),
  QtyOnHand     NUMBER(6)     DEFAULT 0 NOT NULL CONSTRAINT ck_inv_qty CHECK (QtyOnHand >= 0),
  ReorderLevel  NUMBER(6)     NOT NULL CONSTRAINT ck_inv_reorder CHECK (ReorderLevel BETWEEN 3 AND 5), -- BR5
  Status        VARCHAR2(15)  DEFAULT 'Active' NOT NULL
                CONSTRAINT ck_inv_status CHECK (Status IN ('Active','Discontinued'))
);

CREATE TABLE serial_unit (
  SerialNo  VARCHAR2(30) CONSTRAINT pk_serial_unit PRIMARY KEY,            -- BR3
  ItemID    VARCHAR2(10) NOT NULL CONSTRAINT fk_serial_item REFERENCES inventory (ItemID),
  Status    VARCHAR2(10) DEFAULT 'In stock' NOT NULL
            CONSTRAINT ck_serial_status CHECK (Status IN ('In stock','Sold','Defective'))
);

CREATE TABLE supply_order (
  SupplyOrderID      VARCHAR2(12) CONSTRAINT pk_supply_order PRIMARY KEY,
  SupplierInvoiceNo  VARCHAR2(30),
  SupplierID         VARCHAR2(10) NOT NULL CONSTRAINT fk_so_supplier REFERENCES supplier (SupplierID),
  ItemID             VARCHAR2(10) NOT NULL CONSTRAINT fk_so_item REFERENCES inventory (ItemID),
  OrderDate          DATE         DEFAULT SYSDATE NOT NULL,
  QtyOrdered         NUMBER(6)    NOT NULL CONSTRAINT ck_so_ordered CHECK (QtyOrdered > 0),
  QtyReceived        NUMBER(6)    DEFAULT 0 NOT NULL,
  UnitCost           NUMBER(10,2) NOT NULL CONSTRAINT ck_so_cost CHECK (UnitCost > 0),
  Status             VARCHAR2(10) DEFAULT 'Ordered' NOT NULL
                     CONSTRAINT ck_so_status CHECK (Status IN ('Ordered','Received','Cancelled')),
  CONSTRAINT ck_so_received CHECK (QtyReceived BETWEEN 0 AND QtyOrdered)
);

CREATE TABLE purchase (
  PurchaseID        VARCHAR2(12) CONSTRAINT pk_purchase PRIMARY KEY,     -- printed as invoice no.
  PurchaseDateTime  DATE         DEFAULT SYSDATE NOT NULL,
  CustomerID        VARCHAR2(10) CONSTRAINT fk_purchase_customer REFERENCES customer (CustomerID), -- NULL = walk-in
  StaffID           VARCHAR2(10) NOT NULL CONSTRAINT fk_purchase_staff REFERENCES staff (StaffID),
  DiscountAmount    NUMBER(10,2) DEFAULT 0 NOT NULL CONSTRAINT ck_purchase_discount CHECK (DiscountAmount >= 0),
  PaymentMethod     VARCHAR2(15) NOT NULL
                    CONSTRAINT ck_purchase_payment CHECK (PaymentMethod IN ('Cash','Card','E-wallet','Online banking'))
);

CREATE TABLE purchase_line (
  PurchaseID  VARCHAR2(12) NOT NULL
              CONSTRAINT fk_line_purchase REFERENCES purchase (PurchaseID) ON DELETE CASCADE,
  LineNo      NUMBER(3)    NOT NULL CONSTRAINT ck_line_no CHECK (LineNo >= 1),
  ItemID      VARCHAR2(10) NOT NULL CONSTRAINT fk_line_item REFERENCES inventory (ItemID),
  SerialNo    VARCHAR2(30) CONSTRAINT fk_line_serial REFERENCES serial_unit (SerialNo),
  Quantity    NUMBER(6)    NOT NULL CONSTRAINT ck_line_qty CHECK (Quantity > 0),
  UnitPrice   NUMBER(10,2) NOT NULL CONSTRAINT ck_line_price CHECK (UnitPrice > 0),  -- copied at sale
  CONSTRAINT pk_purchase_line PRIMARY KEY (PurchaseID, LineNo),
  CONSTRAINT ck_line_serial_one CHECK (SerialNo IS NULL OR Quantity = 1)        -- BR3
);

CREATE TABLE return_refund (
  ReturnID       VARCHAR2(12) CONSTRAINT pk_return_refund PRIMARY KEY,
  PurchaseID     VARCHAR2(12) NOT NULL,
  LineNo         NUMBER(3)    NOT NULL,
  ReturnDate     DATE         DEFAULT SYSDATE NOT NULL,
  QtyReturned    NUMBER(6)    NOT NULL CONSTRAINT ck_rr_qty CHECK (QtyReturned > 0),
  Reason         VARCHAR2(20) NOT NULL
                 CONSTRAINT ck_rr_reason CHECK (Reason IN ('Defective','Wrong item','Damaged')),  -- match to BR6
  ItemCondition  VARCHAR2(15) NOT NULL
                 CONSTRAINT ck_rr_condition CHECK (ItemCondition IN ('Resaleable','Damaged','Defective')),
  Status         VARCHAR2(10) DEFAULT 'Pending' NOT NULL
                 CONSTRAINT ck_rr_status CHECK (Status IN ('Pending','Approved','Rejected')),
  ApprovedBy     VARCHAR2(10) CONSTRAINT fk_rr_staff REFERENCES staff (StaffID),
  RefundAmount   NUMBER(10,2),
  CONSTRAINT fk_rr_line FOREIGN KEY (PurchaseID, LineNo) REFERENCES purchase_line (PurchaseID, LineNo),
  -- BR7: refund only once approved
  CONSTRAINT ck_rr_approval CHECK (
       (Status = 'Pending'  AND ApprovedBy IS NULL     AND RefundAmount IS NULL)
    OR (Status = 'Approved' AND ApprovedBy IS NOT NULL AND RefundAmount > 0)
    OR (Status = 'Rejected' AND ApprovedBy IS NOT NULL AND RefundAmount IS NULL))
);

-- ALTER examples (the brief asks for ALTER)
ALTER TABLE inventory ADD CONSTRAINT ck_inv_category
  CHECK (Category IN ('Laptop','Desktop','Monitor','Tablet','Accessory'));
CREATE INDEX ix_customer_name ON customer (FullName);   -- faster name search (UR: search customers)
