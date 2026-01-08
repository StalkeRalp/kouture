import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'email_service.dart';
import 'local_storage_service.dart';
import 'dart:math';
import '../models/user.dart';

class AuthService with ChangeNotifier {
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // Lazy initialization for GoogleSignIn to facilitate Web testing without Client ID
  GoogleSignIn get _googleSignIn => GoogleSignIn();
  final FirebaseFunctions _functions = FirebaseFunctions.instance;
  
  LocalStorageService? _localStorage;
  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  // Getters
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get error => _error;
  User? get currentUser => _currentUser;
  bool get isTailor => _currentUser?.role == UserRole.tailor;

  // Initialize auth service
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Initialize local storage
      _localStorage = await LocalStorageService.init();
      
      // Try to load cached user first (offline support)
      final cachedUser = _localStorage?.getCachedUser();
      if (cachedUser != null) {
        _currentUser = cachedUser;
        debugPrint('✅ Loaded user from cache: ${cachedUser.email}');
        notifyListeners();
      }
      
      // Listen to auth state changes
      _auth.authStateChanges().listen((firebaseUser) async {
        if (firebaseUser != null) {
          await _fetchUserProfile(firebaseUser.uid);
        } else {
          _currentUser = null;
          await _localStorage?.removeUser();
        }
        _isLoading = false;
        notifyListeners();
      });
    } catch (e) {
      _error = 'Failed to initialize authentication';
      debugPrint('AuthService initialization error: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch user profile from Firestore
  Future<void> _fetchUserProfile(String uid) async {
    try {
      DocumentSnapshot<Map<String, dynamic>> doc = 
          await _firestore.collection('users').doc(uid).get();
      
      // Retry logic: If doc doesn't exist immediately (signup race condition), 
      // wait a bit and try again.
      if (!doc.exists) {
        await Future.delayed(const Duration(milliseconds: 500));
        doc = await _firestore.collection('users').doc(uid).get();
      }

      if (doc.exists && doc.data() != null) {
        _currentUser = User.fromJson(doc.data()!);
        debugPrint('User profile loaded: ${_currentUser?.role}');
        
        // Cache user locally for offline access
        await _localStorage?.saveUser(_currentUser!);
        await _localStorage?.saveFavorites(_currentUser!.favorites ?? []);
      } else {
        debugPrint('User profile not found for uid: $uid');
        // If we really can't find the profile, we might want to sign out 
        // or handle it as a partial auth state.
      }
    } catch (e) {
      debugPrint('Error fetching user profile: $e');
      _error = 'Failed to load user profile';
    }
  }

  // Register a new user
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String? phoneNumber,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Create user in Firebase Auth
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        final uid = userCredential.user!.uid;

        // Create user object
        final newUser = User(
          id: uid,
          name: name,
          email: email,
          role: role,
          phoneNumber: phoneNumber,
        );

        // Save user to Firestore
        await _firestore.collection('users').doc(uid).set(newUser.toJson());
        
        _currentUser = newUser;
        return true;
      }
      return false;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _handleAuthError(e);
      return false;
    } catch (e) {
      _error = 'Registration failed: $e';
      debugPrint('Registration error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Login user
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        await _fetchUserProfile(userCredential.user!.uid);
        // Only return true if we actually loaded the user (and thus have the role)
        return _currentUser != null;
      }
      return false;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _handleAuthError(e);
      return false;
    } catch (e) {
      _error = 'Login failed. Please try again.';
      debugPrint('Login error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Logout user
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
      _currentUser = null;
    } catch (e) {
      _error = 'Failed to log out';
      debugPrint('Logout error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Google Sign In
  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        debugPrint('Google Sign In cancelled by user');
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final firebase_auth.AuthCredential credential = firebase_auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final firebaseUser = userCredential.user;

      if (firebaseUser != null) {
        debugPrint('Firebase Auth successful for: ${firebaseUser.uid}');
        
        // Check if user profile already exists
        DocumentSnapshot doc = await _firestore.collection('users').doc(firebaseUser.uid).get();
        
        if (!doc.exists) {
          debugPrint('No existing profile found. Creating new user profile...');
          // Create a default client profile if it doesn't exist
          final newUser = User(
            id: firebaseUser.uid,
            name: firebaseUser.displayName ?? 'Utilisateur Google',
            email: firebaseUser.email ?? '',
            role: UserRole.client, // Default role for Google login
            profileImage: firebaseUser.photoURL,
          );
          
          await _firestore.collection('users').doc(firebaseUser.uid).set(newUser.toJson());
          _currentUser = newUser;
          debugPrint('New user profile created successfully.');
        } else {
          debugPrint('Existing profile found. Fetching...');
          await _fetchUserProfile(firebaseUser.uid);
        }

        if (_currentUser == null) {
           _error = 'Erreur : Impossible de charger le profil utilisateur.';
           debugPrint('Error: _currentUser is null after Google Sign In process.');
           return false;
        }

        return true;
      }
      return false;
    } catch (e) {
      _error = 'Échec de la connexion Google: ${e.toString()}';
      debugPrint('Google Sign In error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- OTP Logic (Client-Side with EmailJS) ---
  
  String? _generatedOTP;
  String? _otpEmail;
  final EmailService _emailService = EmailService();

  Future<bool> sendOTP(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 1. Generate 6 digit code
      final code = (100000 + DateTime.now().microsecondsSinceEpoch % 900000).toString();
      
      // 2. Store locally (for MVP/Client-side verification)
      _generatedOTP = code;
      _otpEmail = email;
      
      // 3. Send via EmailJS
      final success = await _emailService.sendOTP(email, code);
      
      if (!success) {
        _error = 'Échec de l\'envoi de l\'email. Vérifiez votre connexion.';
      }

      return success;
    } catch (e) {
      _error = 'Erreur lors de l\'envoi du code OTP.';
      debugPrint('Send OTP error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyOTP(String email, String code) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    // Simulate network delay for UX
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      if (_generatedOTP == null || _otpEmail == null) {
        _error = 'Aucun code OTP en attente. Veuillez en redemander un.';
        return false;
      }

      if (_otpEmail != email) {
        _error = 'L\'email ne correspond pas à celui de la demande.';
        return false;
      }

      if (_generatedOTP == code) {
        return true;
      } else {
        _error = 'Code incorrect.';
        return false;
      }
    } catch (e) {
      _error = 'Erreur de vérification.';
      debugPrint('Verify OTP error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Password Reset (Link based instead of OTP for security without backend)
  Future<bool> sendPasswordResetLink(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _auth.sendPasswordResetEmail(email: email);
      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _handleAuthError(e);
      return false;
    } catch (e) {
      _error = 'Erreur inconnue lors de l\'envoi du lien.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Deprecated/Modified to fit interface if needed, but we should use sendPasswordResetLink
  Future<bool> resetPasswordWithOTP(String email, String code, String newPassword) async {
    // Since we removed cloud functions, we can't easily force-set password without old password.
    // Use sendPasswordResetLink flow instead.
    _error = 'Veuillez utiliser le lien de réinitialisation envoyé par email.';
    return false;
  }

  // Update user profile
  Future<bool> updateProfile({
    required String name,
    String? bio,
    String? phoneNumber,
    String? profileImage,
    Map<String, dynamic>? availability,
  }) async {
    if (_currentUser == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedUser = _currentUser!.copyWith(
        name: name,
        bio: bio,
        phoneNumber: phoneNumber,
        profileImage: profileImage,
        availability: availability,
      );

      // Update in Firestore
      await _firestore
          .collection('users')
          .doc(_currentUser!.id)
          .update(updatedUser.toJson());

      _currentUser = updatedUser;
      return true;
    } catch (e) {
      _error = 'Failed to update profile';
      debugPrint('Update profile error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- Measurement Book Logic ---

  // Update a client's measurements (used by tailor or client)
  Future<bool> updateUserMeasurements(String userId, Map<String, dynamic> measurements) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .update({'measurements': measurements});
      
      if (_currentUser?.id == userId) {
        _currentUser = _currentUser!.copyWith(measurements: measurements);
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint('Update measurements error: $e');
      return false;
    }
  }

  // Fetch any user by ID
  Future<User?> fetchUserById(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists && doc.data() != null) {
        return User.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      debugPrint('Fetch user by id error: $e');
      return null;
    }
  }

  // Fetch all clients that have ordered from a specific tailor
  Future<List<User>> fetchTailorClients(String tailorId) async {
    try {
      // 1. Get unique client IDs from orders
      final ordersSnapshot = await _firestore
          .collection('orders')
          .where('tailorId', isEqualTo: tailorId)
          .get();
      
      final clientIds = ordersSnapshot.docs
          .map((doc) => doc.data()['clientId'] as String)
          .toSet() // Unique IDs
          .toList();

      if (clientIds.isEmpty) return [];

      // 2. Fetch user objects for these IDs
      // Firestore 'where in' limit is 30, for MVP it's fine.
      final usersSnapshot = await _firestore
          .collection('users')
          .where('id', whereIn: clientIds)
          .get();

      return usersSnapshot.docs
          .map((doc) => User.fromJson(doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Fetch tailor clients error: $e');
      return [];
    }
  }

  void _handleAuthError(firebase_auth.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        _error = 'Email ou mot de passe incorrect.';
        break;
      case 'email-already-in-use':
        _error = 'Cet email est déjà utilisé.';
        break;
      case 'invalid-email':
        _error = 'Format d\'email invalide.';
        break;
      case 'weak-password':
        _error = 'Le mot de passe est trop faible.';
        break;
      default:
        _error = e.message ?? 'Une erreur est survenue.';
    }
  }

  // Toggle favorite tailor
  Future<void> toggleFavoriteTailor(String tailorId) async {
    if (_currentUser == null) return;
    
    try {
      final List<String> currentFavorites = List.from(_currentUser!.favoriteTailors ?? []);
      
      if (currentFavorites.contains(tailorId)) {
        currentFavorites.remove(tailorId);
      } else {
        currentFavorites.add(tailorId);
      }

      await _firestore.collection('users').doc(_currentUser!.id).update({
        'favoriteTailors': currentFavorites,
      });
      
      _currentUser = _currentUser!.copyWith(favoriteTailors: currentFavorites);
      notifyListeners();
    } catch (e) {
      debugPrint('Toggle favorite tailor error: $e');
    }
  }

  // Update current user (for immediate UI updates without refetching)
  void updateCurrentUser(User updatedUser) {
    _currentUser = updatedUser;
    notifyListeners();
    debugPrint('✅ Current user updated locally');
    
    // Update cache as well
    _localStorage?.saveUser(updatedUser);
    _localStorage?.saveFavorites(updatedUser.favorites ?? []);
  }
}
