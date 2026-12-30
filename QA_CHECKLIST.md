# Telead: Day 13 QA Checklist Report

Developer: Malik Azeem | Date: 30 Dec 2026 | Build: Release Candidate
Status: Pass / Partial / Fail / Not tested

## 1. Functional
| # | Test | Status | Notes |
|---|---|---|---|
| F1 | Splash, onboarding, register, login, logout | Partial | Login, logout pass; register, onboarding not tested |
| F2 | Google Sign-In, forgot password / OTP | Partial | Google Sign-In pass; forgot password, OTP not tested |
| F3 | Fill profile, PIN, fingerprint | Not tested | |
| F4 | Home, categories, search, filters | Partial | Home pass; search, filters not tested |
| F5 | Course details, mentor, follow, bookmark add/remove | Partial | Follow, bookmark add pass; remove not tested |
| F6 | Write review (button se screen khulti hai) | Not tested | |
| F7 | Payment, enrollment, transactions, e-receipt | Pass | Simulated payment |
| F8 | My courses, progress, video, certificate PDF | Partial | My courses pass; progress, video, certificate not tested |
| F9 | Chats, AI tutor, calls UI | Partial | Chat, call UI pass (simulated); AI tutor not confirmed |
| F10 | AI recommendations, smart search, summary | Not tested | |
| F11 | Profile edit, photo upload, settings, invite | Fail | Photo upload fails; others not tested |

## 2. Responsive
| # | Test | Status | Notes |
|---|---|---|---|
| R1 | Small phone (360x640), no overflow | Not tested | |
| R2 | Infinix phone | Pass | No overflow on screens checked |
| R3 | Tablet (800x1280) | Not tested | |
| R4 | Large system font | Not tested | |
| R5 | Keyboard open on all forms | Partial | Chat pass; other forms not tested |
| R6 | Landscape video player | Not tested | |

## 3. Security rules
| # | Test | Status | Notes |
|---|---|---|---|
| S1 | Signed out: read denied | Not tested | |
| S2 | User A cannot read user B profile / transactions | Not tested | |
| S3 | App cannot write to courses | Not tested | Rules set write to false |
| S4 | All app flows work after publishing rules | Partial | Follow, bookmark, payment, chat, card pass; review, certificate not tested |

## 4. Offline (airplane mode)
| # | Test | Status | Notes |
|---|---|---|---|
| O1 | Previously opened syllabus visible | Not tested | |
| O2 | Previously loaded messages visible | Pass | |
| O3 | No crash; changes sync after reconnect | Partial | No crash; sync not confirmed |

## 5. Known issues
| Issue | Status |
|---|---|
| Profile photo upload fails (storage object-not-found) | Open |
| Live AI API URL not connected, fallbacks in use | Open |
| Apple Sign-In shows "coming soon" | Open |
| Some Home sections use dummy data | Open |
| Dark Mode shows "Coming soon" | Open |
| Write Review photo/video upload not built | Open |
| Release APK built (59.8MB), not yet tested on phone | Open |
| Release APK built (59.8MB), not yet tested on phone | Open |
