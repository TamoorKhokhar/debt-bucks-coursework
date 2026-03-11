-- ============================================================================
-- UK DEBT MANAGEMENT SYSTEM - ANALYTICS & DECISION SUPPORT QUERIES
-- ============================================================================
-- Purpose: Demonstrate data insights and decision-making capabilities
-- Context: Queries used by caseworkers, managers, and auditors
-- ============================================================================

-- ============================================================================
-- SECTION 1: DESCRIPTIVE ANALYTICS (What happened?)
-- ============================================================================

-- Query 1.1: Total outstanding debt by debtor (prioritization)
SELECT '1.1: TOTAL OUTSTANDING BY DEBTOR (Top 10)' AS Query_Title;

SELECT 
    d.debtor_id AS 'ID',
    d.first_name || ' ' || d.last_name AS 'Debtor Name',
    d.income_band AS 'Income',
    CASE WHEN d.vulnerable_flag = 1 THEN 'Yes' ELSE 'No' END AS 'Vulnerable',
    COUNT(DISTINCT de.debt_id) AS 'Debts',
    '£' || printf('%.2f', SUM(de.outstanding_balance)) AS 'Total Outstanding',
    printf('%.2f%%', AVG(de.interest_rate * 100)) AS 'Avg Interest'
FROM Debtor d
JOIN Debt de ON d.debtor_id = de.debtor_id
WHERE de.status = 'active'
GROUP BY d.debtor_id
ORDER BY SUM(de.outstanding_balance) DESC
LIMIT 10;

-- Query 1.2: Payment collection success rate (last 90 days)
SELECT '1.2: PAYMENT SUCCESS RATE (Last 90 Days)' AS Query_Title;

SELECT 
    COUNT(*) AS 'Total Payments',
    SUM(CASE WHEN status = 'success' THEN 1 ELSE 0 END) AS 'Successful',
    SUM(CASE WHEN status = 'failed' THEN 1 ELSE 0 END) AS 'Failed',
    SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END) AS 'Pending',
    printf('%.2f%%', 100.0 * SUM(CASE WHEN status = 'success' THEN 1 ELSE 0 END) / COUNT(*)) AS 'Success Rate',
    '£' || printf('%.2f', SUM(CASE WHEN status = 'success' THEN amount ELSE 0 END)) AS 'Amount Collected'
FROM Payment
WHERE payment_date >= date('now', '-90 days');

-- Query 1.3: Creditor portfolio summary (for reporting)
SELECT '1.3: CREDITOR PORTFOLIO SUMMARY' AS Query_Title;

SELECT 
    c.name AS 'Creditor',
    COUNT(DISTINCT d.debt_id) AS 'Total Debts',
    COUNT(DISTINCT d.debtor_id) AS 'Unique Debtors',
    '£' || printf('%.2f', SUM(d.original_balance)) AS 'Total Lent',
    '£' || printf('%.2f', SUM(d.outstanding_balance)) AS 'Outstanding',
    printf('%.2f%%', 100.0 * (SUM(d.original_balance) - SUM(d.outstanding_balance)) / SUM(d.original_balance)) AS 'Recovery %'
FROM Creditor c
LEFT JOIN Debt d ON c.creditor_id = d.creditor_id AND d.status = 'active'
GROUP BY c.creditor_id
HAVING COUNT(d.debt_id) > 0
ORDER BY SUM(d.outstanding_balance) DESC;

-- Query 1.4: Payment method analysis
SELECT '1.4: PAYMENT METHOD PREFERENCES' AS Query_Title;

SELECT 
    method AS 'Payment Method',
    COUNT(*) AS 'Count',
    printf('%.2f%%', 100.0 * COUNT(*) / (SELECT COUNT(*) FROM Payment)) AS '% of Total',
    '£' || printf('%.2f', SUM(amount)) AS 'Total Amount',
    printf('%.2f%%', 100.0 * SUM(CASE WHEN status = 'success' THEN 1 ELSE 0 END) / COUNT(*)) AS 'Success Rate'
FROM Payment
WHERE payment_date >= date('now', '-180 days')
GROUP BY method
ORDER BY COUNT(*) DESC;

