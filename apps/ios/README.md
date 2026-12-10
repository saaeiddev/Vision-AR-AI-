# VisionAR iOS app

Open `VisionAR.xcodeproj` with Xcode 16 or newer and run the `VisionAR` target on an iOS 17+ simulator or device. Configure `VISIONAR_API_URL` for the Debug configuration to a reachable service URL, then launch the API from `services/api`.

- The scanner requests camera access only when the scanner tab is opened.
- Vision performs throttled, on-device frame classification; the app does not send camera frames continuously.
- ARKit world tracking displays a spatial marker for the point the user taps when the session can resolve a feature point or plane.
- Tap the live view to capture the current frame and choose whether to analyze the selected region.
- Gallery analysis uses PhotosPicker and sends the image only after the Analyze button is tapped.
- API bearer tokens can be saved in Settings and are stored in Keychain. The OpenAI key stays on the server.
- Scan history saves only names, summaries, confidence values, and timestamps in app-local preferences.

This MVP does not yet implement a general component detector or semantic component anchors. The ARKit marker represents the user's selected point, not an AI-identified component. Any hotspot in image analysis comes from the user's selected region. Do not interpret image-level Vision classifications as component localization.
