# Riders App Deployment Guide

## Environment Configuration

The app supports three environments: development, staging, and production.

### Setting Environment Variables

#### Development
```bash
flutter run --dart-define=FLUTTER_ENV=development --dart-define=API_BASE_URL=http://localhost:3000
```

#### Staging
```bash
flutter run --dart-define=FLUTTER_ENV=staging --dart-define=API_BASE_URL=https://staging-riders-api.moonsun.com/api
```

#### Production
```bash
flutter build apk --release --dart-define=FLUTTER_ENV=production --dart-define=API_BASE_URL=https://riders-api.moonsun.com/api
```

## Security Considerations

### iOS Network Security
- The app only allows insecure HTTP connections to localhost and 127.0.0.1 for development
- All production connections must use HTTPS with TLS 1.2 or higher
- Remove development exception domains before production release

### Production Checklist
- [ ] Update API URLs in environment configuration
- [ ] Ensure all endpoints use HTTPS
- [ ] Remove or disable debug logging
- [ ] Test with production API endpoints
- [ ] Verify all TODO items are completed
- [ ] Run all tests and ensure they pass

## Building for Production

### Android
```bash
flutter build apk --release --dart-define=FLUTTER_ENV=production --dart-define=API_BASE_URL=https://riders-api.moonsun.com/api
```

### iOS
```bash
flutter build ios --release --dart-define=FLUTTER_ENV=production --dart-define=API_BASE_URL=https://riders-api.moonsun.com/api
```

## Testing

### Run all tests
```bash
flutter test
```

### Run with coverage
```bash
flutter test --coverage
```

## Common Issues

1. **Network Connection Fails**: Ensure the API_BASE_URL is correctly set and accessible
2. **Certificate Errors**: Verify HTTPS certificates are valid for production endpoints
3. **Authentication Issues**: Check if stored tokens are valid and not expired

## Environment Variables Reference

| Variable | Description | Default |
|----------|-------------|---------|
| `FLUTTER_ENV` | Environment name (development/staging/production) | development |
| `API_BASE_URL` | Base URL for API endpoints | localhost for dev, production URLs for others |