-- Query 1.5: Monthly collection trends
SELECT '1.5: MONTHLY COLLECTION TREND (Last 6 Months)' AS Query_Title;

SELECT 
    strftime('%Y-%m', payment_date) AS 'Month',
    COUNT(*) AS 'Payments',
    SUM(CASE WHEN status = 'success' THEN 1 ELSE 0 END) AS 'Successful',
    '£' || printf('%.2f', SUM(CASE WHEN status = 'success' THEN amount ELSE 0 END)) AS 'Collected',
    printf('%.2f%%', 100.0 * SUM(CASE WHEN status = 'success' THEN 1 ELSE 0 END) / COUNT(*)) AS 'Success %'
FROM Payment
WHERE payment_date >= date('now', '-6 months')
GROUP BY strftime('%Y-%m', payment_date)
ORDER BY 'Month' DESC;

-- ============================================================================
-- SECTION 2: DIAGNOSTIC ANALYTICS (Why did it happen?)
-- ============================================================================

-- Query 2.1: Failed payments analysis (identify patterns)
SELECT '2.1: FAILED PAYMENTS ANALYSIS' AS Query_Title;

SELECT 
    d.first_name || ' ' || d.last_name AS 'Debtor',
    d.income_band AS 'Income',
    CASE WHEN d.vulnerable_flag = 1 THEN 'Yes' ELSE 'No' END AS 'Vulnerable',
    COUNT(p.payment_id) AS 'Failed Count',
    '£' || printf('%.2f', SUM(p.amount)) AS 'Failed Amount',
    MAX(p.payment_date) AS 'Last Failure',
    GROUP_CONCAT(DISTINCT p.method) AS 'Methods Tried'
FROM Payment p
JOIN Debt de ON p.debt_id = de.debt_id
JOIN Debtor d ON de.debtor_id = d.debtor_id
WHERE p.status = 'failed'
  AND p.payment_date >= date('now', '-90 days')
GROUP BY d.debtor_id
HAVING COUNT(p.payment_id) >= 1
ORDER BY COUNT(p.payment_id) DESC;

-- Query 2.2: Repayment plan compliance analysis
SELECT '2.2: REPAYMENT PLAN COMPLIANCE' AS Query_Title;

SELECT 
    d.first_name || ' ' || d.last_name AS 'Debtor',
    '£' || printf('%.2f', rp.agreed_amount) AS 'Agreed/Month',
    rp.frequency AS 'Frequency',
    COUNT(p.payment_id) AS 'Payments Made',
    '£' || printf('%.2f', COALESCE(SUM(CASE WHEN p.status = 'success' THEN p.amount END), 0)) AS 'Total Paid',
    '£' || printf('%.2f', de.outstanding_balance) AS 'Still Owed',
    CASE 
        WHEN COUNT(p.payment_id) = 0 THEN 'No Payments'
        WHEN COUNT(CASE WHEN p.status = 'failed' THEN 1 END) >= 2 THEN 'Struggling'
        WHEN COUNT(p.payment_id) >= 3 THEN 'On Track'
        ELSE 'New Plan'
    END AS 'Status'
FROM RepaymentPlan rp
JOIN Debt de ON rp.debt_id = de.debt_id
JOIN Debtor d ON de.debtor_id = d.debtor_id
LEFT JOIN Payment p ON p.plan_id = rp.plan_id
WHERE rp.status = 'active'
GROUP BY rp.plan_id
ORDER BY COUNT(p.payment_id) ASC;

-- Query 2.3: Vulnerable debtor outcomes
SELECT '2.3: VULNERABLE DEBTOR OUTCOMES' AS Query_Title;

SELECT 
    d.first_name || ' ' || d.last_name AS 'Debtor',
    '£' || printf('%.2f', SUM(de.outstanding_balance)) AS 'Outstanding',
    COUNT(DISTINCT p.payment_id) AS 'Payments',
    '£' || printf('%.2f', SUM(CASE WHEN p.status = 'success' THEN p.amount ELSE 0 END)) AS 'Paid',
    COUNT(CASE WHEN p.status = 'failed' THEN 1 END) AS 'Failed',
    COUNT(DISTINCT c.comm_id) AS 'Contacts',
    MAX(c.timestamp) AS 'Last Contact'
