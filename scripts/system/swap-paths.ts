#!/usr/bin/env -S bun run --

import { argument, object } from "@optique/core";
import { run } from "@optique/run";
import { ErgonomicDate } from "ergonomic-date";
import { revealArg, sourceFile } from "optique-helpers";
import { PrintableShellCommand } from "printable-shell-command";
import { byOption } from "../lib/optique.ts";

function parseArgs() {
  return run(
    object({
      path1: argument(sourceFile()),
      path2: argument(sourceFile()),
      ...revealArg,
    }),
    byOption(),
  );
}

export async function executeScript(
  args: ReturnType<typeof parseArgs>,
): Promise<void> {
  const tempPathName = args.path1.extendBasename(
    `.temp.${new ErgonomicDate().multipurposeTimestamp}`,
  );
  await args.path1.rename(tempPathName);
  await args.path2.rename(args.path1);
  await tempPathName.rename(args.path2);

  if (args.reveal) {
    await new PrintableShellCommand("reveal-macos", [
      args.path1,
      args.path2,
    ]).shellOut();
  }
}

if (import.meta.main) {
  await executeScript(parseArgs());
}
