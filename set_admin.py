import os
from pymongo import MongoClient
from werkzeug.security import generate_password_hash
from dotenv import load_dotenv

load_dotenv()
MONGO_URI = os.getenv("MONGO_URI", "mongodb://localhost:27017/shastikaDB")

try:
    client = MongoClient(MONGO_URI)
    db = client["shastikaDB"]
    hashed_pw = generate_password_hash("shastika")
    result = db["mobile_users"].update_one(
        {"email": "shastikaglobalimpexpvtltd@gmail.com"},
        {"$set": {"role": "admin", "password": hashed_pw, "name": "Admin"}},
        upsert=True
    )
    print("Modified or Upserted. Acknowledged:", result.acknowledged)
except Exception as e:
    print("Error:", e)
