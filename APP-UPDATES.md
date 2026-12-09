# Mandatory app updates

Android and iOS check for updates on startup and whenever the app returns to
the foreground. A confirmed update blocks app screens and shows an **Update now**
button that opens the platform's store. Access resumes once a check confirms the
installed version is current. If the store check is unavailable, the app keeps
any confirmed update requirement for the current session. Desktop and web skip
the check.

- Android uses Google Play's update availability for the installed app. Publish
  a higher Android version code to a track available to the employee's Play
  account. Use a Play-installed build to test the check.
- iOS compares the installed version name with the App Store listing for the
  installed bundle ID. Increase the version name for every release that should
  force an update. Set `APP_STORE_COUNTRY` in `.env` to a storefront where the
  app is available to employees. The default is `us`.

This enforcement applies to app builds containing this feature. Older builds
already installed without the gate cannot be forced by this client change;
enforcing those versions requires a backend version policy as well.

Verification: `flutter test test/update_test.dart`, `flutter analyze`, and
`flutter test`. Before release, test a current and an older installed version
against both real store listings, including opening/returning from the store,
returning while still outdated, an unavailable store, Arabic, dark mode and
large text.
