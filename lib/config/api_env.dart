/// Production server — blackandwhite-system.com/te
const String kDefaultLanHost = 'blackandwhite-system.com';

/// Port 80 via OpenLiteSpeed reverse proxy (HTTP — SSL cert is self-signed on server)
const int kDefaultApiPort = 80;

/// API base path on server (Next.js basePath)
const String kApiBasePath = '/te';

/// HTTP works reliably; HTTPS fails on Android due to self-signed certificate
const bool kUseHttps = false;
