# Understory — Plant Shop (React + FastAPI + MySQL, Windows, no Docker)

- **Frontend:** React (Vite) — `frontend/`
- **Backend:** Python FastAPI — `backend/`
- **Database:** MySQL running natively on your PC — `backend/schema.sql`

## Prerequisites (install these first)

1. **Python 3.10+** — https://www.python.org/downloads/
   During install, check **"Add Python to PATH"**.
2. **Node.js 18+** — https://nodejs.org (LTS version)
3. **MySQL Community Server** — https://dev.mysql.com/downloads/installer/
   Use "MySQL Installer for Windows". During setup:
   - Choose "Developer Default" (or just "Server only")
   - Set a **root password** — remember it, you'll need it below
   - Leave the port as the default `3306`
   - At the end, MySQL runs as a Windows service automatically (starts on boot)

Verify each install by opening **Command Prompt** (or PowerShell) and running:
```
python --version
node --version
mysql --version
```
If `mysql` isn't recognized, add `C:\Program Files\MySQL\MySQL Server 8.0\bin` to your PATH (adjust version number as needed), then reopen the terminal.

## 1. Create the database

Open Command Prompt and run:
```
mysql -u root -p
```
Enter your root password when prompted. Then, inside the MySQL prompt, exit and instead load the schema file directly (easier):
```
exit
```
```
mysql -u root -p < backend\schema.sql
```
Run this from the project's root folder (where you can see the `backend` folder). This creates the `plantshop` database, tables, and sample plant data.

## 2. Set up the backend (FastAPI)

Open Command Prompt in the `backend` folder:
```
cd backend
```

Create and activate a virtual environment:
```
python -m venv venv
venv\Scripts\activate
```
(You should see `(venv)` appear in your prompt.)

Install dependencies:
```
pip install -r requirements.txt
```

Set up your environment file:
```
copy .env.example .env
```
Open `.env` in Notepad and replace `yourpassword` with your actual MySQL root password:
```
DATABASE_URL=mysql+pymysql://root:YOUR_ACTUAL_PASSWORD@localhost:3306/plantshop
```

Start the backend server:
```
uvicorn app.main:app --reload --port 8000
```
You should see `Uvicorn running on http://127.0.0.1:8000`. Leave this terminal open.

Visit **http://localhost:8000/docs** to see the interactive API docs (Swagger UI) — a good way to confirm the backend is working.

## 3. Set up the frontend (React)

Open a **new** Command Prompt window (keep the backend one running) in the project folder:
```
cd frontend
npm install
npm run dev
```
You should see something like `Local: http://localhost:5173/`. Leave this terminal open too.

## 4. Open the site

Visit **http://localhost:5173** in your browser. The React app calls the FastAPI backend at `http://localhost:8000/api/*`.

Add plants to your cart, adjust quantities, and check out — orders are saved in your local MySQL database.

## Troubleshooting

- **"Access denied for user 'root'"** — your password in `.env` doesn't match MySQL. Double check it (no quotes needed around the password in the `.env` file).
- **"Can't connect to MySQL server"** — MySQL service isn't running. Open "Services" (search in Start menu) and check that "MySQL80" (or similar) is running; right-click → Start if not.
- **CORS errors in the browser console** — make sure the backend is running on port 8000 and frontend on 5173; the backend's `.env` has `FRONTEND_ORIGIN=http://localhost:5173` by default.
- **Port already in use** — something else is using 8000 or 5173. Stop it, or change the port (`uvicorn app.main:app --reload --port 8001` and update `API_BASE` in `frontend/src/api.js` to match).

## Resetting the database

To wipe and reload sample data:
```
mysql -u root -p -e "DROP DATABASE plantshop;"
mysql -u root -p < backend\schema.sql
```

## API reference

| Method | Route | Purpose |
|---|---|---|
| GET | `/api/products` | list all products |
| GET | `/api/cart` | get current session's cart |
| POST | `/api/cart/items` | add item `{ productId, quantity }` |
| PATCH | `/api/cart/items/{id}` | set quantity `{ quantity }` |
| DELETE | `/api/cart/items/{id}` | remove item |
| POST | `/api/checkout` | convert cart into an order |
| GET | `/api/orders/{id}` | view a placed order |

Sessions are tracked via an httpOnly cookie — no login required.

## Project structure

```
plant-shop-2/
  backend/
    schema.sql              # run once to set up MySQL
    requirements.txt
    .env.example
    app/
      main.py                # FastAPI app entry point
      database.py            # SQLAlchemy engine/session
      models.py               # ORM models
      schemas.py               # Pydantic request/response models
      session.py                # cookie-based session/cart helper
      routes/
        products.py
        cart.py
        orders.py
  frontend/
    package.json
    vite.config.js
    index.html
    src/
      main.jsx
      App.jsx
      api.js                  # fetch wrapper for the backend
      index.css
```

## Next steps

- Add real payments (Stripe Checkout) inside `backend/app/routes/orders.py`
- Add user accounts/auth instead of anonymous session carts
- Add an admin page to manage inventory
