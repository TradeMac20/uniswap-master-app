-- Sample data for UniSwap application
-- This file contains sample categories, users, and items for testing

-- Insert categories
INSERT INTO category (category_name, category_description) VALUES
('Electronics', 'Electronic devices and gadgets'),
('Furniture', 'Home and office furniture'),
('Books', 'Textbooks, novels, and educational materials'),
('Kitchenware', 'Kitchen utensils and appliances'),
('Stationery', 'Writing materials and office supplies'),
('Other', 'Miscellaneous items');

-- Insert sample users (needed for foreign key references)
INSERT INTO users (first_name, last_name, email, password, graduation_date, phone, gender, created_at) VALUES
('John', 'Doe', 'john.doe@university.edu', '$2b$10$hashedpassword1', '2025-06-15', '+233501234567', 'Male', NOW()),
('Jane', 'Smith', 'jane.smith@university.edu', '$2b$10$hashedpassword2', '2024-12-20', '+233507654321', 'Female', NOW()),
('Michael', 'Johnson', 'michael.j@university.edu', '$2b$10$hashedpassword3', '2025-05-10', '+233543219876', 'Male', NOW()),
('Sarah', 'Williams', 'sarah.w@university.edu', '$2b$10$hashedpassword4', '2024-11-30', '+233556789012', 'Female', NOW()),
('David', 'Brown', 'david.brown@university.edu', '$2b$10$hashedpassword5', '2025-04-25', '+233567890123', 'Male', NOW());

