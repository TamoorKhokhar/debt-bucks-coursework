
PRAGMA foreign_keys = ON;


DROP VIEW IF EXISTS vw_active_debts;
DROP VIEW IF EXISTS vw_debtor_summary;


DROP TABLE IF EXISTS AuditEvent;
DROP TABLE IF EXISTS Communication;
DROP TABLE IF EXISTS Payment;
DROP TABLE IF EXISTS RepaymentPlan;
DROP TABLE IF EXISTS Debt;
DROP TABLE IF EXISTS Creditor;
DROP TABLE IF EXISTS Debtor;
DROP TABLE IF EXISTS UserAccount;





CREATE TABLE UserAccount (
  user_id INTEGER PRIMARY KEY AUTOINCREMENT,
  username TEXT NOT NULL UNIQUE,
  role TEXT NOT NULL,
  display_name TEXT,
  created_at TEXT DEFAULT (datetime('now')),
  CHECK (role IN ('caseworker', 'manager', 'auditor', 'system'))
);

CREATE INDEX idx_username ON UserAccount(username);





CREATE TABLE Debtor (
  debtor_id INTEGER PRIMARY KEY AUTOINCREMENT,
  first_name TEXT,
  last_name TEXT,
  dob TEXT,
  postcode TEXT,
  phone TEXT,
  email TEXT,
  income_band TEXT,
  vulnerable_flag INTEGER DEFAULT 0,
  consent_data_processing INTEGER DEFAULT 0,
  created_at TEXT DEFAULT (datetime('now')),
  updated_at TEXT DEFAULT (datetime('now')),
  CHECK (income_band IN ('low', 'medium', 'high')),
  CHECK (vulnerable_flag IN (0, 1))
);

CREATE INDEX idx_postcode ON Debtor(postcode);
CREATE INDEX idx_vulnerable ON Debtor(vulnerable_flag);



CREATE TABLE Creditor (
  creditor_id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  contact TEXT,
  created_at TEXT DEFAULT (datetime('now'))
);


CREATE TABLE Debt (
  debt_id INTEGER PRIMARY KEY AUTOINCREMENT,
  debtor_id INTEGER NOT NULL,
  creditor_id INTEGER NOT NULL,
  original_balance REAL NOT NULL,
  outstanding_balance REAL NOT NULL,
  interest_rate REAL DEFAULT 0.0000,
  status TEXT DEFAULT 'active',
  opened_date TEXT,
  closed_date TEXT,
  created_at TEXT DEFAULT (datetime('now')),
  updated_at TEXT DEFAULT (datetime('now')),
  FOREIGN KEY (debtor_id) REFERENCES Debtor(debtor_id) ON DELETE RESTRICT,
  FOREIGN KEY (creditor_id) REFERENCES Creditor(creditor_id) ON DELETE RESTRICT,
  CHECK (status IN ('active', 'settled', 'default', 'written_off')),
  CHECK (outstanding_balance >= 0),
  CHECK (interest_rate >= 0 AND interest_rate <= 1)
);

CREATE INDEX idx_debt_debtor ON Debt(debtor_id);
CREATE INDEX idx_debt_creditor ON Debt(creditor_id);
CREATE INDEX idx_debt_status ON Debt(status);


CREATE TABLE RepaymentPlan (
  plan_id INTEGER PRIMARY KEY AUTOINCREMENT,
  debt_id INTEGER NOT NULL,
  agreed_amount REAL NOT NULL,
  frequency TEXT,
  next_due_date TEXT,
  status TEXT DEFAULT 'active',
  created_by INTEGER,
  created_at TEXT DEFAULT (datetime('now')),
  updated_at TEXT DEFAULT (datetime('now')),
  FOREIGN KEY (debt_id) REFERENCES Debt(debt_id) ON DELETE CASCADE,
  FOREIGN KEY (created_by) REFERENCES UserAccount(user_id) ON DELETE SET NULL,
  CHECK (frequency IN ('weekly', 'fortnightly', 'monthly', 'quarterly')),
  CHECK (status IN ('active', 'completed', 'cancelled', 'suspended'))
);

CREATE INDEX idx_plan_debt ON RepaymentPlan(debt_id);
CREATE INDEX idx_plan_next_due ON RepaymentPlan(next_due_date);



CREATE TABLE Payment (
  payment_id INTEGER PRIMARY KEY AUTOINCREMENT,
  debt_id INTEGER NOT NULL,
  plan_id INTEGER,
  amount REAL NOT NULL,
  payment_date TEXT DEFAULT (datetime('now')),
  method TEXT,
  status TEXT,
  external_ref TEXT,
  created_at TEXT DEFAULT (datetime('now')),
  FOREIGN KEY (debt_id) REFERENCES Debt(debt_id) ON DELETE RESTRICT,
  FOREIGN KEY (plan_id) REFERENCES RepaymentPlan(plan_id) ON DELETE SET NULL,
  CHECK (status IN ('success', 'failed', 'pending', 'reversed')),
  CHECK (amount > 0)
);

