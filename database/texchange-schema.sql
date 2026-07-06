DROP TABLE IF EXISTS messages;
DROP TABLE IF EXISTS items;
DROP TABLE IF EXISTS category;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
  user_id serial PRIMARY KEY,
  first_name varchar(100),
  last_name varchar(1000),
  email varchar(100) UNIQUE NOT NULL,
  password varchar(100),
  graduation_date date,
  phone varchar(100),
  created_at timestamp,
  gender varchar(10)
);

CREATE TABLE category (
  category_id serial PRIMARY KEY,
  category_name varchar(100),
  category_description text
);

CREATE TABLE items (
  item_id serial PRIMARY KEY,
  user_id int,
  item_name varchar(100),
  category_id int,
  item_price varchar(100),
  is_for_donation bool,
  status varchar(100),
  condition varchar(20) DEFAULT 'secondhand',
  image_url text,
  description text,
  created_at timestamp,
  FOREIGN KEY (user_id) REFERENCES users(user_id),
  FOREIGN KEY (category_id) REFERENCES category(category_id)
);

CREATE TABLE messages (
  message_id serial PRIMARY KEY,
  sender_id int NOT NULL,
  receiver_id int NOT NULL,
  message_body text,
  sent_at timestamp NOT NULL DEFAULT now(),
  FOREIGN KEY (sender_id) REFERENCES users(user_id),
  FOREIGN KEY (receiver_id) REFERENCES users(user_id)
);

CREATE TABLE reviews (
  review_id serial PRIMARY KEY,
  item_id int NOT NULL,
  reviewer_id int NOT NULL,
  rating int NOT NULL CHECK (rating >= 1 AND rating <= 5),
  comment text,
  created_at timestamp DEFAULT now(),
  FOREIGN KEY (item_id) REFERENCES items(item_id) ON DELETE CASCADE,
  FOREIGN KEY (reviewer_id) REFERENCES users(user_id),
  UNIQUE(item_id, reviewer_id)
);



