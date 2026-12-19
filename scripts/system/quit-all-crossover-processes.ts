#!/usr/bin/env -S bun run --

import { PrintableShellCommand } from "printable-shell-command";
import { TerminalNotifier } from "../lib/notify.ts";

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
