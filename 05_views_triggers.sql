-- =====================================================================
-- 05_views_triggers.sql · Views and triggers (calculated values, cross-table rules)
-- Lenovo Exclusive Store, Mid Valley · OCC 7 Team 3 · WIA2001
-- Owner:    Yong Jun Onn  ·  Checked by: Yughendraa Karmukilan
-- Run as:   lenovo_store (never SYSTEM), with F5 (Run Script)
-- Runs:     after 01_ddl.sql and BEFORE 02_seed.sql (see 00_run_all.sql),
--           so seeded sales go through the triggers.
-- Rule:     only the owner edits this file; others comment or send fixes.
-- ---------------------------------------------------------------------
-- Status:   run in Oracle AI Database 26ai Free without errors.
-- Note:     trg_purchase_staff, trg_line_sale and trg_return_rules end with
--           EXCEPTION WHEN NO_DATA_FOUND THEN NULL, so a bad key gives the
--           foreign-key error (ORA-02291) that test T03 expects.
-- Output:   what a clean run shows:
--             View V_INVOICE_TOTAL created.   (x3 views)
--             Trigger TRG_PURCHASE_STAFF compiled   (x4 triggers)
--           "Errors: check compiler log" means a trigger failed to compile;
--           run  SHOW ERRORS TRIGGER trg_name;  to see why, and log it in
--           challenge_log.md.
-- ---------------------------------------------------------------------
-- Contents:
--   v_invoice_total     invoice subtotal, discount and total (calculated, not stored)
--   v_low_stock         active items at or below ReorderLevel (BR5)
--   v_staff_incentive   monthly sales and incentive per staff member (BR8)
--   trg_purchase_staff  only active staff can record a sale          (-20020)
--   trg_line_sale       sale checks, copy price, reduce stock, unit Sold (-20001..-20006)
--   trg_supply_receive  received stock is added to QtyOnHand (BR4)
--   trg_return_rules    return and refund rules (BR6, BR7)           (-20010..-20014)
-- =====================================================================

-- Invoice totals (calculated, not stored)
CREATE OR REPLACE VIEW v_invoice_total AS
SELECT p.PurchaseID, p.PurchaseDateTime, p.CustomerID, p.StaffID, p.PaymentMethod,
       SUM(l.Quantity * l.UnitPrice)                    AS Subtotal,
       p.DiscountAmount,
       SUM(l.Quantity * l.UnitPrice) - p.DiscountAmount AS TotalAmount
FROM   purchase p
JOIN   purchase_line l ON l.PurchaseID = p.PurchaseID
GROUP  BY p.PurchaseID, p.PurchaseDateTime, p.CustomerID, p.StaffID, p.PaymentMethod, p.DiscountAmount;

-- Low-stock alerts (BR5)
CREATE OR REPLACE VIEW v_low_stock AS
SELECT ItemID, ItemName, ModelNumber, Category, QtyOnHand, ReorderLevel
FROM   inventory
WHERE  Status = 'Active' AND QtyOnHand <= ReorderLevel;

-- Monthly staff incentive (BR8); IncentiveRate is a percentage
CREATE OR REPLACE VIEW v_staff_incentive AS
SELECT s.StaffID, s.FullName, TO_CHAR(v.PurchaseDateTime, 'YYYY-MM') AS SalesMonth,
       SUM(v.TotalAmount)                                   AS MonthlySales,
       ROUND(SUM(v.TotalAmount) * s.IncentiveRate / 100, 2) AS Incentive
FROM   staff s
JOIN   v_invoice_total v ON v.StaffID = s.StaffID
GROUP  BY s.StaffID, s.FullName, s.IncentiveRate, TO_CHAR(v.PurchaseDateTime, 'YYYY-MM');

-- Only active staff can record a sale
CREATE OR REPLACE TRIGGER trg_purchase_staff
BEFORE INSERT ON purchase
FOR EACH ROW
DECLARE
  v_status staff.Status%TYPE;
BEGIN
  SELECT Status INTO v_status FROM staff WHERE StaffID = :NEW.StaffID;
  IF v_status <> 'Active' THEN
    RAISE_APPLICATION_ERROR(-20020, 'Inactive staff cannot record sales');
  END IF;
EXCEPTION
  -- Unknown StaffID: do nothing here, so fk_purchase_staff reports it
  -- as ORA-02291 (test T03) instead of ORA-01403 from the SELECT.
  WHEN NO_DATA_FOUND THEN NULL;
END;
/

-- A sale: check stock and serial, copy the price, reduce stock, mark the unit Sold
CREATE OR REPLACE TRIGGER trg_line_sale
BEFORE INSERT ON purchase_line
FOR EACH ROW
DECLARE
  v_qty       inventory.QtyOnHand%TYPE;
  v_ser       inventory.IsSerialised%TYPE;
  v_status    inventory.Status%TYPE;
  v_price     inventory.UnitPrice%TYPE;
  v_category  inventory.Category%TYPE;
  v_cust      purchase.CustomerID%TYPE;
  v_u_status  serial_unit.Status%TYPE;
  v_u_item    serial_unit.ItemID%TYPE;
