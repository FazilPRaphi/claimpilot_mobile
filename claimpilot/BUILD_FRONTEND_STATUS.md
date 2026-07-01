# ClaimPilot Frontend Build Status

## Overview

This document summarizes the frontend development completed so far for the ClaimPilot mobile application. The implementation currently covers the core app shell, authentication flow, claims lifecycle, document upload and OCR workflow, AI analysis experience, and supporting shared UI infrastructure.

The frontend is built with Flutter and Dart, using Riverpod for state management, GoRouter for navigation, Dio for API networking, and Flutter Secure Storage for token persistence.

---

## 1. Architecture Summary

### Tech Stack
- Flutter + Dart
- Riverpod for state and async data handling
- GoRouter for route-based navigation
- Dio for HTTP client integration
- Flutter Secure Storage for secure token storage
- Image Picker and File Picker for document intake
- Google Fonts for typography
- Material 3-based custom theme system

### Project Structure
The app is organized in a feature-first structure:
- lib/main.dart — app entry point
- lib/core/ — shared infrastructure such as routing, API client, secure storage, and theme
- lib/features/ — feature-specific screens and providers
- lib/shared/ — reusable models, widgets, and design components

This structure supports future growth and keeps UI, state, and API integration separated cleanly.

---

## 2. App Foundation

### Application Bootstrap
The app entry point initializes Flutter bindings and wraps the app in a Riverpod provider scope.

Implemented pieces:
- ProviderScope initialization
- MaterialApp.router setup
- App theme injection
- Router-based navigation startup

### Theme System
A shared app theme layer is implemented and used across the app.

Included features:
- Material 3 styling
- Custom primary and accent colors
- Rounded card and button styling
- Consistent typography via Google Fonts
- Reusable input field and button themes

This provides a consistent and polished UI foundation for the rest of the experience.

---

## 3. Navigation and Routing

### Router Setup
Navigation is centralized through GoRouter and mapped to feature routes.

Implemented routes include:
- /splash
- /login
- /register
- /dashboard
- /claims
- /claims/:id
- /ocr/:docId
- /analysis/:claimId
- /profile

### Auth-based Redirects
The router includes logic to redirect users based on authentication state.

Current behavior:
- Initial app load shows splash screen while auth status is checked
- Unauthenticated users are redirected to login
- Authenticated users are redirected to the dashboard
- Login/register routes are bypassed for logged-in users

This gives the app a robust first-run and session flow.

---

## 4. Authentication Flow

### Implemented Authentication Screens
The frontend currently includes:
- Splash screen
- Login screen
- Register screen

### State Management
Authentication is handled through a Riverpod-based auth provider.

Implemented capabilities:
- Auto-check for existing session on app startup
- Login with email and password
- Register a new account
- Logout and session clearing
- Secure storage of access and refresh tokens
- Redirects triggered by auth state changes

### Security and Session Handling
The app stores auth tokens in secure storage and attaches them to API requests automatically through the networking layer.

This ensures the app can maintain session continuity without exposing tokens in plain storage.

---

## 5. Dashboard Experience

### Dashboard Screen
A functional dashboard screen is implemented and displays:
- A welcome greeting based on the signed-in user
- Summary metric cards for claims, analyzed claims, and pending documents
- Quick actions for creating a claim or viewing all claims
- A recent claims list with status and date details

### Dashboard Features
- Pull-to-refresh support
- Dynamic metrics calculated from live claim data
- New claim creation dialog
- Direct navigation to claim detail and claims list screens

This screen acts as the main entry point for the user workflow and provides immediate visibility into claim progress.

---

## 6. Claims Management

### Claims List Screen
The claims list screen provides a complete list-based experience for claim browsing.

Implemented features:
- Fetch and display claims from the backend
- Search claims by title, claim number, or type
- Pull-to-refresh
- Delete claim with confirmation dialog
- Navigation into claim detail view
- Create claim from a modal form

### Claim Detail Screen
The claim detail screen is one of the most feature-rich screens in the app.

