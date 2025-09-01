/*
  # Kasi Food Ordering Platform - Database Schema

  1. New Tables
    - `profiles` - User profile information
      - `id` (uuid, primary key) - Links to auth.users
      - `email` (text, unique) - User email
      - `full_name` (text) - User's full name
      - `phone_number` (text) - Contact number
      - `address` (text) - Default delivery address
      - `created_at` (timestamp) - Account creation date

    - `restaurants` - Restaurant information
      - `id` (uuid, primary key)
      - `name` (text) - Restaurant name
      - `description` (text) - Restaurant description
      - `image_url` (text) - Restaurant image
      - `category` (text) - Food category/cuisine type
      - `rating` (decimal) - Average rating
      - `delivery_fee` (decimal) - Delivery cost
      - `delivery_time` (text) - Estimated delivery time
      - `is_open` (boolean) - Operating status
      - `created_at` (timestamp)

    - `menu_items` - Restaurant menu items
      - `id` (uuid, primary key)
      - `restaurant_id` (uuid, foreign key) - Links to restaurants
      - `name` (text) - Item name
      - `description` (text) - Item description
      - `price` (decimal) - Item price
      - `image_url` (text) - Item image
      - `category` (text) - Menu category (starters, mains, etc.)
      - `is_available` (boolean) - Availability status
      - `created_at` (timestamp)

    - `cart_items` - User shopping cart
      - `id` (uuid, primary key)
      - `user_id` (uuid, foreign key) - Links to auth.users
      - `menu_item_id` (uuid, foreign key) - Links to menu_items
      - `quantity` (integer) - Number of items
      - `special_instructions` (text) - Custom instructions
      - `created_at` (timestamp)

    - `orders` - Customer orders
      - `id` (uuid, primary key)
      - `user_id` (uuid, foreign key) - Links to auth.users
      - `restaurant_id` (uuid, foreign key) - Links to restaurants
      - `total_amount` (decimal) - Total order cost
      - `delivery_fee` (decimal) - Delivery cost
      - `status` (text) - Order status
      - `delivery_address` (text) - Delivery location
      - `phone_number` (text) - Contact number
      - `special_instructions` (text) - Order notes
      - `created_at` (timestamp)

    - `order_items` - Items within orders
      - `id` (uuid, primary key)
      - `order_id` (uuid, foreign key) - Links to orders
      - `menu_item_id` (uuid, foreign key) - Links to menu_items
      - `quantity` (integer) - Number of items
      - `price` (decimal) - Item price at time of order
      - `special_instructions` (text) - Item-specific notes

  2. Security
    - Enable RLS on all tables
    - Add policies for authenticated users to manage their own data
    - Add policies for public read access to restaurants and menu items
    - Ensure proper data isolation between users

  3. Sample Data
    - Insert sample restaurants with various cuisines
    - Add sample menu items for each restaurant
    - All using South African food context and pricing
*/

-- Create profiles table
CREATE TABLE IF NOT EXISTS profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email text UNIQUE NOT NULL,
  full_name text DEFAULT '',
  phone_number text DEFAULT '',
  address text DEFAULT '',
  created_at timestamptz DEFAULT now()
);

-- Create restaurants table
CREATE TABLE IF NOT EXISTS restaurants (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  description text NOT NULL,
  image_url text NOT NULL,
  category text NOT NULL,
  rating decimal(3,2) DEFAULT 4.5,
  delivery_fee decimal(8,2) DEFAULT 25.00,
  delivery_time text DEFAULT '25-35 min',
  is_open boolean DEFAULT true,
  created_at timestamptz DEFAULT now()
);

-- Create menu_items table
CREATE TABLE IF NOT EXISTS menu_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  restaurant_id uuid REFERENCES restaurants(id) ON DELETE CASCADE,
  name text NOT NULL,
  description text NOT NULL,
  price decimal(8,2) NOT NULL,
  image_url text NOT NULL,
  category text NOT NULL,
  is_available boolean DEFAULT true,
  created_at timestamptz DEFAULT now()
);

-- Create cart_items table
CREATE TABLE IF NOT EXISTS cart_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE,
  menu_item_id uuid REFERENCES menu_items(id) ON DELETE CASCADE,
  quantity integer DEFAULT 1,
  special_instructions text DEFAULT '',
  created_at timestamptz DEFAULT now()
);

