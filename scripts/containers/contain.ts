#!/usr/bin/env -S bun run --

import {
  argument,
  command,
  constant,
  multiple,
  object,
  option,
  or,
  string,
} from "@optique/core";
import { run as optiqueRun } from "@optique/run";
import { Path } from "path-class";
import { PrintableShellCommand } from "printable-shell-command";
import { byOption } from "../lib/optique.ts";

function parseArgs() {
  return optiqueRun(
    or(
      command(
        "run",
        object({
          subcommand: constant("run"),
          minimal: option("--minimal"),
          command: multiple(argument(string()), { min: 0 }),
        }),
      ),
    ),
    byOption(),
  );
}

type SubcommandArgs<Subcommand extends string> = Omit<
  Extract<
    Awaited<ReturnType<typeof parseArgs>>,
    { readonly subcommand: Subcommand }
  >,
  "subcommand"
>;

export async function run(args: SubcommandArgs<"run">): Promise<void> {
  const image = args.minimal
    ? "lgarron-debian-minimal:latest"
    : "lgarron-debian:latest";

  const workspaceRoot = Path.fromString(
    await new PrintableShellCommand("repo", ["workspace", "root"]).text(),
  );
  const tempDir = await Path.makeTempDir("contain-");
  console.log(`Temp dir: ${tempDir.blue}`);

  const mounts = [
    ["--mount", `source=${workspaceRoot},target=${workspaceRoot}`],
  ];
  for (const folder of ["./node_modules", "./target"]) {
    const folderInRepo = workspaceRoot.join("./node_modules");
    if (await folderInRepo.exists()) {
      mounts.push([
        "--mount",
        `source=${folderInRepo},target=${tempDir.join(folder)}`,
      ]);
    }
  }

  await new PrintableShellCommand("container", [
    "run",
    "-it",
    // TODO: escaping.
    ...mounts,
    ["--memory", "8G"],
    "--",
    image,
    ...args.command,
  ]).shellOut();
}

if (import.meta.main) {
  const args = await parseArgs();
  switch (args.subcommand) {
    case "run": {
      await run(args);
      break;
    }
    default:
      throw new Error("Invalid subcommand.") as never;
  }
}
