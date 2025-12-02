# Architecture Decision: Users vs People

## Current Design

### Two Separate Tables

1. **`users` Table** - System users (authentication)
   - People who log into the ledger system
   - Have email, password, role
   - Own transactions

2. **`people` Table** - Transaction parties
   - People/entities you transact with
   - Don't have system accounts
   - Track loans, balances with them

### Why This Design?

**Use Case Example:**
```
User: "John Admin" (logs into system)
  ├─ Transaction: Received ₹10,000 from "Jane Smith" (Person)
  ├─ Transaction: Paid ₹5,000 to "Bob's Store" (Person)
  └─ Transaction: Salary ₹50,000 (no person - general income)
```

**Benefits:**
- ✅ Track person-wise balances (who owes you, who you owe)
- ✅ Loan management per person
- ✅ Person-wise ledger reports
- ✅ Multi-user system (each user has their own people)

**Drawbacks:**
- ❌ More complex schema
- ❌ Extra table to maintain
- ❌ Might be overkill for simple personal use

---

## Alternative: Simplified Design

### Option 1: Remove People Table

Make transactions simpler - just track income/expense without person relationships:

```ruby
# Transaction model (simplified)
class Transaction < ApplicationRecord
  belongs_to :user
  # No person_id - just general transactions
end
```

**Pros:**
- ✅ Simpler schema
- ✅ Easier to understand
- ✅ Good for basic personal ledger

**Cons:**
- ❌ Can't track person-wise balances
- ❌ No loan management
- ❌ No person-wise reports

---

### Option 2: Use Users for Everything

Make people also be users (but with limited access):

```ruby
# All people are users, but with role='contact'
# They can't log in, but exist in users table
```

**Pros:**
- ✅ Single table
- ✅ Can potentially give people access later

**Cons:**
- ❌ Mixes authentication with business logic
- ❌ Confusing (users who can't log in?)
- ❌ Not clean separation of concerns

---

## Recommendation

### Keep Current Design If:
- ✅ You need person-wise tracking
- ✅ You need loan management
- ✅ Multiple users will use the system
- ✅ You want detailed person reports

### Simplify If:
- ✅ Personal use only
- ✅ Just tracking income/expense
- ✅ Don't need person relationships
- ✅ Want simpler codebase

---

## Migration Path

If you want to simplify, we can:

1. **Remove `people` table**
2. **Remove `person_id` from transactions**
3. **Update all controllers/views**
4. **Remove person-related features**

Would you like me to:
- **A)** Keep current design (explain benefits)
- **B)** Simplify by removing people table
- **C)** Create a hybrid (optional people)

Let me know your preference!

