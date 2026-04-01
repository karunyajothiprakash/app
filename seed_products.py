import os
from pymongo import MongoClient
from dotenv import load_dotenv

load_dotenv()
MONGO_URI = os.getenv("MONGO_URI", "mongodb://localhost:27017/shastikaDB")

client = MongoClient(MONGO_URI)
db = client["shastikaDB"]

products = [
    { "id": "p1", "category": "Coconuts", "name": "Tender Coconut", "description": "Refreshing tender coconut full of natural electrolytes.", "image": "assets/images/tendercoconut-pd.webp", "packs": ["25 Pieces Bag", "50 Pieces Box"], "price": 10.0 },
    { "id": "p2", "category": "Coconuts", "name": "Green Coconut", "description": "Fresh, naturally sweet green coconuts straight from the farm.", "image": "assets/images/greencoconut-pd.webp", "packs": ["25 Pieces Bag", "50 Pieces Bag"], "price": 10.0 },
    { "id": "p3", "category": "Coconuts", "name": "Husked Coconut", "description": "Fully mature husked brown coconuts with high oil content.", "image": "assets/images/husked-pd.webp", "packs": ["25 Nuts Bag", "50 Nuts Bag"], "price": 10.0 },
    { "id": "p4", "category": "Coconuts", "name": "Semi-Husked Coconut", "description": "High-quality semi-husked coconuts perfect for culinary and religious use.", "image": "assets/images/semihusked-pd.webp", "packs": ["25 Nuts Bag", "50 Nuts Bag"], "price": 10.0 },
    { "id": "p5", "category": "Coconuts", "name": "Dehusked Coconut", "description": "Clean, dehusked coconuts ready for immediate processing.", "image": "assets/images/dehusked-pd.webp", "packs": ["25 Nuts Bag", "50 Nuts Bag"], "price": 10.0 },
    { "id": "p6", "category": "Coconuts", "name": "Fresh Organic Coconut", "description": "Premium organic coconuts grown without synthetic fertilizers.", "image": "assets/images/freshorganic-pd.webp", "packs": ["20 Nuts Box", "40 Nuts Box"], "price": 10.0 },
    { "id": "p7", "category": "Tomatoes", "name": "Fresh Tomatoes", "description": "Organic, farm-fresh juicy red tomatoes for bulk export.", "image": "assets/images/tomato-pd.webp", "packs": ["10 kg Box", "25 kg Box"], "price": 10.0 },
    { "id": "p8", "category": "Pumpkins", "name": "Yellow Pumpkin", "description": "Sweet, vitamin-rich yellow pumpkins ideal for soups and purees.", "image": "assets/images/pumpkin-pd.webp", "packs": ["10 kg Bag", "25 kg Bag"], "price": 10.0 },
    { "id": "p9", "category": "Pumpkins", "name": "White Pumpkin", "description": "Hydrating, nutrient-dense white pumpkins perfect for fresh juices.", "image": "assets/images/whitepumpkin-pd.webp", "packs": ["10 kg Bag", "25 kg Bag"], "price": 10.0 },
    { "id": "p10", "category": "Watermelons", "name": "Watermelon", "description": "Refreshing, sweet, naturally grown watermelons.", "image": "assets/images/watermelon-pd.webp", "packs": ["10 kg Carton", "20 kg Carton"], "price": 10.0 },
    { "id": "p11", "category": "Watermelons", "name": "Black Diamond Watermelon", "description": "Premium sweet black diamond watermelons.", "image": "assets/images/blackwatermelon-pd.webp", "packs": ["10 kg Carton", "20 kg Carton"], "price": 10.0 },
]

# Wipe existing mock products (if any) and insert all
db["mobile_products"].delete_many({})
db["mobile_products"].insert_many(products)
print("Seeding complete. Products injected into MongoDB.")
