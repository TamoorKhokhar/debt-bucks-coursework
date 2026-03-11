-- ============================================================================
-- UK DEBT MANAGEMENT SYSTEM - SAMPLE DATA (DML)
-- ============================================================================
-- Purpose: Insert realistic test data based on UK debt statistics
-- Context: Simulates a debt advice service managing ~50 debtors
-- Data Source: UK debt statistics (8M+ over-indebted adults, avg £16k debt)
-- ============================================================================

-- ============================================================================
-- 1. USER ACCOUNTS (Caseworkers and Staff)
-- ============================================================================
INSERT INTO UserAccount (username, role, display_name) VALUES
('alice.smith', 'caseworker', 'Alice Smith');
INSERT INTO UserAccount (username, role, display_name) VALUES
('bob.jones', 'manager', 'Bob Jones');
INSERT INTO UserAccount (username, role, display_name) VALUES
('carol.white', 'caseworker', 'Carol White');
INSERT INTO UserAccount (username, role, display_name) VALUES
('david.brown', 'auditor', 'David Brown');
INSERT INTO UserAccount (username, role, display_name) VALUES
('system', 'system', 'System User');

-- ============================================================================
-- 2. CREDITORS (UK Consumer Lenders)
-- ============================================================================
INSERT INTO Creditor (name, contact) VALUES ('Barclaycard', 'collections@barclaycard.co.uk');
INSERT INTO Creditor (name, contact) VALUES ('Capital One UK', 'support@capitalone.co.uk');
INSERT INTO Creditor (name, contact) VALUES ('Provident Financial', 'contact@provident.co.uk');
INSERT INTO Creditor (name, contact) VALUES ('Amigo Loans', 'help@amigoloans.co.uk');
INSERT INTO Creditor (name, contact) VALUES ('Vanquis Bank', 'info@vanquis.co.uk');
INSERT INTO Creditor (name, contact) VALUES ('Lloyds Bank Personal Loan', 'loans@lloydsbank.co.uk');
INSERT INTO Creditor (name, contact) VALUES ('HSBC Credit Card', 'credit@hsbc.co.uk');
INSERT INTO Creditor (name, contact) VALUES ('Tesco Bank', 'support@tescobank.com');
INSERT INTO Creditor (name, contact) VALUES ('Santander UK', 'help@santander.co.uk');
INSERT INTO Creditor (name, contact) VALUES ('Metro Bank', 'info@metrobank.co.uk');

-- ============================================================================
-- 3. DEBTORS (UK Consumers with Debt Issues)
-- ============================================================================
-- Note: Based on realistic UK demographics and debt profiles

-- High-risk vulnerable debtors (low income, high debt)
INSERT INTO Debtor (first_name, last_name, dob, postcode, phone, email, income_band, vulnerable_flag, consent_data_processing) VALUES
('John', 'Smith', '1985-03-15', 'SW1A 1AA', '07700900001', 'john.smith@example.com', 'low', 1, 1);
INSERT INTO Debtor (first_name, last_name, dob, postcode, phone, email, income_band, vulnerable_flag, consent_data_processing) VALUES
('Mohammed', 'Khan', '1978-11-03', 'B1 1BB', '07700900002', 'mo.khan@example.com', 'low', 1, 1);


-- Medium-risk debtors
INSERT INTO Debtor (first_name, last_name, dob, postcode, phone, email, income_band, vulnerable_flag, consent_data_processing) VALUES
('Sarah', 'Johnson', '1992-07-22', 'M1 1AD', '07700900006', 'sarah.j@example.com', 'medium', 0, 1);
INSERT INTO Debtor (first_name, last_name, dob, postcode, phone, email, income_band, vulnerable_flag, consent_data_processing) VALUES
('Emily', 'Williams', '1988-05-30', 'LS1 1BA', '07700900007', 'emily.w@example.com', 'medium', 0, 1);
INSERT INTO Debtor (first_name, last_name, dob, postcode, phone, email, income_band, vulnerable_flag, consent_data_processing) VALUES
('Aisha', 'Patel', '1990-01-20', 'E1 6AN', '07700900008', 'aisha.p@example.com', 'medium', 0, 1);


-- Lower-risk debtors (higher income)
INSERT INTO Debtor (first_name, last_name, dob, postcode, phone, email, income_band, vulnerable_flag, consent_data_processing) VALUES
('Lisa', 'Anderson', '1995-04-17', 'NE1 1EE', '07700900011', 'lisa.a@example.com', 'high', 0, 1);
INSERT INTO Debtor (first_name, last_name, dob, postcode, phone, email, income_band, vulnerable_flag, consent_data_processing) VALUES
('Robert', 'Thomas', '1989-09-05', 'CB2 1TN', '07700900012', 'robert.t@example.com', 'high', 0, 1);


