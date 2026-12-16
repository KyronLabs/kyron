// lib/models/profile_model.dart

import 'current_user.dart';

/// A profile, as GET /profile/me and GET /profile/:username return it.
///
/// The old shape carried badges, verification, a socials list and separate
/// reply, media and like counts. The API knows none of those, so every one of
/// them had to be invented -- and it was: `ProfileModel.mock()` and a
/// `_fetchProfileByDid` that derived follower counts from `did.hashCode`. A
/// field only exists here once the server can answer for it.
class ProfileModel {
  final String id;
  final String? name;
  final String? username;
  final String? did;
  final String? avatarUrl;
  final String? coverUrl;
  final String? bio;
  final String? location;

  /// ISO 3166-1 code, or null. Shown in place of [location], which was
  /// free text and is no longer edited.
  final String? country;
  final String? website;
  final int followers;
  final int following;
  final int posts;

  /// Somebody on the Kyron team checked it is who it says it is.
  final bool verified;

  /// When this account joined, from /profile/me. The profile card shows it;
  /// /profile/:username does not say it yet.
  final DateTime? createdAt;

  /// Where this account falls in the order people joined: 1 for whoever has
  /// been here longest. Also only on /profile/me.
  final int? memberNumber;

  /// Whether the viewer follows this account. Always false on your own.
  final bool isFollowing;

  final bool isOwnProfile;

  const ProfileModel({
    required this.id,
    this.name,
    this.username,
    this.did,
    this.avatarUrl,
    this.coverUrl,
    this.bio,
    this.location,
    this.country,
    this.website,
    required this.followers,
    required this.following,
    required this.posts,
    this.verified = false,
    this.createdAt,
    this.memberNumber,
    this.isFollowing = false,
    this.isOwnProfile = false,
  });

  factory ProfileModel.fromJson(
    Map<String, dynamic> json, {
    bool isOwnProfile = false,
  }) {
    final user = _map(json['user']);
    final profile = _map(json['profile']);
    final stats = _map(json['stats']);

    return ProfileModel(
      id: user['id'] as String? ?? '',
      name: user['name'] as String?,
      username: user['username'] as String?,
      did: user['did'] as String?,
      avatarUrl: profile['avatarUrl'] as String?,
      coverUrl: profile['coverUrl'] as String?,
      bio: profile['bio'] as String?,
      location: profile['location'] as String?,
      country: profile['country'] as String?,
      website: profile['website'] as String?,
      followers: _int(stats['followers']),
      following: _int(stats['following']),
      posts: _int(stats['posts']),
      verified: user['verified'] == true,
      createdAt: user['createdAt'] is String
          ? DateTime.tryParse(user['createdAt'] as String)
          : null,
      memberNumber:
          stats['memberNumber'] is int ? stats['memberNumber'] as int : null,
      isFollowing: stats['isFollowing'] == true,
      isOwnProfile: isOwnProfile,
    );
  }

  /// Your own profile, from the response the drawer and top bar already hold.
  ///
  /// Saves a second round trip when you open your profile from the app shell:
  /// /profile/me has been read by then, and it carries the same fields.
  factory ProfileModel.fromCurrentUser(CurrentUser user) => ProfileModel(
        id: user.id,
        name: user.name,
        username: user.username,
        did: user.did,
        avatarUrl: user.avatarUrl,
        coverUrl: user.coverUrl,
        bio: user.bio,
        location: user.location,
        country: user.country,
        website: user.website,
        followers: user.followers,
        following: user.following,
        posts: user.posts,
        verified: user.verified,
        createdAt: user.createdAt,
        memberNumber: user.memberNumber,
        isOwnProfile: true,
      );

  ProfileModel copyWith({
    int? followers,
    bool? isFollowing,
    bool? isOwnProfile,
  }) {
    return ProfileModel(
      id: id,
      name: name,
      username: username,
      did: did,
      avatarUrl: avatarUrl,
      coverUrl: coverUrl,
      bio: bio,
      location: location,
      country: country,
      website: website,
      followers: followers ?? this.followers,
      following: following,
      posts: posts,
      verified: verified,
      createdAt: createdAt,
      memberNumber: memberNumber,
      isFollowing: isFollowing ?? this.isFollowing,
      isOwnProfile: isOwnProfile ?? this.isOwnProfile,
    );
  }

  /// What to put above the profile. Falls back through name, then handle --
  /// never to a placeholder, which is what made a real account look like
  /// filler everywhere else in the app.
  String get displayName {
    final n = name?.trim();
    if (n != null && n.isNotEmpty) return n;
    final u = username?.trim();
    if (u != null && u.isNotEmpty) return u;
    return isOwnProfile ? 'Your account' : 'Someone on Kyron';
  }

  /// The @handle, or null when the account has not set one yet.
  String? get handle {
    final u = username?.trim();
    return (u == null || u.isEmpty) ? null : '@$u';
  }

  static Map<String, dynamic> _map(Object? value) =>
      value is Map<String, dynamic> ? value : const <String, dynamic>{};

  static int _int(Object? value) => value is num ? value.toInt() : 0;
}
