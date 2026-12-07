from fastapi import FastAPI, Depends
from sqlalchemy.orm import Session
from sqlalchemy import text
from database import get_db
from app.auth.routes import router as auth_router

app = FastAPI(
    title="DAGENT",
    description="AI-Powered Emergency Delivery Transfer and Management System",
    version="0.1.0",
)


@app.get("/")
def root():
    return {"message": "DAGENT backend is running!"}


@app.get("/health")
def health_check():
    return {"status": "healthy"}


@app.get("/health/database")
def database_health(db: Session = Depends(get_db)):
    try:
        db.execute(text("SELECT 1"))
        return {
            "database": "connected",
            "status": "healthy"
        }
    except Exception as e:
        return {
            "database": "disconnected",
            "error": str(e)
        }
app.include_router(auth_router)
print("DAGENT backend is running!")