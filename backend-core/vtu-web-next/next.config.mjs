/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  output: 'standalone',
  images: {
    remotePatterns: [
      {
        protocol: 'https',
        hostname: '**',
      },
      {
        protocol: 'http',
        hostname: '**',
      },
    ],
  },
  async redirects() {
    return [
      { source: '/app', destination: '/dashboard', permanent: true },
      { source: '/app/login', destination: '/login', permanent: true },
      { source: '/app/register', destination: '/register', permanent: true },
      { source: '/app/wallet', destination: '/wallet', permanent: true },
      { source: '/app/services', destination: '/services', permanent: true },
      { source: '/app/data', destination: '/buy-data', permanent: true },
      { source: '/app/airtime', destination: '/airtime', permanent: true },
      { source: '/app/electricity', destination: '/electricity', permanent: true },
      { source: '/app/cable', destination: '/cable-tv', permanent: true },
      { source: '/app/cable-tv', destination: '/cable-tv', permanent: true },
      { source: '/app/exam', destination: '/exam-pins', permanent: true },
      { source: '/app/exam-pins', destination: '/exam-pins', permanent: true },
      { source: '/app/history', destination: '/history', permanent: true },
      { source: '/app/profile', destination: '/profile', permanent: true },
      { source: '/app/referrals', destination: '/referrals', permanent: true },
      { source: '/data', destination: '/buy-data', permanent: true },
      { source: '/cable', destination: '/cable-tv', permanent: true },
      { source: '/exam', destination: '/exam-pins', permanent: true },
      { source: '/transactions', destination: '/history', permanent: true },
    ];
  },
  async rewrites() {
    const apiBase = process.env.NEXT_PUBLIC_API_BASE || 'https://api.kullomadata.com/api/v1';
    const baseUrl = apiBase.replace('/api/v1', '');
    
    return [
      {
        source: '/api/v1/:path*',
        destination: `${apiBase}/:path*`,
      },
      {
        source: '/healthz',
        destination: `${baseUrl}/healthz`,
      },
      {
        source: '/readyz',
        destination: `${baseUrl}/readyz`,
      },
    ];
  },
};

export default nextConfig;