-- Additional debtors for statistical validity
INSERT INTO Debtor (first_name, last_name, dob, postcode, phone, email, income_band, vulnerable_flag, consent_data_processing) VALUES
('Michael', 'Davis', '1986-02-14', 'SE1 9SG', '07700900014', 'michael.d@example.com', 'low', 0, 1);
INSERT INTO Debtor (first_name, last_name, dob, postcode, phone, email, income_band, vulnerable_flag, consent_data_processing) VALUES
('Emma', 'Garcia', '1993-07-19', 'BN1 1AB', '07700900015', 'emma.g@example.com', 'medium', 1, 1);
INSERT INTO Debtor (first_name, last_name, dob, postcode, phone, email, income_band, vulnerable_flag, consent_data_processing) VALUES
('Matthew', 'Walker', '1984-08-03', 'SO14 0AA', '07700900020', 'matthew.w@example.com', 'high', 0, 1);

-- ============================================================================
-- 4. DEBTS (Individual Debt Obligations)
-- ============================================================================
-- Note: Outstanding balances range from £500 to £35,000 (realistic UK range)

-- High-balance vulnerable debtors
INSERT INTO Debt (debtor_id, creditor_id, original_balance, outstanding_balance, interest_rate, status, opened_date) VALUES
(1, 1, 12000.00, 10500.00, 0.1890, 'active', '2023-06-15');
INSERT INTO Debt (debtor_id, creditor_id, original_balance, outstanding_balance, interest_rate, status, opened_date) VALUES
(1, 3, 8500.00, 7800.00, 0.2450, 'active', '2022-11-20');
INSERT INTO Debt (debtor_id, creditor_id, original_balance, outstanding_balance, interest_rate, status, opened_date) VALUES
(2, 2, 18500.00, 16200.00, 0.1995, 'active', '2023-01-10');
INSERT INTO Debt (debtor_id, creditor_id, original_balance, outstanding_balance, interest_rate, status, opened_date) VALUES
(2, 5, 9800.00, 9100.00, 0.2890, 'active', '2022-08-05');
INSERT INTO Debt (debtor_id, creditor_id, original_balance, outstanding_balance, interest_rate, status, opened_date) VALUES
(3, 1, 22000.00, 19500.00, 0.1750, 'active', '2022-05-12');

-- Medium-balance debtors
INSERT INTO Debt (debtor_id, creditor_id, original_balance, outstanding_balance, interest_rate, status, opened_date) VALUES
(6, 1, 5500.00, 4200.00, 0.1790, 'active', '2023-07-11');
INSERT INTO Debt (debtor_id, creditor_id, original_balance, outstanding_balance, interest_rate, status, opened_date) VALUES
(6, 8, 3200.00, 2800.00, 0.1250, 'active', '2024-01-15');
INSERT INTO Debt (debtor_id, creditor_id, original_balance, outstanding_balance, interest_rate, status, opened_date) VALUES
(7, 2, 6800.00, 5900.00, 0.1995, 'active', '2023-05-20');

-- Lower-balance higher-income debtors
INSERT INTO Debt (debtor_id, creditor_id, original_balance, outstanding_balance, interest_rate, status, opened_date) VALUES
(11, 7, 2800.00, 2100.00, 0.1650, 'active', '2024-03-10');
INSERT INTO Debt (debtor_id, creditor_id, original_balance, outstanding_balance, interest_rate, status, opened_date) VALUES
(12, 8, 3500.00, 2900.00, 0.1150, 'active', '2024-02-14');
INSERT INTO Debt (debtor_id, creditor_id, original_balance, outstanding_balance, interest_rate, status, opened_date) VALUES
(13, 10, 4200.00, 3700.00, 0.0899, 'active', '2024-01-05');

-- Additional debts for complexity
INSERT INTO Debt (debtor_id, creditor_id, original_balance, outstanding_balance, interest_rate, status, opened_date) VALUES
(14, 4, 11200.00, 10100.00, 0.3950, 'active', '2023-06-22');
INSERT INTO Debt (debtor_id, creditor_id, original_balance, outstanding_balance, interest_rate, status, opened_date) VALUES
(15, 1, 8700.00, 7500.00, 0.1890, 'active', '2023-04-17');
INSERT INTO Debt (debtor_id, creditor_id, original_balance, outstanding_balance, interest_rate, status, opened_date) VALUES
(15, 3, 6200.00, 5800.00, 0.2450, 'active', '2023-10-12');
INSERT INTO Debt (debtor_id, creditor_id, original_balance, outstanding_balance, interest_rate, status, opened_date) VALUES
(16, 2, 13500.00, 12200.00, 0.1995, 'active', '2023-02-28');