-- Insert Electronics items (4 items, mix of prices for hot deals)
INSERT INTO items (user_id, item_name, category_id, item_price, is_for_donation, status, condition, image_url, description, created_at) VALUES
(1, 'Wireless Bluetooth Headphones', 1, '85', false, 'available', 'new', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'High-quality wireless headphones with noise cancellation. Perfect for studying or listening to music.', NOW() - INTERVAL '2 days'),
(2, 'USB-C Power Bank 20000mAh', 1, '45', false, 'available', 'secondhand', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Fast-charging power bank with multiple USB ports. Great for long days on campus.', NOW() - INTERVAL '1 day'),
(3, 'Mini Bluetooth Speaker', 1, '120', false, 'available', 'new', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Portable speaker with excellent sound quality. Waterproof and durable.', NOW() - INTERVAL '3 hours'),
(4, 'Wireless Mouse and Keyboard Combo', 1, '75', false, 'available', 'secondhand', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Ergonomic wireless combo perfect for laptop users. Long battery life.', NOW() - INTERVAL '5 hours');

-- Insert Furniture items (4 items, mix of prices)
INSERT INTO items (user_id, item_name, category_id, item_price, is_for_donation, status, condition, image_url, description, created_at) VALUES
(2, 'Study Desk Chair', 2, '150', false, 'available', 'secondhand', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Comfortable ergonomic chair perfect for long study sessions. Adjustable height.', NOW() - INTERVAL '1 day'),
(3, 'Bookshelf - 4 Tier', 2, '200', false, 'available', 'new', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Wooden bookshelf with 4 tiers. Perfect for organizing textbooks and notes.', NOW() - INTERVAL '6 hours'),
(4, 'Floor Lamp with USB Port', 2, '95', false, 'available', 'new', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Modern floor lamp with built-in USB charging port. Energy efficient LED.', NOW() - INTERVAL '2 hours'),
(5, 'Room Divider Screen', 2, '180', false, 'available', 'secondhand', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Foldable room divider for shared living spaces. Easy to store and move.', NOW() - INTERVAL '4 hours');

-- Insert Books items (4 items, mostly low prices for hot deals)
INSERT INTO items (user_id, item_name, category_id, item_price, is_for_donation, status, condition, image_url, description, created_at) VALUES
(1, 'Calculus Textbook - 8th Edition', 3, '80', false, 'available', 'secondhand', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Comprehensive calculus textbook used in MATH 101. Like new condition.', NOW() - INTERVAL '3 days'),
(3, 'Introduction to Psychology', 3, '65', false, 'available', 'secondhand', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Psychology 101 textbook with highlighted notes. Great for studying.', NOW() - INTERVAL '1 day'),
(4, 'Organic Chemistry Study Guide', 3, '45', false, 'available', 'new', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Complete study guide with practice problems and solutions.', NOW() - INTERVAL '5 hours'),
(5, 'World History - Complete Set', 3, '120', false, 'available', 'secondhand', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', '3-volume world history set. Perfect for history majors.', NOW() - INTERVAL '8 hours');

-- Insert Kitchenware items (4 items, mix of prices)
INSERT INTO items (user_id, item_name, category_id, item_price, is_for_donation, status, condition, image_url, description, created_at) VALUES
(2, 'Electric Kettle 1.7L', 4, '70', false, 'available', 'new', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Fast-boiling electric kettle with auto shut-off. Perfect for hostel living.', NOW() - INTERVAL '2 days'),
(3, 'Non-stick Cookware Set', 4, '150', false, 'available', 'secondhand', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', '5-piece non-stick cookware set. Includes pots and frying pan.', NOW() - INTERVAL '6 hours'),
(4, 'Blender with Multiple Speeds', 4, '85', false, 'available', 'new', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Powerful blender perfect for smoothies and food prep.', NOW() - INTERVAL '3 hours'),
(5, 'Microwave Safe Food Containers', 4, '35', false, 'available', 'new', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Set of 5 microwave-safe containers with lids. Perfect for meal prep.', NOW() - INTERVAL '1 day');

-- Insert Stationery items (4 items, mostly low prices for hot deals)
INSERT INTO items (user_id, item_name, category_id, item_price, is_for_donation, status, condition, image_url, description, created_at) VALUES
(1, 'Scientific Calculator', 5, '60', false, 'available', 'secondhand', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Texas Instruments scientific calculator. Essential for math and science courses.', NOW() - INTERVAL '4 days'),
(2, 'Colorful Highlighters Set', 5, '15', false, 'available', 'new', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Set of 6 fluorescent highlighters. Perfect for textbook studying.', NOW() - INTERVAL '2 days'),
(3, 'A4 Notebook - 200 Pages', 5, '25', false, 'available', 'new', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'High-quality lined notebook. Perfect for lecture notes.', NOW() - INTERVAL '1 day'),
(4, 'Mechanical Pencils with Erasers', 5, '20', false, 'available', 'new', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Pack of 12 mechanical pencils with extra erasers. Long-lasting lead.', NOW() - INTERVAL '6 hours');

-- Insert Other category items (5 items for variety)
INSERT INTO items (user_id, item_name, category_id, item_price, is_for_donation, status, condition, image_url, description, created_at) VALUES
(1, 'Yoga Mat - Extra Thick', 6, '55', false, 'available', 'new', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Non-slip yoga mat perfect for exercise and meditation. Easy to clean.', NOW() - INTERVAL '3 days'),
(3, 'Portable Laundry Bag', 6, '30', false, 'available', 'new', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Foldable laundry bag with multiple compartments. Great for hostel living.', NOW() - INTERVAL '1 day'),
(4, 'Wall Art Canvas Print', 6, '75', false, 'available', 'secondhand', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Beautiful landscape canvas print. Perfect for dorm room decoration.', NOW() - INTERVAL '5 hours'),
(5, 'Resistance Bands Set', 6, '40', false, 'available', 'new', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Set of 5 resistance bands with different strengths. Great for home workouts.', NOW() - INTERVAL '2 hours'),
(2, 'Phone Stand and Holder', 6, '25', false, 'available', 'secondhand', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Adjustable phone stand for video calls and watching content.', NOW() - INTERVAL '4 hours');

-- Add some donation items (free items)
INSERT INTO items (user_id, item_name, category_id, item_price, is_for_donation, status, condition, image_url, description, created_at) VALUES
(3, 'Old Textbooks - Mixed Subjects', 3, '0', true, 'available', 'secondhand', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Collection of old textbooks from various subjects. Free to anyone who needs them.', NOW() - INTERVAL '1 week'),
(4, 'Plastic Storage Containers', 4, '0', true, 'available', 'secondhand', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Various sizes of plastic containers. Perfect for food storage.', NOW() - INTERVAL '3 days'),
(5, 'Used Notebooks - Partially Used', 5, '0', true, 'available', 'secondhand', 'https://drive.google.com/file/d/1WwUMEEIumP8fqUXZYMwWnS0mGLcl5dOT/view?usp=drive_link', 'Collection of partially used notebooks. Still plenty of pages left.', NOW() - INTERVAL '2 days');

-- Update some items to have different statuses for variety
UPDATE items SET status = 'sold' WHERE item_id IN (2, 7, 12);
UPDATE items SET status = 'pending' WHERE item_id IN (5, 15);

-- Insert sample reviews
INSERT INTO reviews (item_id, reviewer_id, rating, comment, created_at) VALUES
(1, 2, 5, 'Excellent headphones! Sound quality is amazing and they work perfectly.', NOW() - INTERVAL '1 day'),
(1, 3, 4, 'Great value for money. Comfortable to wear for long periods.', NOW() - INTERVAL '2 days'),
(3, 1, 5, 'Amazing speaker! Perfect for dorm room. Very loud and clear sound.', NOW() - INTERVAL '6 hours'),
(3, 4, 5, 'Love this speaker! Waterproof and great battery life.', NOW() - INTERVAL '1 day'),
(6, 2, 4, 'Good chair for studying. Comfortable but a bit worn.', NOW() - INTERVAL '3 days'),
(6, 5, 3, 'Decent chair but shows some wear. Still functional.', NOW() - INTERVAL '2 days'),
(8, 1, 5, 'Perfect textbook! Exactly what I needed for my course.', NOW() - INTERVAL '4 days'),
(8, 3, 4, 'Good condition textbook. Some highlighting but still very useful.', NOW() - INTERVAL '3 days'),
(10, 2, 5, 'Fantastic kettle! Boils water super fast. Essential for hostel life.', NOW() - INTERVAL '2 days'),
(10, 4, 4, 'Great kettle. Works perfectly and heats up quickly.', NOW() - INTERVAL '1 day'),
(13, 1, 5, 'Perfect calculator for engineering courses. Works great!', NOW() - INTERVAL '5 days'),
(15, 3, 4, 'Nice yoga mat. Good quality and non-slip surface.', NOW() - INTERVAL '1 day');

-- Query to get all items (for browse page)
-- SELECT i.*, c.category_name, u.first_name, u.last_name, u.email as seller_email
-- FROM items i
-- JOIN category c ON i.category_id = c.category_id
-- JOIN users u ON i.user_id = u.user_id
-- WHERE i.status = 'available'
-- ORDER BY i.created_at DESC;

-- Query to get hot deals (items < GHS 100)
-- SELECT i.*, c.category_name, u.first_name, u.last_name, u.email as seller_email
-- FROM items i
-- JOIN category c ON i.category_id = c.category_id
-- JOIN users u ON i.user_id = u.user_id
-- WHERE i.status = 'available'
-- AND CAST(i.item_price AS DECIMAL) < 100
-- AND i.is_for_donation = false
-- ORDER BY i.created_at DESC
-- LIMIT 10;

-- Query to get featured items (random selection for recently viewed)
-- SELECT i.*, c.category_name, u.first_name, u.last_name, u.email as seller_email
-- FROM items i
-- JOIN category c ON i.category_id = c.category_id
-- JOIN users u ON i.user_id = u.user_id
-- WHERE i.status = 'available'
-- ORDER BY RANDOM()
-- LIMIT 5;