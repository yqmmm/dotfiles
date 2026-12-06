import { Action, ActionPanel, Color, Icon, List, Toast, showHUD, showToast } from "@raycast/api";
import { useCallback, useEffect, useState } from "react";
import { Device, getInputs, switchInput } from "./audio";

export default function Command() {
  const [devices, setDevices] = useState<Device[]>([]);
  const [current, setCurrent] = useState<string>();
  const [loading, setLoading] = useState(true);
  const [switching, setSwitching] = useState(false);
  const [error, setError] = useState<string>();

  const refresh = useCallback(async () => {
    setLoading(true);
    try {
      const result = await getInputs();
      setDevices(result.devices);
      setCurrent(result.current?.uid);
      setError(undefined);
    } catch (error) {
      const message = error instanceof Error ? error.message : String(error);
      setError(message);
      await showToast({ style: Toast.Style.Failure, title: "Could Not Load Input Devices", message });
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => { void refresh(); }, [refresh]);

  async function select(device: Device) {
    if (switching) return;
    setSwitching(true);
    try {
      await switchInput(device);
      setCurrent(device.uid);
      await showHUD(`Microphone switched to: ${device.name}`);
    } catch (error) {
      await showToast({ style: Toast.Style.Failure, title: "Could Not Switch Input Device", message: error instanceof Error ? error.message : String(error) });
      await refresh();
    } finally {
      setSwitching(false);
    }
  }

  const refreshAction = <Action title="Refresh Devices" icon={Icon.ArrowClockwise} shortcut={{ modifiers: ["cmd"], key: "r" }} onAction={refresh} />;

  return (
    <List isLoading={loading || switching} searchBarPlaceholder="Search microphones or input devices…" navigationTitle="Switch Input Device">
      <List.EmptyView title={error ? "Could Not Load Devices" : "No Input Devices Available"} description={error ?? "Connect a microphone and press ⌘R to refresh"} icon={Icon.Microphone} actions={<ActionPanel>{refreshAction}</ActionPanel>} />
      {devices.map((device) => (
        <List.Item
          key={device.uid}
          title={device.name}
          icon={Icon.Microphone}
          keywords={["mic", "microphone", "input", "麦克风", "输入"]}
          accessories={device.uid === current ? [{ tag: { value: "Current Input", color: Color.Green }, icon: Icon.CheckCircle }] : []}
          actions={<ActionPanel><Action title="Switch to This Microphone" icon={Icon.Microphone} onAction={() => select(device)} />{refreshAction}</ActionPanel>}
        />
      ))}
    </List>
  );
}