Implemented capabilities:
- Display claim header and metadata
- Show processing stage indicator
- Render AI analysis preview when available
- List supporting documents attached to the claim
- Upload new documents using camera, gallery, or PDF picker
- Trigger OCR extraction for uploaded documents
- Trigger AI analysis for the claim
- Generate temporary document download links
- Delete uploaded documents

### Claims State Layer
Claims are managed through Riverpod async providers.

Supported operations:
- Fetch all claims
- Fetch a single claim detail
- Create a new claim
- Update existing claim data
- Delete claim
- Refresh state after mutations

This gives the frontend a robust and reactive claims workflow.

---

## 7. Document Upload and OCR Workflow

### Document Intake
Users can attach supported files directly from the claim detail screen.

Supported input types:
- Camera capture
- Gallery image selection
- PDF upload

### Document Provider
A dedicated documents provider manages document-related API communication.

Implemented operations:
- List documents for a claim
- Upload a document
- Delete a document
- Generate a signed download URL
- Trigger OCR extraction

### OCR Experience
The app includes an OCR results screen to display extracted text.

Features include:
- Display document metadata
- Show OCR confidence scores when available
- Render extracted text in a readable format
- Copy extracted text to clipboard
- Refresh OCR details

This is a strong foundation for the document-to-insight processing pipeline.

---

## 8. AI Analysis Experience

### AI Analysis Screen
The app includes a dedicated AI analysis report screen.

Displayed information includes:
- Readiness score gauge
- Missing information checklist
- AI-generated summary
- Extracted structured data fields

### Analysis Integration
A dedicated analysis provider connects the frontend to backend analysis endpoints.

Implemented behavior:
- Send a claim for AI analysis
- Refresh claim and claims state after analysis completes
- Show success or failure messaging
- Navigate to the full analysis report from claim detail

This creates a meaningful end-to-end AI-driven claims review journey.

---

## 9. Shared UI Components

The app includes reusable shared widgets to keep the UI consistent.

Implemented widgets:
- AppButton — reusable button component with loading and outlined states
- AppCard — card wrapper for consistent spacing and visuals
- AppTextField — styled form field component
- LoadingIndicator — consistent loading state UI
- StatusChip — status visual indicators for claims and documents

These components reduce duplication and simplify future screen development.

---

## 10. Data Models

The frontend has strongly typed model classes for the major backend entities.

Implemented models include:
- ClaimModel
- StructuredClaimData
- DocumentModel
- UserModel
- AuthSession
- ApiResponse
- AIAnalysisResponsePayload / AIAnalysisModel

These models help align the mobile client with backend responses and reduce brittle parsing logic.

---

## 11. API Integration Layer

### HTTP Client
The API layer uses a centralized Dio-based client with interceptors.

Implemented features:
- Base URL configuration via app config
- Automatic JWT injection into request headers
- Centralized error handling
- Debug logging in development mode
- Friendly exception mapping for network and backend errors

### Secure Token Handling
The app uses secure storage so session tokens are not exposed through normal persistence methods.

This creates a proper mobile-ready auth integration layer.

---

## 12. Current Frontend Status

### Completed
- Full app shell and routing framework
- Authentication flow with secure session persistence
- Dashboard experience
- Claims list and claim detail workflow
- Document upload and management
- OCR results viewing
- AI analysis report experience
- Reusable design system components
- Backend-connected state management layer

### Functional Maturity
The frontend is no longer a skeleton. It has a complete user experience path for:
1. Signing in or registering
2. Creating a claim
3. Uploading documents
4. Running OCR
5. Running AI analysis
6. Reviewing results and readiness status

---

## 13. Gaps and Next Improvements

While the frontend is fairly well developed, a handful of improvements would make it production-ready:
- Add stronger loading/error states for every async action
- Improve offline handling and retry UX
- Add unit/widget tests for core screens and providers
- Add better image/document preview experience
- Improve analytics and user feedback flows
- Add profile editing and settings polish
- Add deeper form validation and error messaging consistency

---

## 14. Summary

The frontend work completed so far represents a substantial and functional MVP for the ClaimPilot mobile application. The app already includes the major user journeys needed for claim intake, OCR processing, AI evaluation, and result review.

The current implementation is well-structured for continued development and is suitable as a strong foundation for further refinement, testing, and product hardening.