FROM Debtor d
JOIN Debt de ON d.debtor_id = de.debtor_id AND de.status = 'active'
LEFT JOIN Payment p ON p.debt_id = de.debt_id
LEFT JOIN Communication c ON c.debtor_id = d.debtor_id
WHERE d.vulnerable_flag = 1
GROUP BY d.debtor_id
ORDER BY SUM(de.outstanding_balance) DESC;

-- ============================================================================
-- SECTION 3: PREDICTIVE ANALYTICS (What might happen?)
-- ============================================================================

-- Query 3.1: At-risk debtors (likely to default)
SELECT '3.1: HIGH-RISK DEBTORS (Likely to Default)' AS Query_Title;

SELECT 
    d.debtor_id AS 'ID',
    d.first_name || ' ' || d.last_name AS 'Debtor',
    d.income_band AS 'Income',
    '£' || printf('%.2f', SUM(de.outstanding_balance)) AS 'Outstanding',
    COUNT(CASE WHEN p.status = 'failed' AND p.payment_date >= date('now', '-90 days') THEN 1 END) AS 'Failed (90d)',
    CAST(julianday('now') - julianday(MAX(CASE WHEN p.status = 'success' THEN p.payment_date END)) AS INTEGER) AS 'Days Since Success',
    CASE 
        WHEN COUNT(CASE WHEN p.status = 'failed' THEN 1 END) >= 3 AND d.income_band = 'low' THEN 'CRITICAL'
        WHEN COUNT(CASE WHEN p.status = 'failed' THEN 1 END) >= 2 THEN 'HIGH'
        ELSE 'MEDIUM'
    END AS 'Risk Level'
FROM Debtor d
JOIN Debt de ON d.debtor_id = de.debtor_id AND de.status = 'active'
LEFT JOIN Payment p ON p.debt_id = de.debt_id
GROUP BY d.debtor_id
HAVING COUNT(CASE WHEN p.status = 'failed' AND p.payment_date >= date('now', '-90 days') THEN 1 END) >= 1
ORDER BY 
    CASE 
        WHEN COUNT(CASE WHEN p.status = 'failed' THEN 1 END) >= 3 AND d.income_band = 'low' THEN 1
        WHEN COUNT(CASE WHEN p.status = 'failed' THEN 1 END) >= 2 THEN 2
        ELSE 3
    END,
    SUM(de.outstanding_balance) DESC;

-- Query 3.2: Projected collections (next 30 days)
SELECT '3.2: PROJECTED COLLECTIONS (Next 30 Days)' AS Query_Title;

SELECT 
    rp.next_due_date AS 'Due Date',
    COUNT(*) AS 'Plans Due',
    '£' || printf('%.2f', SUM(rp.agreed_amount)) AS 'Expected Amount',
    '£' || printf('%.2f', SUM(rp.agreed_amount) * 0.85) AS 'Projected (85%)',
    COUNT(CASE WHEN d.vulnerable_flag = 1 THEN 1 END) AS 'Vulnerable'
FROM RepaymentPlan rp
JOIN Debt de ON rp.debt_id = de.debt_id
JOIN Debtor d ON de.debtor_id = d.debtor_id
WHERE rp.status = 'active'
  AND rp.next_due_date BETWEEN date('now') AND date('now', '+30 days')
GROUP BY rp.next_due_date
ORDER BY rp.next_due_date;

-- ============================================================================
-- SECTION 4: PRESCRIPTIVE ANALYTICS (What should we do?)
-- ============================================================================

-- Query 4.1: PRIORITY ACTION LIST - Vulnerable debtors needing urgent contact
SELECT '4.1: URGENT - Vulnerable Debtors Needing Contact' AS Query_Title;

SELECT 
    d.debtor_id AS 'ID',
    d.first_name || ' ' || d.last_name AS 'Name',
    d.phone AS 'Phone',
    d.email AS 'Email',
    '£' || printf('%.2f', SUM(de.outstanding_balance)) AS 'Outstanding',
    MAX(c.timestamp) AS 'Last Contact',
    COALESCE(CAST(julianday('now') - julianday(MAX(c.timestamp)) AS INTEGER), 999) AS 'Days No Contact',
    'WELFARE CHECK REQUIRED' AS 'Action'
