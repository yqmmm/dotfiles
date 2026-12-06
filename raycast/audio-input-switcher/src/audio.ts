import { execFile } from "node:child_process";
import { access } from "node:fs/promises";
import { constants } from "node:fs";
import { promisify } from "node:util";

const exec = promisify(execFile);
export type Device = { name: string; id: string; uid: string; type: string };

async function binary(): Promise<string> {
  for (const path of ["/opt/homebrew/bin/SwitchAudioSource", "/usr/local/bin/SwitchAudioSource"]) {
    try {
      await access(path, constants.X_OK);
      return path;
    } catch { /* Try the other Homebrew prefix. */ }
  }
  throw new Error("Run brew install switchaudio-osx in Terminal first");
}

async function run(args: string[]): Promise<string> {
  const { stdout } = await exec(await binary(), args, { timeout: 5000 });
  return stdout.trim();
}

function parseDevices(text: string): Device[] {
  if (!text) return [];
  return text.split(/\r?\n/).filter(Boolean).map((line) => {
    const value = JSON.parse(line);
    if (typeof value.name !== "string" || typeof value.uid !== "string" || value.type !== "input") {
      throw new Error("Unrecognized input device data. Refresh and try again.");
    }
    return value as Device;
  });
}

export async function getInputs(): Promise<{ devices: Device[]; current?: Device }> {
  const [all, current] = await Promise.all([
    run(["-a", "-t", "input", "-f", "json"]),
    run(["-c", "-t", "input", "-f", "json"]),
  ]);
  return { devices: parseDevices(all), current: parseDevices(current)[0] };
}

export async function switchInput(device: Device): Promise<void> {
  // Re-read IDs to handle devices reconnecting while the list is open.
  const { devices } = await getInputs();
  const connected = devices.find((item) => item.uid === device.uid);
  if (!connected) throw new Error("Device disconnected. Refresh the list and select it again.");
  await run(["-t", "input", "-i", connected.id]);
  const { current } = await getInputs();
  if (current?.uid !== device.uid) throw new Error("The system did not switch input devices. Please try again.");
}
