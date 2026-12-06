# Audio Input Switcher · Raycast

Search for **Switch Input Device** in Raycast, select a microphone, and press Return to switch. The list marks the current input device and supports search and ⌘R to refresh. A successful switch closes Raycast and displays a confirmation.

The extension changes the default macOS input device only when invoked manually. Applications with their own microphone selection may need to be changed separately.

## Local installation

Requires Raycast, Node.js, and SwitchAudioSource:

```sh
brew install switchaudio-osx
cd "$HOME/.dotfiles/raycast/audio-input-switcher"
npm ci
npm run dev
```

Once imported, stop the development process with Ctrl+C; the command stays installed. To update the extension, run `npm run dev` again. Assign a hotkey in Raycast Settings → Extensions → Switch Input Device.

## Validation

```sh
npm run typecheck
npm run build
```

Device calls use `execFile` arguments without a shell. Before switching, the extension re-reads the connected device ID and then verifies the actual default input.

[Raycast local development and installation](https://developers.raycast.com/basics/create-your-first-extension)