FROM Debtor d
JOIN Debt de ON d.debtor_id = de.debtor_id AND de.status = 'active'
LEFT JOIN Communication c ON c.debtor_id = d.debtor_id
WHERE d.vulnerable_flag = 1
GROUP BY d.debtor_id
HAVING MAX(c.timestamp) IS NULL 
    OR CAST(julianday('now') - julianday(MAX(c.timestamp)) AS INTEGER) > 14
ORDER BY COALESCE(CAST(julianday('now') - julianday(MAX(c.timestamp)) AS INTEGER), 999) DESC
LIMIT 10;

-- Query 4.2: PRIORITY ACTION LIST - Repayment plans requiring review
SELECT '4.2: URGENT - Plans Requiring Review/Adjustment' AS Query_Title;

SELECT 
    de.debt_id AS 'Debt ID',
    d.first_name || ' ' || d.last_name AS 'Debtor',
    '£' || printf('%.2f', de.outstanding_balance) AS 'Outstanding',
    COALESCE('£' || printf('%.2f', rp.agreed_amount), 'No Plan') AS 'Current Plan',
    rp.next_due_date AS 'Next Due',
    CASE 
        WHEN rp.plan_id IS NULL THEN 'NO PLAN SET'
        WHEN rp.next_due_date < date('now') THEN 'OVERDUE ' || CAST(julianday('now') - julianday(rp.next_due_date) AS INTEGER) || ' days'
        WHEN (de.outstanding_balance / NULLIF(rp.agreed_amount, 0)) > 120 THEN 'UNREALISTIC TIMELINE'
        ELSE 'REVIEW NEEDED'
    END AS 'Issue',
    CASE 
        WHEN rp.plan_id IS NULL THEN 'Create repayment plan immediately'
        WHEN rp.next_due_date < date('now') THEN 'Contact debtor - plan suspended?'
        ELSE 'Adjust plan based on affordability'
    END AS 'Recommended Action'
FROM Debt de
JOIN Debtor d ON de.debtor_id = d.debtor_id
LEFT JOIN RepaymentPlan rp ON de.debt_id = rp.debt_id AND rp.status = 'active'
WHERE de.status = 'active'
  AND (
      rp.plan_id IS NULL 
      OR rp.next_due_date < date('now')
      OR (de.outstanding_balance / NULLIF(rp.agreed_amount, 0)) > 120
  )
ORDER BY 
    CASE 
        WHEN rp.plan_id IS NULL THEN 1
        WHEN rp.next_due_date < date('now') THEN 2
        ELSE 3
    END,
    de.outstanding_balance DESC
LIMIT 10;

-- Query 4.3: PRIORITY ACTION LIST - Failed payments requiring follow-up
SELECT '4.3: URGENT - Failed Payments Requiring Follow-Up' AS Query_Title;

SELECT 
    p.payment_id AS 'Payment ID',
    d.first_name || ' ' || d.last_name AS 'Debtor',
    d.phone AS 'Phone',
    '£' || printf('%.2f', p.amount) AS 'Amount',
    p.payment_date AS 'Failed Date',
    CAST(julianday('now') - julianday(p.payment_date) AS INTEGER) AS 'Days Ago',
    p.method AS 'Method',
    CASE 
        WHEN c.comm_id IS NULL THEN 'NO FOLLOW-UP'
        ELSE 'Contacted'
    END AS 'Follow-Up Status',
    CASE 
        WHEN c.comm_id IS NULL THEN 'Contact immediately to reschedule'
        ELSE 'Monitor for retry'
    END AS 'Action'
FROM Payment p
JOIN Debt de ON p.debt_id = de.debt_id
JOIN Debtor d ON de.debtor_id = d.debtor_id
LEFT JOIN Communication c ON c.debt_id = de.debt_id 
    AND c.timestamp > p.payment_date 
    AND c.summary LIKE '%failed%'
WHERE p.status = 'failed'
  AND p.payment_date >= date('now', '-30 days')
ORDER BY c.comm_id IS NULL DESC, p.payment_date DESC
LIMIT 15;

