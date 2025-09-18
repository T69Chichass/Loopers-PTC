import 'package:supabase_flutter/supabase_flutter.dart';

import './supabase_service.dart';

class FleetService {
  static FleetService? _instance;
  static FleetService get instance => _instance ??= FleetService._();

  FleetService._();

  SupabaseClient get _client => SupabaseService.instance.client;

  // Driver Status Operations
  Future<String> getDriverStatus(String driverId) async {
    try {
      final response = await _client
          .from('drivers')
          .select('driver_status')
          .eq('id', driverId)
          .single();
      return response['driver_status'] ?? 'offline';
    } catch (error) {
      throw Exception('Failed to get driver status: $error');
    }
  }

  Future<void> updateDriverStatus(String driverId, String status) async {
    try {
      await _client
          .from('drivers')
          .update({'driver_status': status}).eq('id', driverId);
    } catch (error) {
      throw Exception('Failed to update driver status: $error');
    }
  }

  // Location Updates
  Future<void> updateDriverLocation(String driverId, double latitude,
      double longitude, double? accuracy) async {
    try {
      await _client.from('drivers').update({
        'current_latitude': latitude,
        'current_longitude': longitude,
        'last_location_update': DateTime.now().toIso8601String(),
      }).eq('id', driverId);

      // Also log location history
      await _client.from('location_history').insert({
        'driver_id': driverId,
        'latitude': latitude,
        'longitude': longitude,
        'accuracy': accuracy,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (error) {
      throw Exception('Failed to update location: $error');
    }
  }

  // Trip Operations
  Future<List<dynamic>> getDriverTrips(String driverId,
      {String? status}) async {
    try {
      var query = _client.from('trips').select('''
            *,
            passengers(
              user_profiles(full_name, phone)
            )
          ''').eq('driver_id', driverId);

      if (status != null) {
        query = query.eq('trip_status', status);
      }

      final response = await query.order('requested_at', ascending: false);
      return response;
    } catch (error) {
      throw Exception('Failed to get driver trips: $error');
    }
  }

  Future<Map<String, dynamic>> getTodayStats(String driverId) async {
    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);

      // Get today's completed trips count and earnings
      final tripsResponse = await _client
          .from('trips')
          .select('fare')
          .eq('driver_id', driverId)
          .eq('trip_status', 'completed')
          .gte('completed_at', startOfDay.toIso8601String());

      int todayTrips = tripsResponse.length;
      double todayEarnings = 0.0;

      for (var trip in tripsResponse) {
        if (trip['fare'] != null) {
          todayEarnings += (trip['fare'] as num).toDouble();
        }
      }

      // Get driver's online duration (simplified calculation)
      final locationHistoryResponse = await _client
          .from('location_history')
          .select('timestamp')
          .eq('driver_id', driverId)
          .gte('timestamp', startOfDay.toIso8601String())
          .order('timestamp', ascending: true);

      double onlineDuration = 0.0;
      if (locationHistoryResponse.isNotEmpty) {
        final firstUpdate =
            DateTime.parse(locationHistoryResponse.first['timestamp']);
        final lastUpdate =
            DateTime.parse(locationHistoryResponse.last['timestamp']);
        onlineDuration = lastUpdate.difference(firstUpdate).inMinutes / 60.0;
      }

      return {
        'today_trips': todayTrips,
        'today_earnings': todayEarnings,
        'online_duration': onlineDuration.toStringAsFixed(1),
      };
    } catch (error) {
      throw Exception('Failed to get today stats: $error');
    }
  }

  Future<void> startTrip(String tripId) async {
    try {
      await _client.from('trips').update({
        'trip_status': 'in_progress',
        'started_at': DateTime.now().toIso8601String(),
      }).eq('id', tripId);
    } catch (error) {
      throw Exception('Failed to start trip: $error');
    }
  }

  Future<void> completeTrip(String tripId, double fare) async {
    try {
      await _client.from('trips').update({
        'trip_status': 'completed',
        'completed_at': DateTime.now().toIso8601String(),
        'fare': fare,
      }).eq('id', tripId);

      // Update driver's total trips and earnings
      final tripResponse = await _client
          .from('trips')
          .select('driver_id')
          .eq('id', tripId)
          .single();

      final driverId = tripResponse['driver_id'];

      await _client.rpc('increment_driver_stats', params: {
        'driver_id': driverId,
        'trip_count': 1,
        'earnings': fare,
      });
    } catch (error) {
      throw Exception('Failed to complete trip: $error');
    }
  }

  // Emergency Alert
  Future<void> sendEmergencyAlert(String driverId, String? tripId,
      double? latitude, double? longitude, String message) async {
    try {
      await _client.from('emergency_alerts').insert({
        'driver_id': driverId,
        'trip_id': tripId,
        'latitude': latitude,
        'longitude': longitude,
        'alert_message': message,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (error) {
      throw Exception('Failed to send emergency alert: $error');
    }
  }

  // Get driver profile by user ID
  Future<Map<String, dynamic>?> getDriverProfile(String userId) async {
    try {
      final response = await _client.from('drivers').select('''
            *,
            user_profiles(full_name, email, phone),
            vehicles(make, model, license_plate, color)
          ''').eq('user_id', userId).maybeSingle();

      return response;
    } catch (error) {
      throw Exception('Failed to get driver profile: $error');
    }
  }

  // Real-time trip updates subscription
  RealtimeChannel subscribeToTripUpdates(
      String driverId, Function(Map<String, dynamic>) onUpdate) {
    return _client
        .channel('trip_updates_$driverId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'trips',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'driver_id',
            value: driverId,
          ),
          callback: (payload) {
            onUpdate(payload.newRecord);
          },
        )
        .subscribe();
  }

  // Vehicle operations
  Future<List<dynamic>> getAvailableVehicles() async {
    try {
      final response = await _client
          .from('vehicles')
          .select()
          .eq('vehicle_status', 'active');
      return response;
    } catch (error) {
      throw Exception('Failed to get available vehicles: $error');
    }
  }
}
