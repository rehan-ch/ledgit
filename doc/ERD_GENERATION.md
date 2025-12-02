# ERD Diagram Generation

## Prerequisites

To generate the ERD diagram, you need:

1. **PostgreSQL running** with database created
2. **GraphViz installed** (`sudo apt-get install graphviz` or `brew install graphviz`)
3. **Database migrations run** (`rails db:migrate`)

## Generate ERD

### Option 1: Using Rake Task

```bash
# Generate PDF
rails erd:generate

# Generate PNG
rails erd:png
```

### Option 2: Using Bundle Exec

```bash
# Generate PDF
bundle exec erd --filetype=pdf --filename=doc/ERD --title="Ledgit Database ERD"

# Generate PNG
bundle exec erd --filetype=png --filename=doc/ERD --title="Ledgit Database ERD"
```

## Database Setup

If you haven't set up the database yet:

```bash
# Set database credentials (if needed)
export DATABASE_USERNAME=postgres
export DATABASE_PASSWORD=your_password

# Create and migrate database
rails db:create db:migrate
```

## Output

The ERD diagram will be generated in the `doc/` directory:
- `doc/ERD.pdf` (PDF format)
- `doc/ERD.png` (PNG format)

## Manual ERD

If you cannot connect to the database, refer to the ERD diagram in [DEVELOPMENT.md](../DEVELOPMENT.md#database-schema--erd) which includes a Mermaid diagram that can be rendered in Markdown viewers.

