#!/usr/bin/env -S bun run --

import { styleText } from "node:util";
import {
  argument,
  message,
  object,
  option,
  optional,
  string,
} from "@optique/core";
import { runAsync } from "@optique/run";
import {
  type Display,
  getAllDevices,
  getByName,
  getMain,
  ResolutionInfo,
  type VirtualScreen,
} from "betterdisplaycli";
import { withSuggestions } from "optique-helpers";
import { PrintableShellCommand } from "printable-shell-command";
import { byOption } from "../lib/optique.ts";
import { STUDIO_DISPLAY_XDR } from "./common/index.ts";

let allDevicesCachedPromise: Promise<(Display | VirtualScreen)[]> | undefined;
function allDevicesListCached() {
  // biome-ignore lint/suspicious/noAssignInExpressions: TODO: https://github.com/biomejs/biome/discussions/7592
  return (allDevicesCachedPromise ??= getAllDevices({
    ignoreDisplayGroups: true,
    quiet: true,
  }));
}

// Note: this implementation assumes that we are in a short-running process. If
// we are not, then we should not cache for the whole process lifetime.
export async function allDevices(): Promise<{
  [name: string]: Display | VirtualScreen;
}> {
  return Object.fromEntries(
    (await allDevicesListCached()).map((device) => [device.info.name, device]),
  );
}

// Note: this implementation assumes that we are in a short-running process. If
// we are not, then we should not cache for the whole process lifetime.
export async function allDeviceNames(): Promise<string[]> {
  return (await allDevicesListCached()).map((device) => device.info.name);
}

function parseArgs() {
  return runAsync(
    object({
      detach: option("--detach", {
        description: message`Detach the process used to toggle HiDPI instead of waiting..`,
      }),
      displayName: optional(
        argument(
          withSuggestions(string({ metavar: "DISPLAY_NAME" }), allDeviceNames),
        ),
      ),
    }),
    byOption(),
  );
}

async function getHostname() {
  return (
    await new PrintableShellCommand("hostname", []).text({
      trimTrailingNewlines: "single-required",
    })
  ).toLowerCase();
}

async function toggleStudioDisplayXDRPreM2(display: Display | VirtualScreen) {
  console.log(
    "Invoking hardcoded logic for " +
      styleText("blue", STUDIO_DISPLAY_XDR) +
      ".",
  );
  const currentHiDPI = await display.boolean.get("hiDPI");

  if (currentHiDPI) {
    await display.resolution.set(
      new ResolutionInfo({
        width: 2560,
        height: 1440,
        pixelRatio: 1,
        refreshRate: 120,
      }),
    );
  } else {
    await display.resolution.set(
      new ResolutionInfo({
        width: 2560,
        height: 1440,
        pixelRatio: 2,
        refreshRate: 60,
      }),
    );
  }
}

async function checkRefreshRate(
  display: Display | VirtualScreen,
  hostname: string,
) {
  if (hostname.startsWith("pythagoras")) {
    const refreshRate = await display.int.get("refreshRate");
    if (refreshRate !== 120) {
      await new PrintableShellCommand("terminal-notifier", [
        ["-title", "Unexpected refresh rate"],
        ["-message", `Refresh rate should be 120, but it's: ${refreshRate}`],
      ]).shellOut();
    }
  }
}

export async function toggleRetina({
  displayName,
  detach,
}: Awaited<ReturnType<typeof parseArgs>>) {
  const display = displayName ? await getByName(displayName) : await getMain();
  const hostname = await getHostname();
  if (
    display.info.name === STUDIO_DISPLAY_XDR &&
    hostname.startsWith("germain")
  ) {
    await toggleStudioDisplayXDRPreM2(display);
    return;
  }

  // TODO: notify on failure when detached?
  await display.boolean.toggle("hiDPI", { detach });

  await checkRefreshRate(display, hostname);
}

if (import.meta.main) {
  await toggleRetina(await parseArgs());
}
