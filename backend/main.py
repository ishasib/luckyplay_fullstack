from fastapi import FastAPI, Depends, HTTPException
from sqlalchemy import create_engine, Column, Integer, String, ForeignKey
from sqlalchemy.orm import sessionmaker, declarative_base, Session, relationship
from pydantic import BaseModel
import jwt
from passlib.context import CryptContext
import random

# ========================
# APP
# ========================
app = FastAPI()

# ========================
# DATABASE
# ========================
DATABASE_URL = "sqlite:///./test.db"

engine = create_engine(DATABASE_URL, connect_args={"check_same_thread": False})
SessionLocal = sessionmaker(bind=engine)
Base = declarative_base()

# ========================
# MODELS
# ========================
class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True)
    username = Column(String, unique=True)
    password = Column(String)

    wallet = relationship("Wallet", back_populates="user", uselist=False)


class Wallet(Base):
    __tablename__ = "wallets"

    id = Column(Integer, primary_key=True)
    coins = Column(Integer, default=1000)

    user_id = Column(Integer, ForeignKey("users.id"))
    user = relationship("User", back_populates="wallet")


Base.metadata.create_all(bind=engine)

# ========================
# SCHEMAS
# ========================
class UserCreate(BaseModel):
    username: str
    password: str

class TokenResponse(BaseModel):
    access_token: str

class CoinFlipSchema(BaseModel):
    bet: int
    choice: str

class NumberSchema(BaseModel):
    bet: int
    number: int

class BetSchema(BaseModel):
    bet: int

# ========================
# SECURITY
# ========================
SECRET_KEY = "MYSECRET"
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

def hash_password(password: str):
    return pwd_context.hash(password)

def verify_password(plain, hashed):
    return pwd_context.verify(plain, hashed)

def create_token(username: str):
    return jwt.encode({"username": username}, SECRET_KEY, algorithm="HS256")

def get_username_from_token(token: str):
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=["HS256"])
        return payload.get("username")
    except:
        raise HTTPException(status_code=401, detail="Invalid token")

# ========================
# DB DEP
# ========================
def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

# ========================
# REGISTER
# ========================
@app.post("/register")
def register(user: UserCreate, db: Session = Depends(get_db)):
    existing = db.query(User).filter(User.username == user.username).first()
    if existing:
        raise HTTPException(status_code=400, detail="User exists")

    new_user = User(
        username=user.username,
        password=hash_password(user.password)
    )

    db.add(new_user)
    db.commit()
    db.refresh(new_user)

    wallet = Wallet(user_id=new_user.id, coins=1000)
    db.add(wallet)
    db.commit()

    return {"message": "User created"}

# ========================
# LOGIN
# ========================
@app.post("/login", response_model=TokenResponse)
def login(user: UserCreate, db: Session = Depends(get_db)):
    db_user = db.query(User).filter(User.username == user.username).first()

    if not db_user:
        raise HTTPException(status_code=400, detail="Invalid user")

    if not verify_password(user.password, db_user.password):
        raise HTTPException(status_code=400, detail="Wrong password")

    token = create_token(db_user.username)

    return {"access_token": token}

# ========================
# WALLET
# ========================
@app.get("/wallet")
def get_wallet(token: str, db: Session = Depends(get_db)):
    username = get_username_from_token(token)

    user = db.query(User).filter(User.username == username).first()
    wallet = db.query(Wallet).filter(Wallet.user_id == user.id).first()

    return {"coins": wallet.coins}

# ========================
# GAME 1 — COIN FLIP
# ========================
@app.post("/game/coinflip")
def coinflip(data: CoinFlipSchema, token: str, db: Session = Depends(get_db)):
    username = get_username_from_token(token)

    user = db.query(User).filter(User.username == username).first()
    wallet = db.query(Wallet).filter(Wallet.user_id == user.id).first()

    if data.bet <= 0:
        raise HTTPException(status_code=400, detail="Bet must be > 0")

    if data.bet > wallet.coins:
        raise HTTPException(status_code=400, detail="Not enough coins")

    result = random.choice(["head", "tail"])

    if data.choice == result:
        wallet.coins += data.bet
        msg = f"WIN result={result}"
    else:
        wallet.coins -= data.bet
        msg = f"LOSE result={result}"

    db.commit()
    return {"message": msg, "coins": wallet.coins}

# ========================
# GAME 2 — NUMBER GAME
# ========================
@app.post("/game/number")
def number_game(data: NumberSchema, token: str, db: Session = Depends(get_db)):
    username = get_username_from_token(token)

    user = db.query(User).filter(User.username == username).first()
    wallet = db.query(Wallet).filter(Wallet.user_id == user.id).first()

    if data.bet <= 0:
        raise HTTPException(status_code=400, detail="Bet must be > 0")

    if data.bet > wallet.coins:
        raise HTTPException(status_code=400, detail="Not enough coins")

    result = random.randint(1, 5)

    if data.number == result:
        wallet.coins += data.bet * 3
        msg = f"WIN number={result}"
    else:
        wallet.coins -= data.bet
        msg = f"LOSE number={result}"

    db.commit()
    return {"message": msg, "coins": wallet.coins}

# ========================
# GAME 3 — SLOT MACHINE
# ========================
@app.post("/game/slot")
def slot_game(data: BetSchema, token: str, db: Session = Depends(get_db)):
    username = get_username_from_token(token)

    user = db.query(User).filter(User.username == username).first()
    wallet = db.query(Wallet).filter(Wallet.user_id == user.id).first()

    if data.bet <= 0:
        raise HTTPException(status_code=400, detail="Bet must be > 0")

    if data.bet > wallet.coins:
        raise HTTPException(status_code=400, detail="Not enough coins")

    reels = [random.randint(1,3), random.randint(1,3), random.randint(1,3)]

    if reels[0] == reels[1] == reels[2]:
        win = data.bet * 5
        wallet.coins += win
        msg = f"JACKPOT +{win}"
    else:
        wallet.coins -= data.bet
        msg = "Lose"

    db.commit()

    return {
        "reels": reels,
        "message": msg,
        "coins": wallet.coins
    }
