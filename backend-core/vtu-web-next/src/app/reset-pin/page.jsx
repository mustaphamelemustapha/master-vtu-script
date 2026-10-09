import { Suspense } from 'react';
import { ResetPinPage } from '@/components/reset-pin-page';

export const metadata = {
  title: `Reset Transaction PIN | ${process.env.NEXT_PUBLIC_APP_NAME || 'Kulloma Data'}`,
  description: `Create a new transaction PIN for your ${process.env.NEXT_PUBLIC_APP_NAME || 'Kulloma Data'} account.`,
};

export default function Page() {
  return (
    <Suspense fallback={<div className="min-h-screen bg-background" />}>
      <ResetPinPage />
    </Suspense>
  );
}