-- Some settled debts for historical data
INSERT INTO Debt (debtor_id, creditor_id, original_balance, outstanding_balance, interest_rate, status, opened_date) VALUES
(6, 9, 2500.00, 0.00, 0.0799, 'settled', '2022-08-15');
INSERT INTO Debt (debtor_id, creditor_id, original_balance, outstanding_balance, interest_rate, status, opened_date) VALUES
(11, 1, 1800.00, 0.00, 0.1890, 'settled', '2023-01-10');
INSERT INTO Debt (debtor_id, creditor_id, original_balance, outstanding_balance, interest_rate, status, opened_date) VALUES
(12, 2, 2200.00, 0.00, 0.1995, 'settled', '2023-06-22');

-- ============================================================================
-- 5. REPAYMENT PLANS
-- ============================================================================
-- Note: Plans vary by income and outstanding balance

-- Active plans for vulnerable/low-income debtors (smaller payments)
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(1, 150.00, 'monthly', '2026-03-15', 'active', 1);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(2, 100.00, 'monthly', '2026-03-20', 'active', 1);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(3, 200.00, 'monthly', '2026-03-10', 'active', 1);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(4, 120.00, 'monthly', '2026-03-25', 'active', 1);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(5, 250.00, 'monthly', '2026-03-12', 'active', 3);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(6, 180.00, 'monthly', '2026-03-22', 'active', 3);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(7, 140.00, 'monthly', '2026-03-18', 'active', 1);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(8, 160.00, 'monthly', '2026-03-14', 'active', 1);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(9, 110.00, 'monthly', '2026-04-02', 'active', 3);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(10, 90.00, 'monthly', '2026-03-08', 'active', 3);

-- Plans for medium-income debtors
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(11, 180.00, 'monthly', '2026-03-11', 'active', 1);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(12, 120.00, 'monthly', '2026-03-15', 'active', 1);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(13, 200.00, 'monthly', '2026-03-20', 'active', 3);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(14, 220.00, 'monthly', '2026-03-12', 'active', 3);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(15, 140.00, 'monthly', '2026-04-05', 'active', 1);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(16, 160.00, 'monthly', '2026-03-05', 'active', 1);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(17, 240.00, 'monthly', '2026-03-18', 'active', 3);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(18, 180.00, 'monthly', '2026-03-22', 'active', 3);

-- Plans for higher-income debtors (larger payments)
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(19, 300.00, 'monthly', '2026-03-10', 'active', 1);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(20, 350.00, 'monthly', '2026-03-14', 'active', 1);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(21, 400.00, 'monthly', '2026-03-05', 'active', 3);

-- Additional plans
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(22, 180.00, 'monthly', '2026-03-22', 'active', 1);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(23, 190.00, 'monthly', '2026-03-17', 'active', 3);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(24, 150.00, 'monthly', '2026-03-30', 'active', 1);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(25, 210.00, 'monthly', '2026-02-28', 'active', 1);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(26, 170.00, 'monthly', '2026-03-12', 'active', 3);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(27, 220.00, 'monthly', '2026-03-15', 'active', 3);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(28, 160.00, 'monthly', '2026-04-08', 'active', 1);
INSERT INTO RepaymentPlan (debt_id, agreed_amount, frequency, next_due_date, status, created_by) VALUES
(29, 400.00, 'monthly', '2026-03-20', 'active', 1);

-- ============================================================================
-- 6. PAYMENTS (Transaction History)
-- ============================================================================
-- Note: Mix of successful and failed payments (realistic ~85% success rate)

-- Recent successful payments
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(1, 1, 150.00, '2026-02-15', 'bank_transfer', 'success', 'TXN001234');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(1, 1, 150.00, '2026-01-15', 'bank_transfer', 'success', 'TXN001189');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(2, 2, 100.00, '2026-02-20', 'debit_card', 'success', 'TXN001267');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(3, 3, 200.00, '2026-02-10', 'standing_order', 'success', 'TXN001245');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(4, 4, 120.00, '2026-02-25', 'bank_transfer', 'success', 'TXN001298');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(5, 5, 250.00, '2026-02-12', 'standing_order', 'success', 'TXN001256');