-- Query 4.4: Caseworker workload distribution
SELECT '4.4: CASEWORKER WORKLOAD ANALYSIS' AS Query_Title;

SELECT 
    u.display_name AS 'Caseworker',
    COUNT(DISTINCT rp.plan_id) AS 'Active Plans',
    COUNT(DISTINCT c.comm_id) AS 'Communications (30d)',
    '£' || printf('%.2f', COALESCE(SUM(de.outstanding_balance), 0)) AS 'Portfolio Value',
    COUNT(CASE WHEN d.vulnerable_flag = 1 THEN 1 END) AS 'Vulnerable Cases'
FROM UserAccount u
LEFT JOIN RepaymentPlan rp ON u.user_id = rp.created_by AND rp.status = 'active'
LEFT JOIN Debt de ON rp.debt_id = de.debt_id AND de.status = 'active'
LEFT JOIN Debtor d ON de.debtor_id = d.debtor_id
LEFT JOIN Communication c ON u.user_id = c.user_id 
    AND c.timestamp >= date('now', '-30 days')
WHERE u.role = 'caseworker'
GROUP BY u.user_id
ORDER BY COUNT(DISTINCT rp.plan_id) DESC;

-- ============================================================================
-- SECTION 5: REGULATORY & COMPLIANCE REPORTING
-- ============================================================================

-- Query 5.1: GDPR compliance - Data subject access requests
SELECT '5.1: GDPR - Data Subject Summary (Debtor ID 1)' AS Query_Title;

SELECT 'Personal Data' AS Category, COUNT(*) AS Records FROM Debtor WHERE debtor_id = 1
UNION ALL
SELECT 'Debts', COUNT(*) FROM Debt WHERE debtor_id = 1
UNION ALL
SELECT 'Payments', COUNT(*) FROM Payment WHERE debt_id IN (SELECT debt_id FROM Debt WHERE debtor_id = 1)
UNION ALL
SELECT 'Communications', COUNT(*) FROM Communication WHERE debtor_id = 1
UNION ALL
SELECT 'Audit Events', COUNT(*) FROM AuditEvent WHERE entity_type = 'Debtor' AND entity_id = 1;

-- Query 5.2: Audit trail for regulatory review
SELECT '5.2: AUDIT TRAIL (Last 30 Days)' AS Query_Title;

SELECT 
    ae.timestamp AS 'When',
    ae.event_type AS 'Event',
    ae.entity_type AS 'Entity',
    ae.entity_id AS 'ID',
    u.display_name AS 'User',
    ae.details AS 'Details'
FROM AuditEvent ae
LEFT JOIN UserAccount u ON ae.user_id = u.user_id
WHERE ae.timestamp >= date('now', '-30 days')
ORDER BY ae.timestamp DESC
LIMIT 20;

-- Query 5.3: FCA reporting - Vulnerable customer handling
SELECT '5.3: FCA - Vulnerable Customer Oversight' AS Query_Title;

SELECT 
    COUNT(DISTINCT d.debtor_id) AS 'Vulnerable Debtors',
    COUNT(DISTINCT de.debt_id) AS 'Total Debts',
    '£' || printf('%.2f', SUM(de.outstanding_balance)) AS 'Total Outstanding',
    COUNT(DISTINCT CASE WHEN rp.status = 'active' THEN rp.plan_id END) AS 'Active Plans',
    COUNT(DISTINCT c.comm_id) AS 'Communications (30d)',
    CAST(ROUND(AVG(julianday('now') - julianday(c.timestamp)), 0) AS INTEGER) || ' days' AS 'Avg Days Since Contact'
FROM Debtor d
JOIN Debt de ON d.debtor_id = de.debtor_id AND de.status = 'active'
LEFT JOIN RepaymentPlan rp ON de.debt_id = rp.debt_id
LEFT JOIN Communication c ON c.debtor_id = d.debtor_id 
    AND c.timestamp >= date('now', '-30 days')
WHERE d.vulnerable_flag = 1;

-- ============================================================================
-- END OF ANALYTICS QUERIES
-- ============================================================================

SELECT '✓ Analytics and decision support queries complete!' AS Status;
SELECT 'These queries provide insights for caseworkers, managers, and regulators' AS Purpose;
