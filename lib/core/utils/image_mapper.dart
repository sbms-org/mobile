class ImageMapper {
  // Map product IDs to specific images
  static String getImageByProductId(int productId) {
    switch(productId) {
      // Electronics - Phones
      case 1: return 'assets/images/Samsung A04.jpg';      // Samsung Galaxy S24
      case 2: return 'assets/images/Iphone 15.jpg';        // iPhone 15 Pro
      
      // Electronics - Laptops
      case 3: return 'assets/images/Dell Laptop.jpg';      // Dell XPS 15
      case 4: return 'assets/images/Macbook.jpg';          // MacBook Pro
      
      // Electronics - Headphones
      case 5: return 'assets/images/Headset 1.jpg';        // Sony Headphones
      
      // Fashion - Men
      case 6: return 'assets/images/male shirt.jpg';       // T-Shirt
      
      // Fashion - Women
      case 7: return 'assets/images/Female cloth.jpg';     // Dress
      
      // Home & Living
      case 8: return 'assets/images/Coffee Table.jpg';     // Coffee Table
      
      // Books
      case 9: return 'assets/images/5.jpg';                // Book
      
      // Sports
      case 10: return 'assets/images/4.jpg';               // Yoga Mat
      
      // Default fallback
      default: return 'assets/images/1.jpg';
    }
  }
  
  // Map API image paths to your local assets
  static String getLocalImage(String apiImagePath, int productId) {
    // Extract filename from API path
    final filename = apiImagePath.split('/').last.toLowerCase();
    
    // Try to map based on filename patterns
    if (filename.contains('samsung') || filename.contains('galaxy')) {
      return 'assets/images/Samsung A04.jpg';
    } else if (filename.contains('iphone')) {
      return 'assets/images/Iphone 15.jpg';
    } else if (filename.contains('dell')) {
      return 'assets/images/Dell Laptop.jpg';
    } else if (filename.contains('macbook')) {
      return 'assets/images/Macbook.jpg';
    } else if (filename.contains('headphone') || filename.contains('sony')) {
      return 'assets/images/Headset 1.jpg';
    } else if (filename.contains('tshirt') || filename.contains('shirt')) {
      return 'assets/images/male shirt.jpg';
    } else if (filename.contains('dress')) {
      return 'assets/images/Female cloth.jpg';
    } else if (filename.contains('jeans')) {
      return 'assets/images/Jeans 1.jpg';
    } else if (filename.contains('coffee') || filename.contains('table')) {
      return 'assets/images/Coffee Table.jpg';
    } else if (filename.contains('book')) {
      return 'assets/images/5.jpg';
    } else if (filename.contains('yoga') || filename.contains('mat')) {
      return 'assets/images/4.jpg';
    }
    
    // Fallback to product ID mapping
    return getImageByProductId(productId);
  }
  
  // Get multiple images for product detail carousel
  static List<String> getProductImages(int productId) {
    switch(productId) {
      case 1: // Samsung
        return [
          'assets/images/Samsung A04.jpg',
          'assets/images/Samsung A04.jpg', // Use same image or add more Samsung images
        ];
      case 2: // iPhone
        return [
          'assets/images/Iphone 15.jpg',
          'assets/images/Iphone 15.jpg',
        ];
      case 3: // Dell
        return [
          'assets/images/Dell Laptop.jpg',
          'assets/images/acer laptop.jpg',
        ];
      case 4: // MacBook
        return [
          'assets/images/Macbook.jpg',
          'assets/images/Macbook 2.jpg',
        ];
      case 5: // Headphones
        return [
          'assets/images/Headset 1.jpg',
          'assets/images/Headset 2.jpg',
          'assets/images/Headset 3.jpg',
          'assets/images/Headset 4.jpg',
        ];
      case 6: // T-Shirt
        return [
          'assets/images/male shirt.jpg',
          'assets/images/fashion.jpg',
        ];
      case 7: // Dress
        return [
          'assets/images/Female cloth.jpg',
          'assets/images/fashion 2.jpg',
        ];
      case 8: // Coffee Table
        return [
          'assets/images/Coffee Table.jpg',
        ];
      case 9: // Book
        return [
          'assets/images/5.jpg',
        ];
      case 10: // Yoga Mat
        return [
          'assets/images/4.jpg',
        ];
      default:
        return ['assets/images/1.jpg'];
    }
  }
}