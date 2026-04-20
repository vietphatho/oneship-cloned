# oneship-mobile

# Project rules

1. icon: 
    - Folder: assets/icons/
    - Naming format: ic_xxx
    - Extension: svg
2. image:
    - Folder: assets/images/
    - Extension: png, jpg, gif, ...

# Config vscode launch.json

{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "development",
            "request": "launch",
            "type": "dart",
            "flutterMode": "debug",
            "args": [
                // "--flavor",
                // "dev",
                "--dart-define=FLAVOR=dev"
            ]
        },
        {
            "name": "production",
            "request": "launch",
            "type": "dart",
            "flutterMode": "debug",
            "args": [
                // "--flavor",
                // "prod",
                "--dart-define=FLAVOR=prod"
            ]
        }
    ]
}

# Login and test FCM

gcloud auth application-default login
gcloud auth application-default print-access-token

# Generate code

dart run build_runner build --delete-conflicting-outputs

# Before run iOS - generated xcconfig

- dev: 
    bash scripts/generate_xcconfig.sh dev
- prod: 
    bash scripts/generate_xcconfig.sh prod

# Build apk release

1. dev enviroment

flutter build apk \
  --release \
  --dart-define=FLAVOR=dev \
  --split-per-abi \
  --obfuscate \
  --split-debug-info=build/debug-info \
  --tree-shake-icons \
  -PFLAVOR=dev

2. production enviroment

flutter build apk \
  --release \
  --dart-define=FLAVOR=prod \
  --split-per-abi \
  --obfuscate \
  --split-debug-info=build/debug-info \
  --tree-shake-icons \
  -PFLAVOR=prod
