export interface Restaurant {
  id: string;
  name: string;
  description: string;
  image_url: string;
  category: string;
  rating: number;
  delivery_fee: number;
  delivery_time: string;
  is_open: boolean;
  created_at: string;
}

export interface MenuItem {
  id: string;
  restaurant_id: string;
  name: string;
  description: string;
  price: number;
  image_url: string;
  category: string;
  is_available: boolean;
  created_at: string;
}

export interface CartItem {
  id: string;
  user_id: string;
  menu_item_id: string;
  quantity: number;
  special_instructions?: string;
  created_at: string;
  menu_item?: MenuItem;
}

export interface Order {
  id: string;
  user_id: string;
  restaurant_id: string;
  total_amount: number;
  delivery_fee: number;
  status: 'pending' | 'confirmed' | 'preparing' | 'ready' | 'delivering' | 'delivered' | 'cancelled';
  delivery_address: string;
  phone_number: string;
  special_instructions?: string;
  created_at: string;
  restaurant?: Restaurant;
}

export interface OrderItem {
  id: string;
  order_id: string;
  menu_item_id: string;
  quantity: number;
  price: number;
  special_instructions?: string;
  menu_item?: MenuItem;
}

export interface Profile {
  id: string;
  email: string;
  full_name: string;
  phone_number?: string;
  address?: string;
  created_at: string;
}