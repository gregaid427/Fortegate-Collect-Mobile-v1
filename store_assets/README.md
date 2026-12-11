# Fortegate Collect: store assets

The screenshots recreate the app's real screens (same labels, colours and layout) with sample data. They are not raw captures.

## Google Play (`playstore/`)

| Play Console field | File |
|---|---|
| App icon (512×512) | `app_icon_512.png` |
| Feature graphic (1024×500) | `feature_graphic_1024x500.png` |
| Phone screenshots (1080×1920) | `screenshots/01.png` … `06.png` |
| 7-inch tablet screenshots (1080×1920, 9:16) | `tablet_7in/01.png` … `06.png` |
| 10-inch tablet screenshots (1440×2560, 9:16) | `tablet_10in/01.png` … `06.png` |

The tablet screenshots are portrait because the app is locked to portrait. Play needs 9:16 here, so the iPad images (3:4) cannot be reused. To re-render only these: `python3 src/render.py tablet` (add screen numbers, e.g. `tablet 2 4`, for just those).

## App Store (`appstore/`)

| App Store Connect slot | Folder |
|---|---|
| iPhone 6.9" (1320×2868) | `iphone_6.9/` |
| iPhone 6.5" (1284×2778) | `iphone_6.5/` |
| iPad 13" (2064×2752), required because the app supports iPad | `ipad_13/` |

`app_icon_1024.png` is for reference only. App Store Connect takes the icon from the build.

## Listing text

**App name (both stores):** Fortegate Collect

**Play short description (78/80):**
Run field surveys, track responses and redeem points as MoMo, airtime or data.

**App Store subtitle (25/30):** Field surveys and rewards

**App Store promotional text (117/170):**
Track every assigned survey, see the responses left, and turn the points you earn into mobile money, airtime or data.

**App Store keywords (97/100):**
survey,field,auditor,data collection,research,enumerator,points,rewards,momo,airtime,mobile money

**Full description (both stores):**

Fortegate Collect is the field app for Fortegate survey auditors. See the surveys assigned to you, follow each one through to its last response, and earn points you can redeem as mobile money, airtime or data.

What you can do:
• Sign in with your phone number and a one-time code. No passwords to remember.
• See your dashboard at a glance: total, ongoing, completed and new surveys, plus your recent activity.
• Track every survey across the Ongoing, New and Completed tabs, with the responses needed, completed and remaining for each.
• Open a survey and collect responses right in the app.
• Earn points for your work and redeem them as Mobile Money, Mobile Airtime or Mobile Data, sent to the number you choose.
• Keep your profile up to date, including your profile photo.
• Use the app in English or French.

## Before you submit

1. **Reviewer login.** Sign-in needs a phone number and an OTP, so both stores need a test number with a fixed code. Add it under Play Console › App content › App access, and in App Store Connect › App Review Information. Without it the app is likely to be rejected.
2. **Privacy policy URL.** Both stores require one.
3. **Data safety (Play) and App Privacy (Apple).** Declare phone number, name, email, the profile photo the user picks, and the push-notification token (Firebase).
4. **Photo permissions.** This build requests no `READ_MEDIA_*` or storage permissions: the profile photo comes from the system photo picker. If Play Console still shows a "Photo and video permissions" form, remove any older bundle that requested these permissions from every track (production, testing and internal). Do not fill in the form.

## Regenerating the images

Needs Google Chrome and Python with Pillow. Edit `src/shots.html` (copy and sample data), then run:

```
cd store_assets && python3 src/render.py
```
