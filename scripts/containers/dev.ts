#!/usr/bin/env -S bun run --

import {
  argument,
  choice,
  command,
  constant,
  merge,
  multiple,
  object,
  option,
  optional,
  or,
  string,
  withDefault,
} from "@optique/core";
import { run as optiqueRun } from "@optique/run";
import clipboard from "clipboardy";
import { Path } from "path-class";
import { PrintableShellCommand } from "printable-shell-command";
import { byOption } from "../lib/optique.ts";

function parseArgs() {
  return optiqueRun(
    or(
      command(
        "run",
        merge(
          object({
            subcommand: constant("run"),
            minimal: option("--minimal"),
            command: multiple(argument(string()), { min: 0 }),
            action: withDefault(
              optional(option("--action", choice(["run", "print", "copy"]))),
              "run",
            ),
          }),
          // or(
          //   object({
          //     action: constant("print"),
          //     print: option("--print", {
          //       description: message`Convenience for --action print`,
          //     }),
          //   }),
          //   object({
          //     action: constant("copy"),
          //     copy: option("--copy", {
          //       description: message`Convenience for --action copy`,
          //     }),
          //   }),
          //   object({
          //     action: withDefault(
          //       optional(option("--action", choice(["run", "print", "copy"]))),
          //       "run",
          //     ),
          //   }),
          // ),
        ),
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

  const workspaceRoot = await (async () => {
    try {
      return await Path.fromString(
        await new PrintableShellCommand("repo", ["workspace", "root"]).text(),
      );
    } catch {
      console.error("No workspace root. Skipping mounts.");
      return null;
    }
  })();

  const repoArgs: (string | Path)[][] = [];
  if (workspaceRoot) {
    const tempDir = await Path.makeTempDir("contain-");
    console.log(`Temp dir: ${tempDir.blue}`);

    repoArgs.push(["--cwd", workspaceRoot]);
    repoArgs.push([
      "--mount",
      `source=${workspaceRoot},target=${workspaceRoot}`,
    ]);
    for (const folder of ["./node_modules", "./target"]) {
      const folderInRepo = workspaceRoot.join(folder);
      const source = tempDir.join(folder);
      await source.mkdir();
      repoArgs.push(["--mount", `source=${source},target=${folderInRepo}`]);
    }
  }

  const command = new PrintableShellCommand("container", [
    "run",
    "-it",
    ["--memory", "8G"],
    // TODO: escaping.
    ...repoArgs,
    "--",
    image,
    args.command,
  ]);
  switch (args.action) {
    case "run": {
      await command.shellOut();
      break;
    }
    case "print": {
      console.log(command.getPrintableCommand());
      break;
    }
    case "copy": {
      console.log(command.getPrintableCommand());
      console.error("📋 Copying to clipboard…");
      await clipboard.write(command.getPrintableCommand());
      break;
    }
    default:
      throw new Error("Invalid action") as never;
  }
}

export async function main() {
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

if (import.meta.main) {
  await main();
}
