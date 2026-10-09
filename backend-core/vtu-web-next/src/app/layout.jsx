import './globals.css';
import { LegacyCacheCleanup } from '@/components/legacy-cache-cleanup';

export const metadata = {
  title: {
    default: `${process.env.NEXT_PUBLIC_APP_NAME || 'Kulloma Data'}`,
    template: `%s | ${process.env.NEXT_PUBLIC_APP_NAME || 'Kulloma Data'}`,
  },
  description: `Premium fintech dashboard for ${process.env.NEXT_PUBLIC_APP_NAME || 'Kulloma Data'}`,
  applicationName: `${process.env.NEXT_PUBLIC_APP_NAME || 'Kulloma Data'}`,
  metadataBase: new URL('https://axisvtu.com'),
  icons: {
    icon: '/brand/KullomaData.jpeg',
    shortcut: '/brand/KullomaData.jpeg',
    apple: '/brand/KullomaData.jpeg',
  },
};

export default function RootLayout({ children }) {
  const themeScript = `
    (() => {
      try {
        const saved = localStorage.getItem('axis-theme');
        const prefersDark = window.matchMedia('(prefers-color-scheme: dark)').matches;
        const theme = saved || (prefersDark ? 'dark' : 'light');
        document.documentElement.classList.remove('light', 'dark');
        document.documentElement.classList.add(theme);
      } catch {
        document.documentElement.classList.add('light');
      }
    })();
  `;

  return (
    <html lang="en" suppressHydrationWarning>
      <head>
        <script dangerouslySetInnerHTML={{ __html: themeScript }} />
      </head>
      <body className="antialiased">
        <LegacyCacheCleanup />
        {children}
      </body>
    </html>
  );
}