-- Create orders table
CREATE TABLE IF NOT EXISTS orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE,
  restaurant_id uuid REFERENCES restaurants(id) ON DELETE CASCADE,
  total_amount decimal(10,2) NOT NULL,
  delivery_fee decimal(8,2) DEFAULT 25.00,
  status text DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'preparing', 'ready', 'delivering', 'delivered', 'cancelled')),
  delivery_address text NOT NULL,
  phone_number text NOT NULL,
  special_instructions text DEFAULT '',
  created_at timestamptz DEFAULT now()
);

-- Create order_items table
CREATE TABLE IF NOT EXISTS order_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid REFERENCES orders(id) ON DELETE CASCADE,
  menu_item_id uuid REFERENCES menu_items(id) ON DELETE CASCADE,
  quantity integer NOT NULL,
  price decimal(8,2) NOT NULL,
  special_instructions text DEFAULT ''
);

-- Enable Row Level Security
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE restaurants ENABLE ROW LEVEL SECURITY;
ALTER TABLE menu_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE cart_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;

-- Profiles policies
CREATE POLICY "Users can read own profile"
  ON profiles
  FOR SELECT
  TO authenticated
  USING (auth.uid() = id);

CREATE POLICY "Users can update own profile"
  ON profiles
  FOR UPDATE
  TO authenticated
  USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
  ON profiles
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = id);

-- Restaurants policies (public read)
CREATE POLICY "Anyone can read restaurants"
  ON restaurants
  FOR SELECT
  TO anon, authenticated
  USING (true);

-- Menu items policies (public read)
CREATE POLICY "Anyone can read menu items"
  ON menu_items
  FOR SELECT
  TO anon, authenticated
  USING (true);

-- Cart items policies
CREATE POLICY "Users can manage own cart"
  ON cart_items
  FOR ALL
  TO authenticated
  USING (auth.uid() = user_id);

-- Orders policies
CREATE POLICY "Users can read own orders"
  ON orders
  FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own orders"
  ON orders
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

-- Order items policies
CREATE POLICY "Users can read order items for their orders"
  ON order_items
  FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM orders
      WHERE orders.id = order_items.order_id
      AND orders.user_id = auth.uid()
    )
  );

CREATE POLICY "Users can insert order items for their orders"
  ON order_items
  FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM orders
      WHERE orders.id = order_items.order_id
      AND orders.user_id = auth.uid()
    )
  );

-- Insert sample restaurants
INSERT INTO restaurants (name, description, image_url, category, rating, delivery_fee, delivery_time, is_open)
VALUES
  ('Mama''s Kitchen', 'Authentic African cuisine with traditional flavors and modern twists. Famous for our pap and vleis combo!', 'https://images.pexels.com/photos/1640774/pexels-photo-1640774.jpeg', 'African', 4.8, 20.00, '20-30 min', true),
  ('Kasi Burgers', 'Gourmet burgers made with fresh local ingredients. The best burgers in the township!', 'https://images.pexels.com/photos/1639557/pexels-photo-1639557.jpeg', 'Fast Food', 4.6, 25.00, '15-25 min', true),
  ('Spice Route', 'Aromatic Indian dishes with authentic spices. From mild kormas to fiery vindaloos.', 'https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg', 'Indian', 4.7, 30.00, '25-35 min', true),
  ('Pizza Palace', 'Wood-fired pizzas with fresh toppings. Traditional and creative combinations available.', 'https://images.pexels.com/photos/1640770/pexels-photo-1640770.jpeg', 'Pizza', 4.5, 15.00, '20-30 min', true),
  ('Golden Dragon', 'Authentic Chinese cuisine with generous portions. Family recipes passed down generations.', 'https://images.pexels.com/photos/1640772/pexels-photo-1640772.jpeg', 'Chinese', 4.4, 28.00, '30-40 min', true),
  ('The Braai Spot', 'Traditional South African braai experience. Premium steaks, boerewors, and sides.', 'https://images.pexels.com/photos/1640775/pexels-photo-1640775.jpeg', 'African', 4.9, 22.00, '25-35 min', true);

-- Insert sample menu items for Mama's Kitchen
INSERT INTO menu_items (restaurant_id, name, description, price, image_url, category, is_available)
SELECT 
  r.id,
  'Pap and Vleis',
  'Traditional South African staple with tender meat stew and creamy pap',
  85.00,
  'https://images.pexels.com/photos/1640774/pexels-photo-1640774.jpeg',
  'Mains',
  true
