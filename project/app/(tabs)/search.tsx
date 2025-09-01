import React, { useState, useEffect } from 'react';
import {
  View,
  Text,
  StyleSheet,
  ScrollView,
  TouchableOpacity,
  TextInput,
  SafeAreaView,
  Image,
} from 'react-native';
import { Search as SearchIcon, Filter } from 'lucide-react-native';
import { supabase } from '@/lib/supabase';
import { Restaurant, MenuItem } from '@/types/database';
import { Link } from 'expo-router';

export default function SearchScreen() {
  const [searchQuery, setSearchQuery] = useState('');
  const [restaurants, setRestaurants] = useState<Restaurant[]>([]);
  const [menuItems, setMenuItems] = useState<MenuItem[]>([]);
  const [activeTab, setActiveTab] = useState<'restaurants' | 'dishes'>('restaurants');

  useEffect(() => {
    if (searchQuery.length > 2) {
      searchContent();
    } else {
      setRestaurants([]);
      setMenuItems([]);
    }
  }, [searchQuery]);

  const searchContent = async () => {
    try {
      // Search restaurants
      const { data: restaurantData } = await supabase
        .from('restaurants')
        .select('*')
        .ilike('name', `%${searchQuery}%`)
        .eq('is_open', true)
        .limit(10);

      // Search menu items
      const { data: menuData } = await supabase
        .from('menu_items')
        .select('*')
        .ilike('name', `%${searchQuery}%`)
        .eq('is_available', true)
        .limit(10);

      setRestaurants(restaurantData || []);
      setMenuItems(menuData || []);
    } catch (error) {
      console.error('Search error:', error);
    }
  };

  return (
    <SafeAreaView style={styles.container}>
      {/* Header */}
      <View style={styles.header}>
        <Text style={styles.title}>Search</Text>
        
        <View style={styles.searchContainer}>
          <SearchIcon size={20} color="#9CA3AF" style={styles.searchIcon} />
          <TextInput
            style={styles.searchInput}
            placeholder="Search for restaurants or dishes..."
            value={searchQuery}
            onChangeText={setSearchQuery}
            autoCapitalize="none"
          />
          <TouchableOpacity style={styles.filterButton}>
            <Filter size={20} color="#6B7280" />
          </TouchableOpacity>
        </View>

        {/* Tabs */}
        <View style={styles.tabContainer}>
          <TouchableOpacity
            style={[styles.tab, activeTab === 'restaurants' && styles.activeTab]}
            onPress={() => setActiveTab('restaurants')}
          >
            <Text style={[styles.tabText, activeTab === 'restaurants' && styles.activeTabText]}>
              Restaurants ({restaurants.length})
            </Text>
          </TouchableOpacity>
          <TouchableOpacity
            style={[styles.tab, activeTab === 'dishes' && styles.activeTab]}
            onPress={() => setActiveTab('dishes')}
          >
            <Text style={[styles.tabText, activeTab === 'dishes' && styles.activeTabText]}>
              Dishes ({menuItems.length})
            </Text>
          </TouchableOpacity>
        </View>
      </View>

      <ScrollView style={styles.content}>
        {searchQuery.length <= 2 ? (
          <View style={styles.emptyState}>
            <SearchIcon size={64} color="#D1D5DB" />
            <Text style={styles.emptyTitle}>Start searching</Text>
            <Text style={styles.emptyDescription}>
              Type at least 3 characters to search for restaurants and dishes
            </Text>
          </View>
        ) : (
          <>
            {activeTab === 'restaurants' && (
              <View style={styles.resultsContainer}>
                {restaurants.length === 0 ? (
                  <Text style={styles.noResults}>No restaurants found</Text>
                ) : (
                  restaurants.map((restaurant) => (
                    <Link key={restaurant.id} href={`/restaurant/${restaurant.id}`} asChild>
                      <TouchableOpacity style={styles.resultCard}>
                        <Image source={{ uri: restaurant.image_url }} style={styles.resultImage} />
                        <View style={styles.resultInfo}>
                          <Text style={styles.resultName}>{restaurant.name}</Text>
                          <Text style={styles.resultDescription} numberOfLines={2}>
                            {restaurant.description}
                          </Text>
                          <Text style={styles.resultMeta}>
                            ⭐ {restaurant.rating} • {restaurant.delivery_time} • R{restaurant.delivery_fee} delivery
                          </Text>
                        </View>
                      </TouchableOpacity>
                    </Link>
                  ))
                )}
              </View>
            )}

            {activeTab === 'dishes' && (
              <View style={styles.resultsContainer}>
                {menuItems.length === 0 ? (
                  <Text style={styles.noResults}>No dishes found</Text>
                ) : (
                  menuItems.map((item) => (
                    <TouchableOpacity key={item.id} style={styles.resultCard}>
                      <Image source={{ uri: item.image_url }} style={styles.resultImage} />
                      <View style={styles.resultInfo}>
                        <Text style={styles.resultName}>{item.name}</Text>
                        <Text style={styles.resultDescription} numberOfLines={2}>
                          {item.description}
                        </Text>
                        <Text style={styles.price}>R{item.price}</Text>
                      </View>
                    </TouchableOpacity>
                  ))
                )}
              </View>
            )}
          </>
        )}
      </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#F9FAFB',
  },
  header: {
    backgroundColor: '#FFFFFF',
    paddingHorizontal: 20,
    paddingTop: 10,
    paddingBottom: 20,
    borderBottomWidth: 1,
    borderBottomColor: '#E5E7EB',
  },
  title: {
    fontSize: 28,
    fontWeight: 'bold',
    color: '#1F2937',
    marginBottom: 16,
  },
  searchContainer: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: '#F3F4F6',
    borderRadius: 12,
    marginBottom: 16,
    paddingHorizontal: 16,
  },
  searchIcon: {
    marginRight: 12,
  },
  searchInput: {
    flex: 1,
    height: 48,
    fontSize: 16,
    color: '#1F2937',
  },
  filterButton: {
    padding: 8,
  },
  tabContainer: {
    flexDirection: 'row',
    backgroundColor: '#F3F4F6',
    borderRadius: 8,
    padding: 4,
  },
  tab: {
    flex: 1,
    paddingVertical: 8,
    paddingHorizontal: 16,
    alignItems: 'center',
    borderRadius: 6,
  },
  activeTab: {
    backgroundColor: '#FFFFFF',
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 1 },
    shadowOpacity: 0.1,
    shadowRadius: 2,
    elevation: 2,
  },
  tabText: {
    fontSize: 14,
    fontWeight: '600',
    color: '#6B7280',
  },
  activeTabText: {
    color: '#1F2937',
  },
  content: {
    flex: 1,
  },
  emptyState: {
    alignItems: 'center',
    justifyContent: 'center',
    padding: 60,
  },
  emptyTitle: {
    fontSize: 20,
    fontWeight: 'bold',
    color: '#1F2937',
    marginTop: 16,
    marginBottom: 8,
  },
  emptyDescription: {
    fontSize: 16,
    color: '#6B7280',
    textAlign: 'center',
    lineHeight: 24,
  },
  resultsContainer: {
    padding: 20,
  },
  noResults: {
    textAlign: 'center',
    fontSize: 16,
    color: '#6B7280',
    marginTop: 40,
  },
  resultCard: {
    flexDirection: 'row',
    backgroundColor: '#FFFFFF',
    borderRadius: 12,
    marginBottom: 12,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.1,
    shadowRadius: 4,
    elevation: 2,
  },
  resultImage: {
    width: 80,
    height: 80,
    borderTopLeftRadius: 12,
    borderBottomLeftRadius: 12,
  },
  resultInfo: {
    flex: 1,
    padding: 12,
    justifyContent: 'space-between',
  },
  resultName: {
    fontSize: 16,
    fontWeight: 'bold',
    color: '#1F2937',
    marginBottom: 4,
  },
  resultDescription: {
    fontSize: 14,
    color: '#6B7280',
    marginBottom: 8,
    lineHeight: 18,
  },
  resultMeta: {
    fontSize: 12,
    color: '#9CA3AF',
  },
  price: {
    fontSize: 16,
    fontWeight: 'bold',
    color: '#FF6B35',
  },
});