# Testbor Login (Flutter)

## Setup (FVM 3.38.5)
1. Install FVM if needed.
2. From the project root:

```bash
fvm use 3.38.5
fvm flutter pub get
fvm flutter run
```

## How To Run
- Ensure a device or simulator is running.
- Run `fvm flutter run`.

## Auth Flow
1. App bootstrap checks for a stored **user access token** and verifies its expiry.
2. If valid, go to Home and load profile.
3. If not, go to Phone page.
4. Phone page requests OTP:
   - If no anonymous token (or expired), request anonymous token first.
   - Send OTP mutation with `Authorization: Bearer <anonymous_access_token>`.
5. OTP page logs in with phone + pin code and stores user tokens.
6. Home page fetches profile using `Authorization: Bearer <user_access_token>`.

## Token Handling Strategy
- Both access and refresh tokens are saved in `flutter_secure_storage`.
- JWT `exp` is decoded locally and saved as an ISO-8601 timestamp for:
  - anonymous access + refresh
  - user access + refresh
- Before any authorized request, the access token expiry is checked.

### Refresh Fallback Policy
- The task did not provide a refresh mutation and we **do not invent one**.
- If a user access token is expired, the app clears the user tokens and forces re-login.
- If a refresh mutation is later discovered, it can be added safely in the auth repository.

## Troubleshooting
- **GraphQL errors**: All `errors` are treated as failures even if `data` is present.
- **Invalid phone/pin**: Simple validators require digits (phone allows optional `+`).
- **Session expired**: Use the logout button and re-login.
