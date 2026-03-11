


INSERT INTO Debtor (first_name, last_name, dob, postcode, phone, email, income_band, vulnerable_flag, consent_data_processing)
VALUES ('Michael', 'Wilson', '1989-03-22', 'SE1 9SG', '07700900999', 'michael.w@example.com', 'medium', 0, 1);

SELECT '✓ Created new debtor: Michael Wilson' AS Result;
SELECT * FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999';

INSERT INTO Debt (debtor_id, creditor_id, original_balance, outstanding_balance, interest_rate, status, opened_date)
VALUES ((SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999'), 1, 5000.00, 5000.00, 0.1850, 'active', date('now'));

SELECT '✓ Created new debt for £5,000.00' AS Result;
SELECT * FROM Debt WHERE debtor_id = (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999');


INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by)
VALUES (
  (SELECT debt_id FROM Debt WHERE debtor_id = (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999') AND original_balance = 5000.00),
  150.00, 'monthly', date('now', '+30 days'), 'active', 1
);

SELECT '✓ Created repayment plan - £150/month' AS Result;

INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, user_id)
VALUES (
  (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999'),
  (SELECT debt_id FROM Debt WHERE debtor_id = (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999') AND original_balance = 5000.00),
  'phone', 'inbound', 'Initial debt advice consultation completed', 1
);

SELECT '✓ Communication logged' AS Result;



SELECT '--- Debtor Profile: Michael Wilson ---' AS Section;

SELECT 
    debtor_id AS 'Debtor ID',
    first_name || ' ' || last_name AS 'Name',
    dob AS 'Date of Birth',
    postcode AS 'Postcode',
    phone AS 'Phone',
    email AS 'Email',
    income_band AS 'Income Band',
    CASE WHEN vulnerable_flag = 1 THEN 'Yes' ELSE 'No' END AS 'Vulnerable'
FROM Debtor 
WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999';


SELECT '--- Debts for Michael Wilson ---' AS Section;

SELECT 
    d.debt_id AS 'Debt ID',
    c.name AS 'Creditor',
    '£' || printf('%.2f', d.original_balance) AS 'Original',
    '£' || printf('%.2f', d.outstanding_balance) AS 'Outstanding',
    printf('%.2f%%', d.interest_rate * 100) AS 'Interest Rate',
    d.status AS 'Status',
    d.opened_date AS 'Opened'
FROM Debt d
JOIN Creditor c ON d.creditor_id = c.creditor_id
WHERE d.debtor_id = (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999');

SELECT '--- Repayment Plans ---' AS Section;

SELECT 
    rp.plan_id AS 'Plan ID',
    '£' || printf('%.2f', rp.agreed_amount) AS 'Monthly Amount',
    rp.frequency AS 'Frequency',
    rp.next_due_date AS 'Next Due',
    rp.status AS 'Status',
    u.display_name AS 'Created By'
FROM RepaymentPlan rp
JOIN UserAccount u ON rp.created_by = u.user_id
WHERE rp.debt_id IN (
  SELECT debt_id FROM Debt WHERE debtor_id = (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999')
);


SELECT '--- Payment History ---' AS Section;

SELECT 
    p.payment_id AS 'Payment ID',
    '£' || printf('%.2f', p.amount) AS 'Amount',
    p.payment_date AS 'Date',
    p.method AS 'Method',
    p.status AS 'Status',
    p.external_ref AS 'Reference'
FROM Payment p
WHERE p.debt_id IN (
  SELECT debt_id FROM Debt WHERE debtor_id = (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999')
)
ORDER BY p.payment_date DESC
LIMIT 10;


SELECT '--- Communication History ---' AS Section;

SELECT 
    c.comm_id AS 'Comm ID',
    c.channel AS 'Channel',
    c.direction AS 'Direction',
    c.summary AS 'Summary',
    c.timestamp AS 'Timestamp',
    u.display_name AS 'Staff'
FROM Communication c
LEFT JOIN UserAccount u ON c.user_id = u.user_id
WHERE c.debtor_id = (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999')
ORDER BY c.timestamp DESC;


SELECT '--- Debtor Summary View ---' AS Section;
SELECT * FROM vw_debtor_summary WHERE debtor_id = (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999');



INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref)
VALUES (
  (SELECT debt_id FROM Debt WHERE debtor_id = (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999') AND original_balance = 5000.00),
  (SELECT plan_id FROM RepaymentPlan WHERE debt_id = (SELECT debt_id FROM Debt WHERE debtor_id = (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999') AND original_balance = 5000.00) LIMIT 1),
  150.00, datetime('now'), 'bank_transfer', 'success', 'TXN999001'
);

SELECT '✓ Payment recorded successfully' AS Result;

UPDATE Debt 
SET outstanding_balance = outstanding_balance - 150.00,
    updated_at = datetime('now')
WHERE debt_id = (SELECT debt_id FROM Debt WHERE debtor_id = (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999') AND original_balance = 5000.00);

SELECT '✓ Updated outstanding balance. New balance: £' || printf('%.2f', outstanding_balance) AS Result
FROM Debt WHERE debt_id = (SELECT debt_id FROM Debt WHERE debtor_id = (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999') AND original_balance = 5000.00);

UPDATE RepaymentPlan
SET agreed_amount = 200.00,
    updated_at = datetime('now')
WHERE plan_id = (
  SELECT plan_id FROM RepaymentPlan WHERE debt_id = (SELECT debt_id FROM Debt WHERE debtor_id = (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999') AND original_balance = 5000.00) LIMIT 1
);

SELECT '✓ Repayment plan updated: £200/month (increased from £150)' AS Result;

UPDATE Debtor
SET vulnerable_flag = 1,
    updated_at = datetime('now')
WHERE debtor_id = (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999');

INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, user_id)
VALUES (
  (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999'),
  (SELECT debt_id FROM Debt WHERE debtor_id = (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999') AND original_balance = 5000.00),
  'phone', 'inbound', 'Debtor disclosed health issues - flagged as vulnerable', 1
);

SELECT '✓ Debtor flagged as vulnerable and communication logged' AS Result;

UPDATE RepaymentPlan
SET next_due_date = date(next_due_date, '+1 month')
WHERE plan_id = (
  SELECT plan_id FROM RepaymentPlan WHERE debt_id = (SELECT debt_id FROM Debt WHERE debtor_id = (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999') AND original_balance = 5000.00) LIMIT 1
);

SELECT '✓ Next payment due date updated' AS Result;

INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref)
VALUES (
  (SELECT debt_id FROM Debt WHERE debtor_id = (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999') AND original_balance = 5000.00),
  (SELECT plan_id FROM RepaymentPlan WHERE debt_id = (SELECT debt_id FROM Debt WHERE debtor_id = (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999') AND original_balance = 5000.00) LIMIT 1),
  200.00, datetime('now'), 'direct_debit', 'failed', 'TXN999002'
);

INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, user_id)
VALUES (
  (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999'),
  (SELECT debt_id FROM Debt WHERE debtor_id = (SELECT debtor_id FROM Debtor WHERE first_name = 'Michael' AND last_name = 'Wilson' AND phone = '07700900999') AND original_balance = 5000.00),
  'phone', 'outbound', 'Contacted debtor regarding failed payment - payment rescheduled', 1
);

SELECT '✓ Failed payment recorded and follow-up communication logged' AS Result;


INSERT INTO Debt (debtor_id, creditor_id, original_balance, outstanding_balance, interest_rate, status, opened_date)
VALUES (1, 2, 1000.00, 200.00, 0.1850, 'active', date('now', '-365 days'));

INSERT INTO Payment (debt_id, amount, payment_date, method, status, external_ref)
VALUES (
  (SELECT MAX(debt_id) FROM Debt WHERE debtor_id = 1 AND original_balance = 1000.00),
  200.00, datetime('now'), 'bank_transfer', 'success', 'TXN999003'
);

UPDATE Debt
SET status = 'settled',
    outstanding_balance = 0.00,
    closed_date = date('now'),
    updated_at = datetime('now')
WHERE debt_id = (SELECT MAX(debt_id) FROM Debt WHERE debtor_id = 1 AND original_balance = 1000.00);

SELECT '✓ Debt marked as SETTLED (soft delete)' AS Result;

INSERT INTO Communication (debtor_id, channel, direction, summary, user_id)
VALUES (1, 'email', 'outbound', 'TEST RECORD FOR DELETION DEMO', 1);

DELETE FROM Communication WHERE summary = 'TEST RECORD FOR DELETION DEMO';

SELECT '✓ Communication deleted (hard delete for duplicate/invalid record)' AS Result;

UPDATE RepaymentPlan
SET status = 'completed',
    updated_at = datetime('now')
WHERE debt_id = (SELECT MAX(debt_id) FROM Debt WHERE debtor_id = 1 AND original_balance = 1000.00)
  AND plan_id = (SELECT plan_id FROM RepaymentPlan WHERE debt_id = (SELECT MAX(debt_id) FROM Debt WHERE debtor_id = 1 AND original_balance = 1000.00) LIMIT 1);

SELECT '✓ Repayment plan closed/completed (payments remain for audit)' AS Result;



SELECT '⚠ Note: Debts with payment history cannot be deleted (referential integrity protection)' AS Important;



UPDATE RepaymentPlan
SET status = 'suspended',
    updated_at = datetime('now')
WHERE next_due_date < date('now') 
  AND status = 'active'
  AND debt_id IN (SELECT debt_id FROM Debt WHERE status = 'active');

SELECT '✓ Suspended overdue repayment plans' AS Result;
SELECT COUNT(*) AS 'Plans Suspended' FROM RepaymentPlan WHERE status = 'suspended';

INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, user_id)
SELECT 
    d.debtor_id,
    rp.debt_id,
    'sms',
    'outbound',
    'Payment reminder: £' || printf('%.2f', rp.agreed_amount) || ' due on ' || rp.next_due_date,
    5
FROM RepaymentPlan rp
JOIN Debt d ON rp.debt_id = d.debt_id
WHERE rp.next_due_date BETWEEN date('now') AND date('now', '+7 days')
  AND rp.status = 'active'
LIMIT 5;

SELECT '✓ Sent payment reminder SMS messages' AS Result;



SELECT '========== CRUD OPERATIONS SUMMARY ==========' AS Section;


SELECT 
    d.first_name || ' ' || d.last_name AS 'Debtor Name',
    COUNT(DISTINCT de.debt_id) AS 'Total Debts',
    '£' || printf('%.2f', SUM(de.outstanding_balance)) AS 'Total Outstanding',
    COUNT(p.payment_id) AS 'Payments Made',
    COUNT(c.comm_id) AS 'Communications'
FROM Debtor d
LEFT JOIN Debt de ON d.debtor_id = de.debtor_id
LEFT JOIN Payment p ON p.debt_id = de.debt_id
LEFT JOIN Communication c ON c.debtor_id = d.debtor_id
WHERE d.first_name = 'Michael' AND d.last_name = 'Wilson' AND d.phone = '07700900999'
GROUP BY d.debtor_id;


SELECT 
    event_type AS 'Event',
    entity_type AS 'Entity',
    entity_id AS 'ID',
    details AS 'Details',
    timestamp AS 'When'
FROM AuditEvent
WHERE details LIKE '%Wilson%'
   OR details LIKE '%5000%'
ORDER BY timestamp DESC
LIMIT 10;

SELECT '✓ CRUD operations demonstration complete!' AS Status;
