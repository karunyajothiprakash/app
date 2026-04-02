import os
from pymongo import MongoClient
from dotenv import load_dotenv
from werkzeug.security import generate_password_hash

load_dotenv()
uri = os.getenv("MONGO_URI")
client = MongoClient(uri)
db = client["shastikaDB"]

print("Updating password...")
new_hash = generate_password_hash("shastika")
result = db["mobile_users"].update_one(
    {"email": "sreenethra681@gmail.com"},
    {"$set": {"password": new_hash}}
)

print(f"Matched: {result.matched_count}, Modified: {result.modified_count}")
