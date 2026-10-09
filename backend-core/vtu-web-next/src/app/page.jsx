import { LandingPage } from '@/components/landing-page';

export const metadata = {
  title: `${process.env.NEXT_PUBLIC_APP_NAME || 'Kulloma Data'}`,
  description: 'Fast, reliable VTU payments for data, airtime, wallet funding, and everyday utility services.',
  alternates: {
    canonical: 'https://axisvtu.com',
  },
  openGraph: {
    title: `${process.env.NEXT_PUBLIC_APP_NAME || 'Kulloma Data'}`,
    description: `${process.env.NEXT_PUBLIC_APP_NAME || 'Kulloma Data'} helps users buy data, buy airtime, fund wallets, and track transactions from one secure workspace.`,
    url: 'https://axisvtu.com',
    siteName: `${process.env.NEXT_PUBLIC_APP_NAME || 'Kulloma Data'}`,
    type: 'website',
  },
};

export default function Page() {
  return <LandingPage />;
}