CREATE INDEX idx_payment_debt ON Payment(debt_id);
CREATE INDEX idx_payment_plan ON Payment(plan_id);
CREATE INDEX idx_payment_date ON Payment(payment_date);
CREATE INDEX idx_payment_status ON Payment(status);


CREATE TABLE Communication (
  comm_id INTEGER PRIMARY KEY AUTOINCREMENT,
  debtor_id INTEGER,
  debt_id INTEGER,
  channel TEXT,
  direction TEXT,
  summary TEXT,
  timestamp TEXT DEFAULT (datetime('now')),
  user_id INTEGER,
  FOREIGN KEY (debtor_id) REFERENCES Debtor(debtor_id) ON DELETE CASCADE,
  FOREIGN KEY (debt_id) REFERENCES Debt(debt_id) ON DELETE CASCADE,
  FOREIGN KEY (user_id) REFERENCES UserAccount(user_id) ON DELETE SET NULL,
  CHECK (channel IN ('email', 'sms', 'phone', 'letter', 'in_person')),
  CHECK (direction IN ('inbound', 'outbound'))
);

CREATE INDEX idx_comm_debtor ON Communication(debtor_id);
CREATE INDEX idx_comm_debt ON Communication(debt_id);
CREATE INDEX idx_comm_timestamp ON Communication(timestamp);



CREATE TABLE AuditEvent (
  event_id INTEGER PRIMARY KEY AUTOINCREMENT,
  event_type TEXT,
  entity_type TEXT,
  entity_id INTEGER,
  user_id INTEGER,
  timestamp TEXT DEFAULT (datetime('now')),
  details TEXT,
  FOREIGN KEY (user_id) REFERENCES UserAccount(user_id) ON DELETE SET NULL
);

CREATE INDEX idx_audit_event_type ON AuditEvent(event_type);
CREATE INDEX idx_audit_entity ON AuditEvent(entity_type, entity_id);
CREATE INDEX idx_audit_timestamp ON AuditEvent(timestamp);


CREATE VIEW vw_active_debts AS
SELECT 
  d.debt_id,
  d.debtor_id,
  (db.first_name || ' ' || db.last_name) AS debtor_name,
  db.postcode,
  db.income_band,
  db.vulnerable_flag,
  c.name AS creditor_name,
  d.original_balance,
  d.outstanding_balance,
  d.interest_rate,
  d.opened_date,
  CAST(julianday('now') - julianday(d.opened_date) AS INTEGER) AS days_outstanding
FROM Debt d
JOIN Debtor db ON d.debtor_id = db.debtor_id
JOIN Creditor c ON d.creditor_id = c.creditor_id
WHERE d.status = 'active';

CREATE VIEW vw_debtor_summary AS
SELECT 
  db.debtor_id,
  (db.first_name || ' ' || db.last_name) AS name,
  db.postcode,
  db.phone,
  db.email,
  db.income_band,
  db.vulnerable_flag,
  COUNT(DISTINCT d.debt_id) AS total_debts,
  SUM(d.outstanding_balance) AS total_outstanding,
  MAX(d.updated_at) AS last_updated
FROM Debtor db
LEFT JOIN Debt d ON db.debtor_id = d.debtor_id AND d.status = 'active'
GROUP BY db.debtor_id;


CREATE TRIGGER trg_debt_insert_audit
AFTER INSERT ON Debt
FOR EACH ROW
BEGIN
  INSERT INTO AuditEvent (event_type, entity_type, entity_id, user_id, details)
  VALUES ('create', 'Debt', NEW.debt_id, NULL, 'New debt created: £' || printf('%.2f', NEW.original_balance));
END;

CREATE TRIGGER trg_debt_update_audit
AFTER UPDATE ON Debt
FOR EACH ROW
WHEN OLD.outstanding_balance != NEW.outstanding_balance
BEGIN
  INSERT INTO AuditEvent (event_type, entity_type, entity_id, user_id, details)
  VALUES ('update', 'Debt', NEW.debt_id, NULL, 
          'Balance changed from £' || printf('%.2f', OLD.outstanding_balance) || ' to £' || printf('%.2f', NEW.outstanding_balance));
END;

CREATE TRIGGER trg_debt_delete_check
BEFORE DELETE ON Debt
FOR EACH ROW
WHEN (SELECT COUNT(*) FROM Payment WHERE debt_id = OLD.debt_id) > 0
BEGIN
  SELECT RAISE(ABORT, 'Cannot delete debt with existing payment history');
END;

CREATE INDEX idx_debt_debtor_status ON Debt(debtor_id, status);
CREATE INDEX idx_payment_debt_status ON Payment(debt_id, status);
CREATE INDEX idx_comm_debtor_timestamp ON Communication(debtor_id, timestamp);

