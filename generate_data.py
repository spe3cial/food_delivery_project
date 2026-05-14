import random
from datetime import datetime, timedelta
from faker import Faker
from sqlalchemy import create_engine, text

fake = Faker('ru_RU')
random.seed(42)

# Подключение к БД — пароль 1234 уже стоит
db_url = 'postgresql+psycopg2://postgres:Rmaa13261102@localhost:1102/food_delivery'
engine = create_engine(db_url)

# Рестораны (20 штук)
cuisines = ['Пицца', 'Суши', 'Бургеры', 'Шаурма', 'Паста', 'Рамен', 'Салаты', 'Десерты']
cities = ['Алматы', 'Астана', 'Шымкент']
vehicles = ['Велосипед', 'Мотоцикл', 'Авто']
statuses = ['доставлен', 'доставлен', 'доставлен', 'отменён', 'в пути']

restaurants = []
for i in range(20):
    restaurants.append({
        'name': fake.company().replace('"', ''),
        'cuisine': random.choice(cuisines),
        'rating': round(random.uniform(3.5, 5.0), 1),
        'city': random.choice(cities)
    })

# Курьеры (30 штук)
couriers = []
for i in range(30):
    couriers.append({
        'name': fake.name(),
        'vehicle': random.choice(vehicles),
        'city': random.choice(cities)
    })

# Вставка ресторанов и курьеров
with engine.begin() as conn:
    for r in restaurants:
        conn.execute(text(
            "INSERT INTO restaurants (name, cuisine, rating, city) VALUES (:name, :cuisine, :rating, :city)"
        ), r)
    for c in couriers:
        conn.execute(text(
            "INSERT INTO couriers (name, vehicle, city) VALUES (:name, :vehicle, :city)"
        ), c)
    print("Рестораны и курьеры добавлены.")

# Заказы (1000 штук)
start = datetime(2023, 1, 1)
orders = []
for i in range(1000):
    orders.append({
        'restaurant_id': random.randint(1, 20),
        'courier_id': random.randint(1, 30),
        'order_date': start + timedelta(
            days=random.randint(0, 455),
            hours=random.randint(0, 23),
            minutes=random.randint(0, 59)
        ),
        'delivery_time_min': random.randint(15, 90),
        'total_amount': round(random.uniform(2000, 25000), 2),
        'status': random.choice(statuses),
        'city': random.choice(cities)
    })

with engine.begin() as conn:
    for o in orders:
        conn.execute(text("""
            INSERT INTO orders (restaurant_id, courier_id, order_date, delivery_time_min, total_amount, status, city)
            VALUES (:restaurant_id, :courier_id, :order_date, :delivery_time_min, :total_amount, :status, :city)
        """), o)
    print("1000 заказов добавлены.")

print("\nБаза данных успешно заполнена!")