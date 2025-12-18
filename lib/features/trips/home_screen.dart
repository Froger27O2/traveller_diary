import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:traveller_diary/app.dart';
import 'package:traveller_diary/features/trips/add_edit_trip_dialog.dart';
import 'package:traveller_diary/features/trips/trip_details_screen.dart';
import 'package:traveller_diary/widgets/trip_card.dart';
import 'package:traveller_diary/features/trips/trips_provider.dart';
import 'package:traveller_diary/features/auth/user_provider.dart'; // Імпорт UserProvider
import 'package:traveller_diary/features/profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TripsProvider>(context, listen: false).fetchTrips();
      // Завантажуємо профіль користувача при старті
      Provider.of<UserProvider>(context, listen: false).loadUserProfile();
    });
  }

  void _openAddTripDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return const AddEditTripDialog(
          trip: null,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: <Widget>[
          // --- SIDEBAR ---
          Container(
            width: 280,
            color: AppColors.sidebar,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Logo
                  Row(
                    children: <Widget>[
                      Image.asset(
                        'assets/images/logo.png',
                        width: 30,
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Travel Diary',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.text,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  
                  // --- PROFILE BUTTON (CONNECTED TO PROVIDER) ---
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => ProfileScreen(
                            onBack: () => Navigator.of(context).pop(),
                          ),
                        ),
                      );
                    },
                    behavior: HitTestBehavior.translucent,
                    child: Consumer<UserProvider>(
                      builder: (context, userProvider, child) {
                        final user = userProvider.userProfile;
                        final username = user?['username'] ?? 'Traveler';
                        final avatarUrl = user?['avatarUrl'];

                        return Row(
                          children: <Widget>[
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: AppColors.primary,
                              backgroundImage: (avatarUrl != null && avatarUrl.isNotEmpty)
                                  ? NetworkImage(avatarUrl)
                                  : null,
                              child: (avatarUrl == null || avatarUrl.isEmpty)
                                  ? Text(
                                      username.isNotEmpty ? username.substring(0, 1).toUpperCase() : 'T',
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    username,
                                    style: const TextStyle(
                                      color: AppColors.text,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    'View profile',
                                    style: TextStyle(color: AppColors.text.withAlpha(204), fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 30),
                  ListTile(
                    leading: const Icon(Icons.map),
                    title: const Text('My Trips'),
                    tileColor: AppColors.card,
                    onTap: () {
                      Provider.of<TripsProvider>(context, listen: false)
                          .selectTrip(null);
                    },
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add, color: Colors.white),
                    label: const Text('New Trip'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    onPressed: _openAddTripDialog,
                  ),
                  const Spacer(),
                  ListTile(
                    leading: const Icon(Icons.logout),
                    title: const Text('Sign Out'),
                    onTap: () {
                      Navigator.of(context)
                          .pushReplacementNamed(AppRoutes.login);
                    },
                  ),
                ],
              ),
            ),
          ),
          
          // --- MAIN CONTENT ---
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(40.0),
              child: Consumer<TripsProvider>(
                builder: (context, provider, child) {
                  // Якщо обрано поїздку -> показуємо деталі
                  if (provider.selectedTrip != null) {
                    return TripDetailsScreen(
                      trip: provider.selectedTrip!,
                      onBack: () {
                        provider.selectTrip(null);
                      },
                    );
                  }

                  // Інакше -> показуємо список
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'My Trips',
                        style: TextStyle(
                          color: AppColors.text,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Your travel memories in one place',
                        style: TextStyle(
                          color: AppColors.text.withAlpha(204),
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 30),
                      
                      // Сітка поїздок
                      Expanded(
                        child: Builder(
                          builder: (context) {
                            if (provider.isLoading) {
                              return const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primary,
                                ),
                              );
                            }

                            if (provider.errorMessage != null) {
                              return Center(
                                child: Text(
                                  provider.errorMessage!,
                                  style: const TextStyle(
                                      color: Colors.red, fontSize: 18),
                                ),
                              );
                            }

                            return GridView.builder(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 20,
                                mainAxisSpacing: 20,
                                childAspectRatio: 0.8,
                              ),
                              itemCount: provider.trips.length,
                              itemBuilder: (context, index) {
                                final trip = provider.trips[index];
                                return GestureDetector(
                                  onTap: () {
                                    provider.selectTrip(trip);
                                  },
                                  child: TripCard(
                                    title: trip['title']!,
                                    location: trip['location']!,
                                    dateRange: trip['dateRange']!,
                                    description: trip['description']!,
                                    imageUrl: trip['imageUrl']!,
                                    entries: trip['entries']!,
                                    photos: trip['photos']!,
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}