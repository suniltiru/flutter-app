import 'dart:convert';
import 'package:http/http.dart' as http;
// import 'package:package_info_plus/package_info_plus.dart';

class GitHubVersionService {
  static const String _owner = 'Abdifatahhh';
  static const String _repo = 'mua-match';
  
  static Future<String> getCurrentVersion() async {
    // return (await PackageInfo.fromPlatform()).version;
    return '1.0.0'; // Fallback for iOS without CocoaPods
  }
  
  static Future<String> getBuildNumber() async {
    // return (await PackageInfo.fromPlatform()).buildNumber;
    return '1'; // Fallback for iOS without CocoaPods
  }
  
  static Future<String> getLatestVersion() async {
    try {
      final response = await http.get(
        Uri.parse('https://api.github.com/repos/$_owner/$_repo/releases/latest'),
        headers: {
          'Accept': 'application/vnd.github.v3+json',
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final tagName = data['tag_name'].toString();
        return tagName.replaceAll('v', '');
      } else {
        throw Exception('Failed to fetch latest version: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching latest version: $e');
    }
  }
  
  static Future<Map<String, dynamic>> getLatestReleaseInfo() async {
    try {
      final response = await http.get(
        Uri.parse('https://api.github.com/repos/$_owner/$_repo/releases/latest'),
        headers: {
          'Accept': 'application/vnd.github.v3+json',
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'version': data['tag_name'].toString().replaceAll('v', ''),
          'releaseNotes': data['body'] ?? 'No release notes available',
          'downloadUrl': data['html_url'],
          'publishedAt': data['published_at'],
        };
      } else {
        throw Exception('Failed to fetch release info: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching release info: $e');
    }
  }
  
  static bool isVersionNewer(String latestVersion, String currentVersion) {
    final latest = _parseVersion(latestVersion);
    final current = _parseVersion(currentVersion);
    
    for (int i = 0; i < 3; i++) {
      if (latest[i] > current[i]) {
        return true;
      } else if (latest[i] < current[i]) {
        return false;
      }
    }
    return false;
  }
  
  static List<int> _parseVersion(String version) {
    final parts = version.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    while (parts.length < 3) {
      parts.add(0);
    }
    return parts;
  }
}