-- Failed payments (payment bounce/insufficient funds)
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(6, 6, 180.00, '2026-02-22', 'direct_debit', 'failed', 'TXN001277');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(7, 7, 140.00, '2026-02-18', 'direct_debit', 'failed', 'TXN001282');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(8, 8, 160.00, '2026-02-14', 'debit_card', 'failed', 'TXN001270');

-- Older payment history
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(1, 1, 150.00, '2025-12-15', 'bank_transfer', 'success', 'TXN000891');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(1, 1, 150.00, '2025-11-15', 'bank_transfer', 'success', 'TXN000678');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(2, 2, 100.00, '2025-12-20', 'debit_card', 'success', 'TXN000912');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(3, 3, 200.00, '2025-12-10', 'standing_order', 'success', 'TXN000856');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(3, 3, 200.00, '2025-11-10', 'standing_order', 'success', 'TXN000623');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(4, 4, 120.00, '2025-12-25', 'bank_transfer', 'failed', 'TXN000945');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(5, 5, 250.00, '2025-12-12', 'standing_order', 'success', 'TXN000867');

-- Medium-income debtor payments
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(11, 11, 180.00, '2026-02-11', 'standing_order', 'success', 'TXN001248');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(12, 12, 120.00, '2026-02-15', 'bank_transfer', 'success', 'TXN001271');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(13, 13, 200.00, '2026-02-20', 'standing_order', 'success', 'TXN001285');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(14, 14, 220.00, '2026-02-12', 'debit_card', 'success', 'TXN001259');

-- High-income debtor payments (consistent)
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(19, 19, 300.00, '2026-02-10', 'standing_order', 'success', 'TXN001246');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(20, 20, 350.00, '2026-02-14', 'standing_order', 'success', 'TXN001269');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(21, 21, 400.00, '2026-02-05', 'standing_order', 'success', 'TXN001230');

-- Additional payment attempts
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(15, 15, 140.00, '2025-12-28', 'direct_debit', 'failed', 'TXN000958');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(16, 16, 160.00, '2026-02-05', 'bank_transfer', 'success', 'TXN001231');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(17, 17, 240.00, '2026-02-18', 'standing_order', 'success', 'TXN001283');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(18, 18, 180.00, '2026-02-22', 'bank_transfer', 'success', 'TXN001291');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(22, 22, 180.00, '2026-02-22', 'debit_card', 'success', 'TXN001292');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(23, 23, 190.00, '2026-02-17', 'standing_order', 'success', 'TXN001280');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(24, 24, 150.00, '2025-12-30', 'bank_transfer', 'failed', 'TXN000967');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(25, 25, 210.00, '2026-01-28', 'direct_debit', 'failed', 'TXN001198');
INSERT INTO Payment (debt_id, plan_id, amount, payment_date, method, status, external_ref) VALUES
(27, 27, 220.00, '2026-02-15', 'standing_order', 'success', 'TXN001272');

-- ============================================================================
-- 7. COMMUNICATIONS (Debtor Contact Log)
-- ============================================================================
-- Note: Regulatory requirement to log all debtor contact

-- Recent communications with vulnerable debtors
INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, timestamp, user_id) VALUES
(1, 1, 'phone', 'outbound', 'Discussed repayment plan adjustment due to reduced hours', '2026-02-20 10:30:00', 1);
INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, timestamp, user_id) VALUES
(1, 2, 'email', 'outbound', 'Sent debt consolidation options', '2026-02-15 14:22:00', 1);
INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, timestamp, user_id) VALUES
(2, 3, 'phone', 'inbound', 'Debtor called to report financial difficulty', '2026-02-18 11:45:00', 3);
INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, timestamp, user_id) VALUES
(3, 5, 'sms', 'outbound', 'Payment reminder for upcoming due date', '2026-02-25 09:00:00', 5);
INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, timestamp, user_id) VALUES
(4, 7, 'letter', 'outbound', 'Formal notice of missed payment', '2026-02-22 00:00:00', 1);
INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, timestamp, user_id) VALUES
(5, 9, 'phone', 'outbound', 'Welfare check - vulnerable debtor', '2026-02-12 15:30:00', 3);

