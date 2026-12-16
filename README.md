# Neuronova Remote Core & OTA Updates (`neuronovaaudiosync2`)

Repository hosting the Neuronova `com.neuronova.core` source modules, smali patches, build scripts, and OTA update manifest (`version.json`).

- **Package Name:** `com.neuronova.core`
- **OTA Manifest:** `version.json`
- **Secret Isolation:** Place local Telegram credentials in gitignored `local_secrets.properties` (see `local_secrets.example.properties`) and signing keys in `keystore/` before running `tools/rebuild_and_install.ps1`.
