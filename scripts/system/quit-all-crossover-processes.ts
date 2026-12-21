#!/usr/bin/env -S bun run --

import { object } from "@optique/core";
import { run } from "@optique/run";
import { PrintableShellCommand } from "printable-shell-command";
import { TerminalNotifier } from "../lib/notify.ts";
import { byOption } from "../lib/optique.ts";

function parseArgs() {
  return run(object({}), byOption());
}

export async function executeScript(
  _args: ReturnType<typeof parseArgs>,
): Promise<void> {
  await new PrintableShellCommand("pkill", [
    "-9",
    "CrossOver",
    "upc.exe",
    "Trackmania.exe",
    "conhost.exe",
    "upc.exe",
    "UplayWebCore.exe",
    "winedevice.exe",
    "svchost.exe",
    "rundll32.exe",
    "Galactic Racer",
  ]).shellOut();

  await new TerminalNotifier().send({
    title: "Quit all Crossover processes",
    message: "Done",
  });
}

if (import.meta.main) {
  await executeScript(parseArgs());
}
