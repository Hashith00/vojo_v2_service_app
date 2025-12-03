import '../../../../core/network/api_client.dart';

class RideService {
  final ApiClient _apiClient;

  RideService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<List<dynamic>> getAvailableRides() async {
    try {
      final response = await _apiClient.get('/rides/available');
      if (response['status'] == 'success') {
        return response['data'] as List<dynamic>;
      } else {
        throw Exception(response['message'] ?? 'Failed to fetch rides');
      }
    } catch (e) {
      // Return empty list on error for now, or rethrow
      print('Error fetching rides: $e');
      return [];
    }
  }

  Future<void> acceptRide(String bookingId) async {
    try {
      final response = await _apiClient.post('/rides/$bookingId/accept', {});
      if (response['status'] != 'success') {
        throw Exception(response['message'] ?? 'Failed to accept ride');
      }
    } catch (e) {
      print('Error accepting ride: $e');
      rethrow;
    }
  }

  Future<List<dynamic>> getDriverRides() async {
    try {
      final response = await _apiClient.get('/rides/driver/upcoming');
      if (response['status'] == 'success') {
        return response['data'] as List<dynamic>;
      } else {
        throw Exception(response['message'] ?? 'Failed to fetch driver rides');
      }
    } catch (e) {
      print('Error fetching driver rides: $e');
      return [];
    }
  }

  Future<void> completeRide(String bookingId) async {
    try {
      final response = await _apiClient.post('/rides/$bookingId/complete', {});
      if (response['status'] != 'success') {
        throw Exception(response['message'] ?? 'Failed to complete ride');
      }
    } catch (e) {
      print('Error completing ride: $e');
      rethrow;
    }
  }

  Future<void> cancelRide(String bookingId, String reason) async {
    try {
      final response = await _apiClient.post(
        '/rides/$bookingId/cancel-driver',
        {'reason': reason},
      );
      if (response['status'] != 'success') {
        throw Exception(response['message'] ?? 'Failed to cancel ride');
      }
    } catch (e) {
      print('Error cancelling ride: $e');
      rethrow;
    }
  }

  Future<List<dynamic>> getDriverHistory() async {
    try {
      final response = await _apiClient.get('/rides/driver/history');
      if (response['status'] == 'success') {
        return response['data'] as List<dynamic>;
      } else {
        throw Exception(
          response['message'] ?? 'Failed to fetch driver history',
        );
      }
    } catch (e) {
      print('Error fetching driver history: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> getDriverEarnings() async {
    try {
      final response = await _apiClient.get('/rides/driver/earnings');
      if (response['status'] == 'success') {
        return response['data'] as Map<String, dynamic>;
      } else {
        throw Exception(response['message'] ?? 'Failed to fetch earnings');
      }
    } catch (e) {
      print('Error fetching driver earnings: $e');
      return {'totalEarnings': 0.0, 'monthly': []};
    }
  }

  Future<Map<String, dynamic>?> getDriverProfile() async {
    try {
      final response = await _apiClient.get('/rides/driver/profile');
      if (response['status'] == 'success') {
        return response['data'] as Map<String, dynamic>;
      } else {
        return null;
      }
    } catch (e) {
      print('Error fetching driver profile: $e');
      return null;
    }
  }

  Future<void> updateDriverProfile(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put('/rides/driver/profile', data);
      if (response['status'] != 'success') {
        throw Exception(response['message'] ?? 'Failed to update profile');
      }
    } catch (e) {
      print('Error updating driver profile: $e');
      rethrow;
    }
  }
}
