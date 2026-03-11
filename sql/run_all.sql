-- ============================================================================
-- QUICK START SCRIPT - Run all SQL files in sequence
-- ============================================================================
-- Purpose: Complete database setup and demonstration
-- Usage: sqlite3 debt_management.db < sql/run_all.sql
-- ============================================================================

-- Enable foreign keys
PRAGMA foreign_keys = ON;

-- Step 1: Create schema
.read sql/schema.sql

-- Step 2: Load sample data
.read sql/seed_data.sql

-- Step 3: Run CRUD demonstrations
.read sql/crud_operations.sql

-- Step 4: Run analytics queries
.read sql/analytics_queries.sql

SELECT '========================================';
SELECT '✓ FULL PROTOTYPE DEMONSTRATION COMPLETE';
SELECT '========================================';
