import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:servicebook/core/constants/app_constants.dart';

/// Helper class for handling product images and constructing proper image URLs
class ImageHelper {
  /// Constructs a full image URL from a relative or absolute path
  /// 
  /// Handles:
  /// - Null or empty paths (returns empty string)
  /// - Absolute URLs (returns as-is)
  /// - Relative paths with or without leading slash
  /// 
  /// Example:
  /// ```dart
  /// ImageHelper.getFullImageUrl('/uploads/product.jpg')
  /// // Returns: 'http://192.168.100.105:5000/uploads/product.jpg'
  /// ```
  static String getFullImageUrl(String? imagePath) {
    // Handle null or empty paths
    if (imagePath == null || imagePath.isEmpty) {
      return '';
    }
    
    // If it's a local asset path, return as is (don't modify)
    if (imagePath.startsWith('assets/')) {
      return imagePath;
    }
    
    // If already a full URL (http:// or https://), return as is
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return imagePath;
    }
    
    // Construct full URL from relative path
    // Remove /api from base URL since images are served from root
    final baseUrl = AppConstants.apiBaseUrl.replaceAll('/api', '');
    
    // Handle paths with or without leading slash
    final cleanPath = imagePath.startsWith('/') 
        ? imagePath.substring(1) 
        : imagePath;
        
    return '$baseUrl/$cleanPath';
  }
  
  /// Builds a product image widget with loading and error states
  /// 
  /// Features:
  /// - Automatic URL construction
  /// - Loading placeholder
  /// - Error fallback widget
  /// - Configurable dimensions and fit
  /// - Supports both network images AND local assets
  /// 
  /// Example:
  /// ```dart
  /// ImageHelper.buildProductImage(
  ///   product.images.first,
  ///   width: 200,
  ///   height: 200,
  ///   fit: BoxFit.cover,
  /// )
  /// ```
  static Widget buildProductImage(
    String? imagePath, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
  }) {
    final imageUrl = getFullImageUrl(imagePath);
    
    // Show placeholder if no image URL
    if (imageUrl.isEmpty) {
      return _buildPlaceholder(width, height);
    }
    
    // Check if it's a local asset path
    if (imageUrl.startsWith('assets/')) {
      return Image.asset(
        imageUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          print('❌ Failed to load asset: $imageUrl');
          return _buildErrorWidget(width, height);
        },
      );
    }
    
    // Otherwise, treat as network image
    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) => _buildPlaceholder(width, height),
      errorWidget: (context, url, error) => _buildErrorWidget(width, height),
    );
  }
  
  /// Builds a loading placeholder widget
  static Widget _buildPlaceholder(double? width, double? height) {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[300],
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
  
  /// Builds an error fallback widget when image fails to load
  static Widget _buildErrorWidget(double? width, double? height) {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[300],
      child: Center(
        child: Icon(
          Icons.broken_image,
          color: Colors.grey[600],
          size: width != null && height != null 
              ? (width < height ? width : height) * 0.4 
              : 40,
        ),
      ),
    );
  }
}