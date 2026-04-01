from flask import Flask, request, jsonify
from flask_cors import CORS
from pymongo import MongoClient
from werkzeug.security import generate_password_hash, check_password_hash
import jwt
import datetime
import os
from dotenv import load_dotenv

# Load environment variables from .env file
load_dotenv()

app = Flask(__name__)
CORS(app) # Allow app requests

app.secret_key = os.getenv("JWT_SECRET", "SHASTIKA_MOBILE_APP_SECRET")

# ============================================================
# 🛑 PASTE YOUR NEW MONGODB LINK BETWEEN THE QUOTES BELOW 🛑
# ============================================================
MONGO_URI = os.getenv("MONGO_URI", "mongodb://localhost:27017/shastikaDB")


# Connect to MongoDB
try:
    client = MongoClient(MONGO_URI, serverSelectionTimeoutMS=5000)
    db = client["shastikaDB"]
    mobile_users_collection = db["mobile_users"]
    mobile_products_collection = db["mobile_products"]
    mobile_orders_collection = db["mobile_orders"]
    
    # Check connection
    client.server_info()
    print("[SUCCESS] Connected to MongoDB Atlas successfully!")
except Exception as e:
    print("[ERROR] Failed to connect to MongoDB! Please update your MONGO_URI string.")
    print("Error details:", e)


# ==============================
# MOBILE APP APIs
# ==============================

@app.route("/", methods=["GET"])
def home():
    return jsonify({"success": True, "message": "Shastika Backend Server is Running!"}), 200

def token_required(f):
    from functools import wraps
    @wraps(f)
    def decorated(*args, **kwargs):
        if request.method == "OPTIONS":
            return jsonify({}), 200
            
        token = None
        if "Authorization" in request.headers:
            auth_header = request.headers["Authorization"]
            if auth_header.startswith("Bearer "):
                token = auth_header.split(" ")[1]
        
        if not token:
            return jsonify({"success": False, "message": "Token is missing"}), 401
            
        try:
            data = jwt.decode(token, app.secret_key, algorithms=["HS256"])
            current_user = mobile_users_collection.find_one({"email": data["email"]})
            if not current_user:
                return jsonify({"success": False, "message": "Invalid user"}), 401
        except Exception as e:
            return jsonify({"success": False, "message": "Token is invalid"}), 401
            
        return f(current_user, *args, **kwargs)
    return decorated

@app.route("/register", methods=["POST", "OPTIONS"])
def mobile_register():
    if request.method == "OPTIONS": return jsonify({}), 200
        
    data = request.json
    if not data or not data.get("email") or not data.get("password"):
        return jsonify({"success": False, "message": "Missing email or password"}), 400
    
    if mobile_users_collection.find_one({"email": data["email"]}):
        return jsonify({"success": False, "message": "User already exists"}), 400
    
    hashed_pw = generate_password_hash(data["password"])
    new_user = {
        "name": data.get("name", ""),
        "email": data["email"],
        "password": hashed_pw,
        "phone": data.get("phone", ""),
        "role": data.get("role", "buyer"),
        "created_at": datetime.datetime.utcnow()
    }
    mobile_users_collection.insert_one(new_user)
    return jsonify({"success": True, "data": {"message": "User registered successfully"}}), 201

@app.route("/login", methods=["POST", "OPTIONS"])
def mobile_login():
    if request.method == "OPTIONS": return jsonify({}), 200
        
    data = request.json
    if not data or not data.get("email") or not data.get("password"):
        return jsonify({"success": False, "message": "Missing credentials"}), 400
    
    user = mobile_users_collection.find_one({"email": data["email"]})
    if not user or not check_password_hash(user["password"], data["password"]):
        return jsonify({"success": False, "message": "Invalid email or password"}), 401
    
    token = jwt.encode({
        "email": user["email"],
        "exp": datetime.datetime.utcnow() + datetime.timedelta(days=7)
    }, app.secret_key, algorithm="HS256")
    
    return jsonify({
        "success": True,
        "token": token,
        "data": {
            "user": {
                "name": user.get("name"),
                "email": user["email"],
                "role": user.get("role")
            }
        }
    }), 200

@app.route("/auth/oauth", methods=["POST", "OPTIONS"])
def mobile_oauth_login():
    if request.method == "OPTIONS": return jsonify({}), 200
        
    data = request.json
    id_token = data.get("id_token")
    if not id_token:
         return jsonify({"success": False, "message": "Missing id_token"}), 400

    try:
        # 🛑 WARNING: signature verification is disabled here because we don't know the specific JWKS URL. 
        # In production, YOU MUST enable this using PyJWT's JWKClient!
        decoded = jwt.decode(id_token, options={"verify_signature": False})
        
        email = decoded.get("email")
        if not email:
            return jsonify({"success": False, "message": "OAuth token missing email claim"}), 400
            
        name = decoded.get("name") or decoded.get("preferred_username") or email.split('@')[0]
        
        # Check if user exists
        user = mobile_users_collection.find_one({"email": email})
        if not user:
            import random
            import string
            
            requested_role = data.get("role")
            final_role = requested_role if requested_role in ["buyer", "seller"] else "buyer"

            # Generate a random dummy password since they use OAuth
            dummy_password = ''.join(random.choices(string.ascii_letters + string.digits, k=16))
            hashed_pw = generate_password_hash(dummy_password)
            
            user_doc = {
                "name": name,
                "email": email,
                "password": hashed_pw,
                "phone": "",
                "role": final_role,
                "oauth_provider": "oauth",
                "created_at": datetime.datetime.utcnow()
            }
            mobile_users_collection.insert_one(user_doc)
            user = user_doc
            
        # Issue local JWT
        token = jwt.encode({
            "email": email,
            "exp": datetime.datetime.utcnow() + datetime.timedelta(days=7)
        }, app.secret_key, algorithm="HS256")
        
        return jsonify({
            "success": True,
            "token": token,
            "data": {
                "user": {
                    "name": user.get("name"),
                    "email": email,
                    "role": user.get("role", "buyer")
                }
            }
        }), 200

    except Exception as e:
        return jsonify({"success": False, "message": f"Invalid OAuth token: {str(e)}"}), 401

