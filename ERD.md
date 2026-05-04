# Syrian Bank ERD (Text)

## Tables
- branches(id PK, name UNIQUE, city, address, new_currency_stock)
- employees(id PK, branch_id FK->branches.id, name, phone UNIQUE, role, username UNIQUE, password)
- customers(id PK, full_name, national_id UNIQUE, phone, address)
- transactions(id PK, customer_id FK->customers.id, employee_id FK->employees.id, branch_id FK->branches.id, old_amount, new_amount, commission, created_at)
- old_currency_packages(id PK, transaction_id FK->transactions.id, branch_id FK->branches.id, status, created_at)
- stock_movements(id PK, branch_id FK->branches.id, amount, movement_type, created_at)

## Relations
- branches 1---* employees
- branches 1---* transactions
- branches 1---* old_currency_packages
- branches 1---* stock_movements
- employees 1---* transactions
- customers 1---* transactions
- transactions 1---* old_currency_packages
