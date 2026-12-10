# Android implementation status

Android is an explicitly separate native client target, but no Android implementation is included in this first iOS-first slice. The repository's API contracts are platform-neutral in `packages/shared-types/openapi.yaml`.

The planned native implementation uses Kotlin, Jetpack Compose, CameraX, ML Kit or a custom on-device detection model, and ARCore. ARCore must be availability-checked on each device; it is available only on qualified devices. The general object/component detection model still needs to be selected and evaluated before the Android client can place component markers.

There is no Android SDK or Gradle installation in the current workspace environment, so adding unbuildable UI scaffolding would not constitute a working Android deliverable. See [architecture status](../../docs/ARCHITECTURE.md) and [testing limitations](../../docs/TESTING.md).
