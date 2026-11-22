# flutter kit

Everything an agent needs to work with Flutter.

Requires [`sbx`](https://docs.docker.com/ai/sandboxes/) and Docker with Buildx.

## One-time setup (Rancher Desktop)

`sbx` builds kits with an OCI export, which the default `docker` build driver can't do. Use the dockerd (moby) container engine and create a `docker-container` builder:

```sh
docker buildx create --name sbx-builder --driver docker-container --use
docker buildx inspect --bootstrap
```

Remove it later with `docker buildx rm sbx-builder`.

## Create and run a sandbox

From the repository root:

```sh
sbx create copilot --kit ./.sbx/kits/flutter --kit ./.sbx/kits/copilot-settings --name <sandbox-name> .

sbx run --name <sandbox-name>
```

Changed kit files only apply to a new sandbox.

## Verify visually

Inside the sandbox:

```sh
flutter pub get
flutter build web
flutter-visual-check --click Increment --screenshot /tmp/screenshot.png
```

Open the screenshot with the image viewer.
