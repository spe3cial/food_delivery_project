import pandas as pd
import matplotlib.pyplot as plt
from sqlalchemy import create_engine

# Подключение к БД
db_url = 'postgresql+psycopg2://postgres:Rmaa13261102@localhost:1102/food_delivery'
engine = create_engine(db_url)

# Выгрузка данных
query = """
SELECT order_date, total_amount
FROM orders
WHERE status = 'доставлен'
ORDER BY order_date ASC;
"""

df = pd.read_sql(query, engine)
df['order_date'] = pd.to_datetime(df['order_date'])
df.set_index(keys='order_date', inplace=True)

# Метрика 1: Дневная выручка
daily_sales = df['total_amount'].resample('D').sum().fillna(0)
print("--- 1. Дневная выручка (последние 5 дней) ---")
print(daily_sales.tail(5))

# Метрика 2: Накопительный итог
cumulative_sales = daily_sales.cumsum()
print("\n--- 2. Накопительная выручка (последние 5 дней) ---")
print(cumulative_sales.tail(5))

# Метрика 3: Скользящее среднее за 7 дней
rolling_avg_7d = daily_sales.rolling(window=7).mean().fillna(0)
print("\n--- 3. Скользящее среднее за 7 дней (последние 5 дней) ---")
print(rolling_avg_7d.tail(5))

# Итоговая таблица
analytics_df = pd.DataFrame({
    'Дневная выручка': daily_sales,
    'Накопительный итог': cumulative_sales,
    'Тренд (7 дней)': rolling_avg_7d
})
print("\n--- ИТОГОВАЯ ТАБЛИЦА (последние 10 дней) ---")
print(analytics_df.tail(10))

# ============================================================
# Графики
# ============================================================
plt.rcParams['font.family'] = 'DejaVu Sans'
fig, axes = plt.subplots(2, 1, figsize=(14, 10))
fig.suptitle('Dashboard: Аналитика доставки еды', fontsize=16, fontweight='bold')

# График 1: Дневная выручка + скользящее среднее
axes[0].bar(
    daily_sales.index,
    daily_sales.values,
    label='Дневная выручка',
    color='skyblue',
    width=1.0
)
axes[0].plot(
    rolling_avg_7d.index,
    rolling_avg_7d.values,
    linewidth=3,
    color='orange',
    label='Скользящее среднее (7 дней)'
)
axes[0].set_title('Дневная выручка и тренд продаж')
axes[0].set_ylabel('Выручка (тг.)')
axes[0].legend()
axes[0].grid(True, linestyle='--', alpha=0.7)

# График 2: Накопительный итог с заливкой
axes[1].plot(
    cumulative_sales.index,
    cumulative_sales.values,
    linewidth=2,
    color='green',
    label='Накопительный итог'
)
axes[1].fill_between(
    cumulative_sales.index,
    cumulative_sales.values,
    color='green',
    alpha=0.2
)
axes[1].set_title('Накопительная выручка (динамика роста)')
axes[1].set_xlabel('Дата')
axes[1].set_ylabel('Суммарная выручка (тг.)')
axes[1].legend()
axes[1].grid(True, linestyle='--', alpha=0.7)

plt.tight_layout()
plt.savefig('dashboard.png', dpi=150, bbox_inches='tight')
print("\nГрафик сохранён: dashboard.png")
plt.show()