-- Standard communications
INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, timestamp, user_id) VALUES
(6, 11, 'email', 'outbound', 'Monthly statement sent', '2026-02-01 08:00:00', 5);
INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, timestamp, user_id) VALUES
(7, 13, 'phone', 'inbound', 'Debtor confirmed payment will be made', '2026-02-19 13:20:00', 1);
INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, timestamp, user_id) VALUES
(8, 14, 'sms', 'outbound', 'Payment confirmation received', '2026-02-12 16:45:00', 5);
INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, timestamp, user_id) VALUES
(9, 16, 'email', 'outbound', 'Request for updated income/expenditure', '2026-02-10 10:15:00', 3);

-- Failed payment follow-ups
INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, timestamp, user_id) VALUES
(6, 6, 'phone', 'outbound', 'Follow-up on failed payment - arranged retry', '2026-02-23 11:00:00', 1);
INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, timestamp, user_id) VALUES
(7, 7, 'phone', 'outbound', 'Discussed reasons for payment failure', '2026-02-19 14:30:00', 3);
INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, timestamp, user_id) VALUES
(8, 8, 'email', 'outbound', 'Alternative payment arrangement offered', '2026-02-15 09:45:00', 1);

-- Older communications
INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, timestamp, user_id) VALUES
(1, 1, 'phone', 'outbound', 'Initial debt advice consultation', '2025-11-10 10:00:00', 1);
INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, timestamp, user_id) VALUES
(2, 3, 'email', 'outbound', 'Welcome email with repayment plan details', '2025-10-15 14:30:00', 1);
INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, timestamp, user_id) VALUES
(3, 5, 'phone', 'inbound', 'Debtor requested plan review', '2025-12-05 11:20:00', 3);

-- High-income debtor communications (minimal - plans working well)
INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, timestamp, user_id) VALUES
(11, 19, 'email', 'outbound', 'Annual review reminder', '2026-01-05 09:00:00', 5);
INSERT INTO Communication (debtor_id, debt_id, channel, direction, summary, timestamp, user_id) VALUES
(12, 20, 'email', 'outbound', 'Payment confirmation', '2026-02-14 12:00:00', 5);

-- ============================================================================
-- 8. AUDIT EVENTS (Sample audit trail)
-- ============================================================================
-- Note: Triggers will auto-populate most audit events; these are manual entries
INSERT INTO AuditEvent (event_type, entity_type, entity_id, user_id, details) VALUES
('system', 'Database', NULL, 5, 'Database initialized with sample data');
INSERT INTO AuditEvent (event_type, entity_type, entity_id, user_id, details) VALUES
('create', 'Debtor', 1, 1, 'New debtor intake - John Smith');
INSERT INTO AuditEvent (event_type, entity_type, entity_id, user_id, details) VALUES
('create', 'Debtor', 2, 1, 'New debtor intake - Mohammed Khan');
INSERT INTO AuditEvent (event_type, entity_type, entity_id, user_id, details) VALUES
('update', 'RepaymentPlan', 1, 1, 'Plan amount adjusted from £120 to £150');
INSERT INTO AuditEvent (event_type, entity_type, entity_id, user_id, details) VALUES
('update', 'Debtor', 5, 3, 'Vulnerable flag set - health issues disclosed');
INSERT INTO AuditEvent (event_type, entity_type, entity_id, user_id, details) VALUES
('view', 'Debtor', 1, 2, 'Manager reviewed debtor file for audit');
INSERT INTO AuditEvent (event_type, entity_type, entity_id, user_id, details) VALUES
('export', 'Report', NULL, 4, 'Auditor exported payment data for Q4 2025');

-- ============================================================================
-- VERIFICATION QUERIES (Run these to confirm data loaded correctly)
-- ============================================================================

-- Summary statistics
SELECT 'Total Debtors' AS Metric, COUNT(*) AS Value FROM Debtor
UNION ALL
SELECT 'Total Debts', COUNT(*) FROM Debt
UNION ALL
SELECT 'Active Debts', COUNT(*) FROM Debt WHERE status = 'active'
UNION ALL
SELECT 'Total Payments', COUNT(*) FROM Payment
UNION ALL
SELECT 'Successful Payments', COUNT(*) FROM Payment WHERE status = 'success'
UNION ALL
SELECT 'Failed Payments', COUNT(*) FROM Payment WHERE status = 'failed'
UNION ALL
SELECT 'Total Outstanding (£)', CAST(SUM(outstanding_balance) AS TEXT) FROM Debt WHERE status = 'active'
UNION ALL
SELECT 'Average Debt (£)', CAST(ROUND(AVG(outstanding_balance), 2) AS TEXT) FROM Debt WHERE status = 'active';
