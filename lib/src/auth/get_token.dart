class AccessToken {
  final String accessToken;
  final int expiresIn;
  final String refreshToken;
  final int refreshExpiresIn;
  final List groupIds;
  final String name;
  final String preferred_username;
  final String given_name;
  final String family_name;
  final bool email_verified;
  final String email;

  AccessToken(
      {required this.accessToken,
      required this.expiresIn,
      required this.refreshToken,
      required this.refreshExpiresIn,
        required this.groupIds,
      required this.name,
      required this.preferred_username,
      required this.given_name,
      required this.family_name,
      required this.email_verified,
      required this.email,
      });
}