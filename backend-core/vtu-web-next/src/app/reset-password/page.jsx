import { Suspense } from 'react';
import { ResetPasswordPage } from '@/components/reset-password-page';

export const metadata = {
  title: `Reset Password | ${process.env.NEXT_PUBLIC_APP_NAME || 'Kulloma Data'}`,
  description: `Create a new password for your ${process.env.NEXT_PUBLIC_APP_NAME || 'Kulloma Data'} account.`,
};

export default function Page() {
  return (
    <Suspense fallback={<div className="min-h-screen bg-background" />}>
      <ResetPasswordPage />
    </Suspense>
  );
}
