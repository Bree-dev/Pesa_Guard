# Implementation Plan - Fix Analytics and PIN Lock UI Errors

I will resolve the compilation errors in the `AnalyticsScreen` and `PinLockScreen` components. These errors are primarily due to incorrect property names and invalid widget parameters.

## User Review Required

> [!IMPORTANT]
> - I am correcting a typo in the `AnalyticsScreen` where `CrossAlignment` was used instead of `CrossAxisAlignment`.
> - I am fixing the `PinLockScreen` where `SizedBox` was incorrectly given a `maxWidth` parameter (which it doesn't support). I will replace it with a `ConstrainedBox`.
> - I am maintaining the use of `.withOpacity()` for now to ensure compatibility with your environment, despite the lint warnings.

## Proposed Changes

### [pesaguard]

#### [MODIFY] [analytics_screen.dart](file:///home/bree/Desktop/pesaguard/lib/presentation/screens/analytics_screen.dart)
- Change `CrossAlignment.end` to `CrossAxisAlignment.end` on line 116.

#### [MODIFY] [pin_lock_screen.dart](file:///home/bree/Desktop/pesaguard/lib/presentation/screens/pin_lock_screen.dart)
- Replace `SizedBox(maxWidth: 320, ...)` with `ConstrainedBox(constraints: const BoxConstraints(maxWidth: 320), ...)` on line 157.

## Verification Plan

### Automated Tests
- Run `analyze_file` on both files to confirm the errors are resolved.

### Manual Verification
- Open the Analytics screen and verify that the spending amounts are correctly aligned to the right.
- Open the PIN Lock screen and verify that the keypad layout is properly constrained and centered.
