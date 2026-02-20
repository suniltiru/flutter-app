import 'package:flutter/material.dart';

class NavigationProvider extends ChangeNotifier {
  int _currentIndex = 0;
  
  int get currentIndex => _currentIndex;
  
  void setCurrentIndex(int index) {
    if (_currentIndex != index) {
      _currentIndex = index;
      notifyListeners();
    }
  }
  
  void navigateToHome() {
    setCurrentIndex(0);
  }
  
  void navigateToBookings() {
    setCurrentIndex(1);
  }
  
  void navigateToChat() {
    setCurrentIndex(2);
  }
  
  void navigateToProfile() {
    setCurrentIndex(3);
  }
}