BEGIN
  SELECT QtyOnHand, IsSerialised, Status, UnitPrice, Category
  INTO   v_qty, v_ser, v_status, v_price, v_category
  FROM   inventory WHERE ItemID = :NEW.ItemID;

  IF v_status <> 'Active' THEN
    RAISE_APPLICATION_ERROR(-20001, 'Item is discontinued');
  END IF;
  IF :NEW.Quantity > v_qty THEN
    RAISE_APPLICATION_ERROR(-20002, 'Not enough stock');
  END IF;

  SELECT CustomerID INTO v_cust FROM purchase WHERE PurchaseID = :NEW.PurchaseID;
  IF v_category = 'Laptop' AND v_cust IS NULL THEN
    RAISE_APPLICATION_ERROR(-20006, 'Laptop sales need a customer (BR2)');
  END IF;

  IF v_ser = 'Y' THEN
    IF :NEW.SerialNo IS NULL THEN
      RAISE_APPLICATION_ERROR(-20003, 'Serialised item needs a SerialNo (BR3)');
    END IF;
    SELECT Status, ItemID INTO v_u_status, v_u_item
    FROM   serial_unit WHERE SerialNo = :NEW.SerialNo;
    IF v_u_item <> :NEW.ItemID OR v_u_status <> 'In stock' THEN
      RAISE_APPLICATION_ERROR(-20004, 'Serial unit is not an in-stock unit of this item');
    END IF;
    UPDATE serial_unit SET Status = 'Sold' WHERE SerialNo = :NEW.SerialNo;
  ELSIF :NEW.SerialNo IS NOT NULL THEN
    RAISE_APPLICATION_ERROR(-20005, 'Only serialised items take a SerialNo');
  END IF;

  IF :NEW.UnitPrice IS NULL THEN
    :NEW.UnitPrice := v_price;          -- copy today's price onto the line
  END IF;
  UPDATE inventory SET QtyOnHand = QtyOnHand - :NEW.Quantity WHERE ItemID = :NEW.ItemID;
EXCEPTION
  -- Unknown ItemID, PurchaseID or SerialNo: do nothing here, so the
  -- foreign keys on purchase_line report it as ORA-02291. Nothing has
  -- been updated yet when a lookup fails, and the failed INSERT rolls back.
  WHEN NO_DATA_FOUND THEN NULL;
END;
/

-- Receiving stock adds it to QtyOnHand (BR4)
CREATE OR REPLACE TRIGGER trg_supply_receive
BEFORE UPDATE OF QtyReceived ON supply_order
FOR EACH ROW
BEGIN
  IF :NEW.QtyReceived > :OLD.QtyReceived THEN
    UPDATE inventory
    SET    QtyOnHand = QtyOnHand + (:NEW.QtyReceived - :OLD.QtyReceived)
    WHERE  ItemID = :NEW.ItemID;
  END IF;
  IF :NEW.QtyReceived = :NEW.QtyOrdered THEN
    :NEW.Status := 'Received';
  END IF;
END;
/

-- Returns: laptops only, within 7 days, not more than bought, approved by Supervisor/Manager
CREATE OR REPLACE TRIGGER trg_return_rules
BEFORE INSERT OR UPDATE ON return_refund
FOR EACH ROW
DECLARE
  v_bought    purchase_line.Quantity%TYPE;
  v_price     purchase_line.UnitPrice%TYPE;
  v_item      purchase_line.ItemID%TYPE;
  v_serial    purchase_line.SerialNo%TYPE;
  v_sold_on   purchase.PurchaseDateTime%TYPE;
  v_category  inventory.Category%TYPE;
  v_role      staff.Role%TYPE;
BEGIN
  SELECT l.Quantity, l.UnitPrice, l.ItemID, l.SerialNo, p.PurchaseDateTime, i.Category
  INTO   v_bought, v_price, v_item, v_serial, v_sold_on, v_category
  FROM   purchase_line l
  JOIN   purchase  p ON p.PurchaseID = l.PurchaseID
  JOIN   inventory i ON i.ItemID     = l.ItemID
  WHERE  l.PurchaseID = :NEW.PurchaseID AND l.LineNo = :NEW.LineNo;

  IF v_category <> 'Laptop' THEN
    RAISE_APPLICATION_ERROR(-20010, 'Only laptops can be returned (BR6)');
  END IF;
  IF TRUNC(:NEW.ReturnDate) - TRUNC(v_sold_on) > 7 THEN
    RAISE_APPLICATION_ERROR(-20011, 'Return is more than 7 days after purchase (BR6)');
  END IF;
  IF :NEW.QtyReturned > v_bought THEN
    RAISE_APPLICATION_ERROR(-20012, 'Cannot return more than was bought');
  END IF;
  IF :NEW.ApprovedBy IS NOT NULL THEN
    SELECT Role INTO v_role FROM staff WHERE StaffID = :NEW.ApprovedBy;
    IF v_role NOT IN ('Supervisor','Manager') THEN
      RAISE_APPLICATION_ERROR(-20013, 'Only a Supervisor or Manager can approve (BR7)');
    END IF;
  END IF;
  IF :NEW.RefundAmount > :NEW.QtyReturned * v_price THEN
    RAISE_APPLICATION_ERROR(-20014, 'Refund is more than the price paid');
  END IF;

  -- When approved, put the unit back in stock or mark it defective
  IF UPDATING AND :OLD.Status = 'Pending' AND :NEW.Status = 'Approved' THEN
    IF :NEW.ItemCondition = 'Resaleable' THEN
      UPDATE inventory   SET QtyOnHand = QtyOnHand + :NEW.QtyReturned WHERE ItemID = v_item;
      UPDATE serial_unit SET Status = 'In stock' WHERE SerialNo = v_serial;
    ELSE
      UPDATE serial_unit SET Status = 'Defective' WHERE SerialNo = v_serial;
    END IF;
  END IF;
EXCEPTION
  -- Unknown (PurchaseID, LineNo) or ApprovedBy: do nothing here, so
  -- fk_rr_line / fk_rr_staff report it as ORA-02291.
  WHEN NO_DATA_FOUND THEN NULL;
END;
/
