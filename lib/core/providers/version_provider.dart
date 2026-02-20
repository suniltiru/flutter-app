import 'package:flutter/material.dart';
import '../../core/services/github_version_service.dart';

class VersionProvider extends ChangeNotifier {
  String _currentVersion = '1.0.0';
  String _buildNumber = '1';
  String _latestVersion = '1.0.0';
  bool _isUpdateAvailable = false;
  bool _isCheckingForUpdates = false;
  String? _releaseNotes;
  String? _downloadUrl;
  String? _error;
  
  String get currentVersion => _currentVersion;
  String get buildNumber => _buildNumber;
  String get latestVersion => _latestVersion;
  bool get isUpdateAvailable => _isUpdateAvailable;
  bool get isCheckingForUpdates => _isCheckingForUpdates;
  String? get releaseNotes => _releaseNotes;
  String? get downloadUrl => _downloadUrl;
  String? get error => _error;
  
  Future<void> initializeVersion() async {
    try {
      _currentVersion = await GitHubVersionService.getCurrentVersion();
      _buildNumber = await GitHubVersionService.getBuildNumber();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to get current version: $e';
      notifyListeners();
    }
  }
  
  Future<void> checkForUpdates() async {
    if (_isCheckingForUpdates) return;
    
    _isCheckingForUpdates = true;
    _error = null;
    notifyListeners();
    
    try {
      final releaseInfo = await GitHubVersionService.getLatestReleaseInfo();
      _latestVersion = releaseInfo['version'];
      _releaseNotes = releaseInfo['releaseNotes'];
      _downloadUrl = releaseInfo['downloadUrl'];
      
      _isUpdateAvailable = GitHubVersionService.isVersionNewer(
        _latestVersion,
        _currentVersion,
      );
      
      notifyListeners();
    } catch (e) {
      _error = 'Failed to check for updates: $e';
      notifyListeners();
    } finally {
      _isCheckingForUpdates = false;
      notifyListeners();
    }
  }
  
  void clearError() {
    _error = null;
    notifyListeners();
  }
  
  void markUpdateAsSeen() {
    _isUpdateAvailable = false;
    notifyListeners();
  }
}
