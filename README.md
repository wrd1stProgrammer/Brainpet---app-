# BrainLock

Initial iOS project scaffold for `BrainLock`.

Current scope:
- Xcode project creation only
- Clean folder structure for future features
- Minimal compile entry files required by the app target

Intentionally not added yet:
- Widget target
- Login/auth flow
- Subscription/paywall flow
- Onboarding flow
- Character image assets
- Screen Time / FamilyControls core logic

## Structure

```text
BrainLock/
├── BrainLock.xcodeproj
├── BrainLock
│   ├── App
│   ├── Core
│   ├── Features
│   ├── Shared
│   ├── Resources
│   └── Supporting
├── Config
├── Docs
├── Scripts
└── Tests
```

## Folder intent

- `BrainLock/App`: app entry, scene wiring, app-level composition
- `BrainLock/Core`: shared domain models, services, utilities, extensions
- `BrainLock/Features`: feature modules such as Home, Lock Session, Settings
- `BrainLock/Shared`: reusable UI components and theme tokens
- `BrainLock/Resources`: assets, preview assets, future localizable resources
- `BrainLock/Supporting`: entitlements, plist fragments, target-specific support files if needed later
- `Config`: `xcconfig` build settings by configuration
- `Docs`: product and technical notes
- `Scripts`: helper scripts for local automation
- `Tests`: unit/UI test source folders reserved for later target setup
