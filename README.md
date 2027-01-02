# RP Nutrition: Backend

Flask REST API for a nutrition e-commerce app, with PostgreSQL and JWT authentication.

**Stack:** Python 3.12, Flask, SQLAlchemy, Flask-JWT-Extended, PostgreSQL, Gunicorn, Docker

## API

| Method | Route | Purpose |
|---|---|---|
| GET | `/` | Health message |
| GET | `/api/products` | List products |
| GET | `/api/products/<id>` | One product |
| POST | `/api/orders` | Create an order |
| GET | `/api/orders/<id>` | One order |
| POST | `/api/auth/signup` | Register |
| POST | `/api/auth/login` | Log in |
| GET | `/api/auth/me` | Current user |

## Run locally

You need a running PostgreSQL database.

```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
export DATABASE_URL="postgresql://user:password@localhost:5432/rp_nutrition"
export JWT_SECRET_KEY="change-this-local-value"
python create_tables.py
python seed_products.py
python app.py
```

Run `seed_products.py` only once.

## CI/CD

A push to `main` runs this GitHub Actions pipeline:

```mermaid
flowchart LR
    A[Syntax check] --> B[Docker build] --> C[Push to ECR] --> D[Scan gate] --> E[Deploy to ECS]
```

- AWS login uses OIDC, so no AWS keys are stored in GitHub
- The deploy step needs the AWS infrastructure to be running

## Related repositories

- [Infrastructure (Terraform)](https://github.com/pratikghag9-sketch/RP-nutrition-cloudship)
- [Frontend](https://github.com/pratikghag9-sketch/rp-nutrition-frontend)
