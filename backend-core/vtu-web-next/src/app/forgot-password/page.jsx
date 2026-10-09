import { ForgotPasswordPage } from '@/components/forgot-password-page';

export const metadata = {
  title: `Forgot Password | ${process.env.NEXT_PUBLIC_APP_NAME || 'Kulloma Data'}`,
  description: `Reset your ${process.env.NEXT_PUBLIC_APP_NAME || 'Kulloma Data'} password.`,
};

export default function Page() {
  return <ForgotPasswordPage />;
}
