CREATE TABLE restaurants (
    restaurant_id SERIAL PRIMARY KEY,
    name          VARCHAR(255) NOT NULL,
    cuisine       VARCHAR(100) NOT NULL,
    rating        NUMERIC(2,1),
    city          VARCHAR(100) NOT NULL
);

CREATE TABLE couriers (
    courier_id SERIAL PRIMARY KEY,
    name       VARCHAR(255) NOT NULL,
    vehicle    VARCHAR(50)  NOT NULL,
    city       VARCHAR(100) NOT NULL
);

CREATE TABLE orders (
    order_id          SERIAL PRIMARY KEY,
    restaurant_id     INTEGER REFERENCES restaurants(restaurant_id),
    courier_id        INTEGER REFERENCES couriers(courier_id),
    order_date        TIMESTAMP NOT NULL,
    delivery_time_min INTEGER NOT NULL,
    total_amount      NUMERIC(10,2) NOT NULL,
    status            VARCHAR(50) NOT NULL,
    city              VARCHAR(100) NOT NULL
);