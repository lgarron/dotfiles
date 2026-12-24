#!/usr/bin/env -S bun run --

import {
  choice,
  map,
  message,
  object,
  option,
  withDefault,
} from "@optique/core";
import { run } from "@optique/run";
import { ErgonomicDate } from "ergonomic-date";
import { revealArg } from "optique-helpers";
import { Path } from "path-class";
import { PrintableShellCommand } from "printable-shell-command";
import { byOption } from "../lib/optique.ts";

function parseArgs() {
  return run(
    object({
      ...revealArg,
      surface: withDefault(
        option("--surface", choice(["all-screens", "front-window"])),
        "all-screens",
      ),
      includeWindowShadow: withDefault(
        map(
          option("--include-window-shadow", choice(["true", "false"]), {
            description: message`Include the window shadow (if capturing a window.)`,
          }),
          (v) => v === "true",
        ),
        true,
      ),
      extension: withDefault(
        option("--format", choice(["png", "jpeg", "heic"])),
        "heic",
      ),
      dynamicRange: withDefault(
        option("--dynamic-range", choice(["SDR", "HDR"])),
        "HDR",
      ),
    }),
    byOption(),
  );
}

let cachedRunningProcesses: Promise<string[]> | undefined;
async function isProcessRunning(processSubstring: string) {
  cachedRunningProcesses ??= (async () => {
    const stdout = await new PrintableShellCommand("ps", [
      "-axc",
      ["-o", "comm"],
    ]).text({ trimTrailingNewlines: "single-if-present" });
    return stdout.split("\n");
  })();
  for (const process of await cachedRunningProcesses) {
    if (process.includes(processSubstring)) {
      return true;
    }
  }
  return false;
}

export async function executeScript(
  args: ReturnType<typeof parseArgs>,
): Promise<void> {
  const hostname = await new PrintableShellCommand("hostname", ["-s"]).text({
    trimTrailingNewlines: "single-required",
  });
  const parentFolder = (() => {
    switch (hostname.toLowerCase()) {
      case "germain":
        return Path.homedir.join(
          "./Dropbox/Screenshots/Germain Screenshots/Germain App Screenshots/",
        );
      case "pythagoras":
        return Path.homedir.join(
          "./Dropbox/Screenshots/Pythagoras Screenshots/Pythagoras App Screenshots/",
        );
      default:
        return Path.homedir.join("./Desktop/Screenshots/");
    }
  })();

  const timestamp = new ErgonomicDate().multipurposeTimestamp;

  const windowID = await (() => {
    if (args.surface !== "front-window") {
      return null;
    }
    return new PrintableShellCommand("osascript", [
      [
        "-e",
        "tell application (path to frontmost application as text) to id of window 1",
      ],
    ]).text({ trimTrailingNewlines: "single-if-present" });
  })();

  const tempDir = await parentFolder.join("temp").mkdir();
  const tempNonce = Math.floor(Math.random() * 1000000).toString();
  const tempFile = tempDir.join(
    `${timestamp} — ${tempNonce}.${args.extension}`,
  );

  const screencaptureArgs: ConstructorParameters<
    typeof PrintableShellCommand
  >[1] = [];
  if (args.dynamicRange === "HDR") {
    screencaptureArgs.push("-H");
  }
  if (windowID) {
    // TODO: can we seaprate
    screencaptureArgs.push(`-l${windowID}`);
  }
  if (!args.includeWindowShadow) {
    screencaptureArgs.push("-o");
  }
  screencaptureArgs.push(["-t", args.extension]);
  screencaptureArgs.push(tempFile);
  console.log("Taking screenshot…");
  await Path.homedir
    .join("Downloads", "foo.txt")
    .write(
      new PrintableShellCommand(
        "screencapture",
        screencaptureArgs,
      ).getPrintableCommand(),
    );
  await new PrintableShellCommand(
    "screencapture",
    screencaptureArgs,
  ).shellOut();
  console.log("Taken!");

  const appName = await (async () => {
    const appName = await new PrintableShellCommand("osascript", [
      [
        "-e",
        // Some examples of `application process` properties:
        //
        // - VS Code
        //   - `short name`: "Code"
        //   - `name`: "Electron"
        //   - `bundle identifier` "com.microsoft.VSCode"
        // - No Man's Sky
        //   - `short name`: "No Man's Sky"
        //   - `name`: "No Man's Sky"
        //   - `bundle identifier`: "uk.co.hellogames.nms"
        // - Minecraft
        //   - `short name`: missing value
        //   - `name`: "java"
        //   - `bundle identifier`: missing value
        //
        // So we use `short name` if available, else `name`.
        `tell application "System Events"
  set appName to short name of first application process whose frontmost is true
  if appName is missing value then
    set appName to name of first application process whose frontmost is true
  end if
  appName
end tell`,
      ],
    ]).text({ trimTrailingNewlines: "single-required" });
    if (appName === "java") {
      return "Minecraft";
    }
    if (appName === "wine") {
      if (await isProcessRunning("Galactic Racer")) {
        return "Galactic Racer";
      }
      if (await isProcessRunning("Trackmania")) {
        return "Trackmania";
      }
    }
    return appName;
  })();

  const appFolder = await parentFolder.join(appName).mkdir();
  const fileName = appFolder.join(
    `${appName} — ${timestamp}.${args.extension}`,
  );
  await tempFile.rename(fileName);

  console.log(`Saved at: ${fileName}`);

  if (args.reveal) {
    await new PrintableShellCommand("reveal-macos", [fileName]).shellOut();
  }

  // TODO
  // # /Applications/ImageOptim.app/Contents/MacOS/ImageOptim $FILE_NAME &
}

if (import.meta.main) {
  await executeScript(parseArgs());
}