FROM restaurants r WHERE r.name = 'Mama''s Kitchen'
UNION ALL
SELECT 
  r.id,
  'Bunny Chow',
  'Durban curry served in a hollowed-out loaf of bread',
  65.00,
  'https://images.pexels.com/photos/1640774/pexels-photo-1640774.jpeg',
  'Mains',
  true
FROM restaurants r WHERE r.name = 'Mama''s Kitchen'
UNION ALL
SELECT 
  r.id,
  'Mogodu',
  'Traditional tripe stew with vegetables and spices',
  75.00,
  'https://images.pexels.com/photos/1640774/pexels-photo-1640774.jpeg',
  'Mains',
  true
FROM restaurants r WHERE r.name = 'Mama''s Kitchen';

-- Insert sample menu items for Kasi Burgers
INSERT INTO menu_items (restaurant_id, name, description, price, image_url, category, is_available)
SELECT 
  r.id,
  'Kasi Special Burger',
  'Double beef patty with cheese, lettuce, tomato, and our secret sauce',
  95.00,
  'https://images.pexels.com/photos/1639557/pexels-photo-1639557.jpeg',
  'Burgers',
  true
FROM restaurants r WHERE r.name = 'Kasi Burgers'
UNION ALL
SELECT 
  r.id,
  'Chicken Deluxe',
  'Grilled chicken breast with avocado, bacon, and ranch dressing',
  85.00,
  'https://images.pexels.com/photos/1639557/pexels-photo-1639557.jpeg',
  'Burgers',
  true
FROM restaurants r WHERE r.name = 'Kasi Burgers'
UNION ALL
SELECT 
  r.id,
  'Loaded Fries',
  'Crispy fries topped with cheese, bacon bits, and sour cream',
  45.00,
  'https://images.pexels.com/photos/1639557/pexels-photo-1639557.jpeg',
  'Sides',
  true
FROM restaurants r WHERE r.name = 'Kasi Burgers';

-- Insert sample menu items for Spice Route
INSERT INTO menu_items (restaurant_id, name, description, price, image_url, category, is_available)
SELECT 
  r.id,
  'Butter Chicken',
  'Tender chicken in a rich, creamy tomato-based curry sauce',
  120.00,
  'https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg',
  'Curries',
  true
FROM restaurants r WHERE r.name = 'Spice Route'
UNION ALL
SELECT 
  r.id,
  'Lamb Biryani',
  'Fragrant basmati rice with tender lamb and aromatic spices',
  140.00,
  'https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg',
  'Rice Dishes',
  true
FROM restaurants r WHERE r.name = 'Spice Route'
UNION ALL
SELECT 
  r.id,
  'Garlic Naan',
  'Fresh baked bread with garlic and coriander',
  25.00,
  'https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg',
  'Breads',
  true
FROM restaurants r WHERE r.name = 'Spice Route';

-- Insert sample menu items for Pizza Palace
INSERT INTO menu_items (restaurant_id, name, description, price, image_url, category, is_available)
SELECT 
  r.id,
  'Margherita Pizza',
  'Classic pizza with fresh tomato sauce, mozzarella, and basil',
  110.00,
  'https://images.pexels.com/photos/1640770/pexels-photo-1640770.jpeg',
  'Pizzas',
  true
FROM restaurants r WHERE r.name = 'Pizza Palace'
UNION ALL
SELECT 
  r.id,
  'Meat Lovers',
  'Loaded with pepperoni, sausage, bacon, and ham',
  145.00,
  'https://images.pexels.com/photos/1640770/pexels-photo-1640770.jpeg',
  'Pizzas',
  true
FROM restaurants r WHERE r.name = 'Pizza Palace'
UNION ALL
SELECT 
  r.id,
  'Chicken Wings',
  'Spicy buffalo wings with blue cheese dipping sauce',
  65.00,
  'https://images.pexels.com/photos/1640770/pexels-photo-1640770.jpeg',
  'Appetizers',
  true
FROM restaurants r WHERE r.name = 'Pizza Palace';

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_menu_items_restaurant_id ON menu_items(restaurant_id);
CREATE INDEX IF NOT EXISTS idx_cart_items_user_id ON cart_items(user_id);
CREATE INDEX IF NOT EXISTS idx_orders_user_id ON orders(user_id);
CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON order_items(order_id);