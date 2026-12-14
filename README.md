# Hotel Reservation App

![Flutter CI](https://github.com/CheezyChillz/TMA3084_G02_102578_-Hotel_Reservation_App/actions/workflows/ci.yml/badge.svg)


## Release Workflow (v1.0.0)

Push a semantic tag such as v1.0.0 (git tag v1.0.0 && git push origin v1.0.0) after tests pass to trigger the GitHub Actions release job.
Configure KEYSTORE_BASE64, STORE_PASSWORD, KEY_PASSWORD, KEY_ALIAS, and MAPTILER_URL_TEMPLATE in repository Actions secrets (never commit keys or .env).
Once the workflow succeeds, download the signed APK and AAB artifacts from the GitHub Releases page under v1.0.0.