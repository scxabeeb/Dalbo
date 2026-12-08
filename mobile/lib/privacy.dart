import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Privacy & support')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          "Information you provide",
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Text(
          "We collect your name, email, account identifier and password credentials when you register. You may provide a professional profile, phone number, service description, address, city, requested time, optional job photo, messages and reviews. Passwords are stored as one-way hashes. If you choose an available social sign-in provider, we receive the provider's account identifier, name and email after your authorization.",
        ),
        const SizedBox(height: 24),
        Text(
          "How the service works",
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Text(
          "CTC DALBO receives service requests and assigns a professional. Customers cannot contact a professional through the service before assignment. The assigned customer and professional can access the job details and communicate; administrators can coordinate requests, review reports and manage accounts. Providing a professional phone number allows assigned customers and administrators to view it.",
        ),
        const SizedBox(height: 24),
        Text(
          "Payments",
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Text(
          "Administrators may issue service invoices and record payments received externally, including method, amount, date and transaction reference. Customers can see their invoice and receipts. The app does not collect card numbers, security codes, bank passwords or mobile-money PINs, and does not initiate charges. Agree the service price with CTC DALBO before work begins.",
        ),
        const SizedBox(height: 24),
        Text(
          "Why we use and share information",
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Text(
          "We use information to provide accounts, assign and track jobs, support messages, record receipts, respond to support requests and prevent abuse. Our hosting providers process service data to run the platform. Relevant job information is shared with the assigned professional. We do not sell personal information or use it for advertising tracking. The app does not request access to your contacts or track your GPS location.",
        ),
        const SizedBox(height: 24),
        Text(
          "Photos and device storage",
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Text(
          "You choose whether to attach a job photo using the system photo picker. We use it only to understand and fulfill your request. The app stores authentication credentials in protected device storage. Technical security and operational logs may be processed by hosting providers.",
        ),
        const SizedBox(height: 24),
        Text(
          "Retention and account deletion",
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Text(
          "You can permanently delete your account in the app under Account \u2192 Delete my account. Email/password accounts require the current password and a confirmation. Deletion removes your personal profile information, addresses, job photos and messages you sent; active requests are cancelled, and sign-in access is revoked. Limited invoice, payment and audit records may be retained where needed for outstanding transactions and legal obligations. Backups can retain copies until they expire. For access, correction or deletion assistance, contact support. If you used a social account, you can also manage the app's permissions in that provider's account settings.",
        ),
        const SizedBox(height: 24),
        Text(
          "Service terms and safety",
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Text(
          "Provide accurate information and use the service lawfully. Do not send abusive, harmful, fraudulent or unsolicited content. You can report or block another user from the app; administrators review reports and may suspend professional profiles. Profile approval is an administrative check and does not certify licensing or qualifications. Discuss relevant qualifications, scope and pricing with the service team before work begins.",
        ),
        const SizedBox(height: 24),
        Text(
          "Support and privacy contact",
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Text(
          "Email scxabeeb@gmail.com or call +252 90 779 3093 for service questions, safety reports and privacy requests.",
        ),
        const SizedBox(height: 24),
        TextButton(
          onPressed: () => launchUrl(
            Uri.parse('https://ctcdalbo.capitaltransportco.com/Privacy'),
            mode: LaunchMode.externalApplication,
          ),
          child: const Text('View current privacy policy'),
        ),
        TextButton(
          onPressed: () => launchUrl(Uri.parse('mailto:scxabeeb@gmail.com')),
          child: const Text('Email support'),
        ),
        TextButton(
          onPressed: () => launchUrl(Uri.parse('tel:+252907793093')),
          child: const Text('Call support'),
        ),
      ],
    ),
  );
}
