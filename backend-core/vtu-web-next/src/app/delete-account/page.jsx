'use client';

import React from 'react';
import { getActiveBrand } from '../../lib/brand';

export default function DeleteAccountPage() {
  const brand = getActiveBrand();

  return (
    <main className="max-w-3xl mx-auto px-6 py-12 font-sans text-slate-800 dark:text-slate-200">
      <div className="border-b border-slate-200 dark:border-slate-800 pb-6 mb-8">
        <h1 className="text-3xl font-black text-slate-900 dark:text-white">
          Delete Your {brand.name} Account
        </h1>
        <p className="text-sm text-slate-500 dark:text-slate-400 mt-2">
          Account &amp; Personal Data Deletion Request
        </p>
      </div>

      <section className="mb-8 space-y-4">
        <h2 className="text-xl font-bold text-slate-900 dark:text-slate-100">
          Option 1: Delete Directly Inside the App
        </h2>
        <ol className="list-decimal ml-6 space-y-2 text-slate-700 dark:text-slate-300">
          <li>Open the <strong>{brand.name}</strong> mobile app or web dashboard and sign in.</li>
          <li>Go to <strong>Profile &rarr; Settings &rarr; Delete Account</strong>.</li>
          <li>Confirm with your 4-digit transaction PIN or password to permanently delete your account.</li>
        </ol>
      </section>

      <section className="mb-8 space-y-4">
        <h2 className="text-xl font-bold text-slate-900 dark:text-slate-100">
          Option 2: Request Deletion via Support
        </h2>
        <p className="leading-relaxed text-slate-700 dark:text-slate-300">
          If you can no longer access your account, send an email from your registered email address to{' '}
          <a
            href={`mailto:${brand.supportEmail}?subject=Account%20Deletion%20Request`}
            className="font-semibold underline text-cyan-600 dark:text-cyan-400"
          >
            {brand.supportEmail}
          </a>{' '}
          with the subject <strong>&quot;Account Deletion Request&quot;</strong> and include your registered phone number.
          Requests are verified and processed within 7 business days.
        </p>
      </section>

      <section className="rounded-xl border border-slate-200 dark:border-slate-800 bg-slate-50 dark:bg-slate-900/50 p-6 space-y-3">
        <h2 className="text-lg font-bold text-slate-900 dark:text-slate-100">
          What Data Is Deleted vs. Retained
        </h2>
        <ul className="list-disc ml-6 space-y-2 text-sm text-slate-700 dark:text-slate-300">
          <li>
            <strong>Deleted immediately:</strong> Profile information (name, email, phone number), saved beneficiaries,
            push notification tokens, and active login sessions.
          </li>
          <li>
            <strong>Retained for legal &amp; financial compliance:</strong> Historical payment, wallet ledger, and VTU
            transaction records may be retained for up to 5 years where required by Nigerian financial and tax regulations.
          </li>
        </ul>
      </section>
    </main>
  );
}
