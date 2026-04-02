import os
from pymongo import MongoClient
from dotenv import load_dotenv

load_dotenv()
uri = os.getenv("MONGO_URI", "mongodb://localhost:27017/shastikaDB")
client = MongoClient(uri)
db = client["shastikaDB"]

print("--- USERS ---")
users = db["mobile_users"].find()
for u in users:
    print(u.get("email"), u.get("password"))

print("--- Querying sreenethra681@gmail.com ---")
u = db["mobile_users"].find_one({"email": "sreenethra681@gmail.com"})
print(u)