@app.route("/products", methods=["GET", "OPTIONS"])
def mobile_get_products():
    if request.method == "OPTIONS": return jsonify({}), 200
    products = list(mobile_products_collection.find({}, {"_id": 0}))
    return jsonify({"success": True, "data": products}), 200

@app.route("/products/<product_id>", methods=["GET", "OPTIONS"])
def mobile_get_product(product_id):
    if request.method == "OPTIONS": return jsonify({}), 200
    product = mobile_products_collection.find_one({"id": product_id}, {"_id": 0})
    if product:
        return jsonify({"success": True, "data": product}), 200
    return jsonify({"success": False, "message": "Product not found"}), 404

@app.route("/orders", methods=["POST", "OPTIONS"])
@token_required
def mobile_place_order(current_user):
    if request.method == "OPTIONS": return jsonify({}), 200
    data = request.json
    
    import random
    order_id = f"ORD-{random.randint(10000, 99999)}"
    
    order = {
        "order_id": order_id,
        "user_email": current_user["email"],
        "items": data.get("items", []), # Supports multi-item cart arrays!
        "delivery_address": data.get("delivery_address", ""),
        "requirements": data.get("requirements", ""),
        "delivery_date": data.get("delivery_date", ""),
        "status": "Processing",
        "created_at": datetime.datetime.utcnow().strftime('%Y-%m-%d %H:%M:%S')
    }
    
    mobile_orders_collection.insert_one(order)
    return jsonify({
        "success": True, 
        "data": {"message": "Order placed successfully!", "order_id": order_id}
    }), 201

@app.route("/orders/my", methods=["GET", "OPTIONS"])
@token_required
def mobile_get_my_orders(current_user):
    if request.method == "OPTIONS": return jsonify({}), 200
    orders = list(mobile_orders_collection.find(
        {"user_email": current_user["email"]}, 
        {"_id": 0}
    ).sort("created_at", -1))
    
    return jsonify({"success": True, "data": orders}), 200

@app.route("/profile", methods=["GET", "OPTIONS"])
@token_required
def mobile_get_profile(current_user):
    if request.method == "OPTIONS": return jsonify({}), 200
    user_data = {
        "name": current_user.get("name"),
        "email": current_user["email"],
        "phone": current_user.get("phone"),
        "role": current_user.get("role")
    }
    return jsonify({"success": True, "data": user_data}), 200

@app.route("/verify/status", methods=["GET", "OPTIONS"])
@token_required
def mobile_verify_status(current_user):
    if request.method == "OPTIONS": return jsonify({}), 200
    return jsonify({"success": True, "data": {"status": "Verified"}}), 200

# ==============================
# ADMIN APIs
# ==============================

@app.route("/admin/orders", methods=["GET", "OPTIONS"])
@token_required
def admin_get_orders(current_user):
    if request.method == "OPTIONS": return jsonify({}), 200
    
    # Check if user is admin
    if current_user.get("role") != "admin":
        return jsonify({"success": False, "message": "Unauthorized access. Admin role required."}), 403
        
    orders = list(mobile_orders_collection.find({}, {"_id": 0}).sort("created_at", -1))
    return jsonify({"success": True, "data": orders}), 200

@app.route("/admin/orders/<order_id>/status", methods=["PUT", "OPTIONS"])
@token_required
def admin_update_order_status(current_user, order_id):
    if request.method == "OPTIONS": return jsonify({}), 200
    
    # Check if user is admin
    if current_user.get("role") != "admin":
        return jsonify({"success": False, "message": "Unauthorized access. Admin role required."}), 403
        
    data = request.json
    new_status = data.get("status")
    
    if not new_status:
        return jsonify({"success": False, "message": "New status is required."}), 400
        
    result = mobile_orders_collection.update_one(
        {"order_id": order_id},
        {"$set": {"status": new_status}}
    )
    
    
    if result.modified_count > 0:
        return jsonify({"success": True, "message": f"Order status updated to {new_status}."}), 200
    else:
        # Order exists but status was already exactly this, or doesn't exist
        return jsonify({"success": False, "message": "Order not found or status is already up to date."}), 404

@app.route("/admin/products/<product_id>/price", methods=["PUT", "OPTIONS"])
@token_required
def admin_update_product_price(current_user, product_id):
    if request.method == "OPTIONS": return jsonify({}), 200
    
    # Check if user is admin
    if current_user.get("role") != "admin":
        return jsonify({"success": False, "message": "Unauthorized access. Admin role required."}), 403
        
    data = request.json
    new_price = data.get("price")
    
    if new_price is None:
        return jsonify({"success": False, "message": "New price is required."}), 400
        
    try:
        new_price = float(new_price)
    except ValueError:
        return jsonify({"success": False, "message": "Price must be a valid number."}), 400

    result = mobile_products_collection.update_one(
        {"id": product_id},
        {"$set": {"price": new_price}}
    )
    
    if result.modified_count > 0:
        return jsonify({"success": True, "message": "Price updated successfully."}), 200
    elif result.matched_count > 0:
        return jsonify({"success": False, "message": "Price is already set to this value."}), 400
    else:
        return jsonify({"success": False, "message": "Product not found."}), 404

# ==============================
# RUN SERVER
# ==============================

if __name__ == "__main__":
    app.run(debug=True, host="0.0.0.0", port=5000)
