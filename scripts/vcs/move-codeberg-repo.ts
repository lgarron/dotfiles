#!/usr/bin/env -S bun run --

import { styleText } from "node:util";
import { argument, object as optiqueObject } from "@optique/core";
import { run } from "@optique/run";
import { inputDir } from "optique-helpers";
import { Path } from "path-class";
import { PrintableShellCommand } from "printable-shell-command";
import {
  number as zodNumber,
  object as zodObject,
  string as zodString,
  xor as zodXor,
} from "zod/mini";
import { byOption } from "../lib/optique.ts";

const REPOS_API_ENDPOINT_ROOT = new URL("https://codeberg.org/api/v1/repos/");
const REPO_WEBSITE_ROOT = new URL("https://codeberg.org/");
const REPO_SSH_ROOT = new URL("ssh://git@codeberg.org/");
const REPO_GITHUB_LOCAL_CHECKOUT_ROOT = Path.homedir.join(
  "./Code/git/github.com/",
);
const REPO_CODEBERG_LOCAL_CHECKOUT_ROOT = Path.homedir.join(
  "./Code/git/codeberg.org/",
);

function parseArgs() {
  return run(
    optiqueObject({
      dir: argument(inputDir()),
    }),
    byOption(),
  );
}

const schema = zodXor([
  zodObject({
    id: zodNumber(),
    original_url: zodString(),
    html_url: zodString(),
    ssh_url: zodString(),
  }),
  zodObject({ message: zodString() }),
]);

export async function moveCodebergRepo(
  args: ReturnType<typeof parseArgs>,
): Promise<void> {
  const sourceDir = Path.cwd.resolve(args.dir);
  const repoOwnerAndName =
    REPO_GITHUB_LOCAL_CHECKOUT_ROOT.descendantRelativePath(sourceDir)
      ?.asBare()
      ?.toggleTrailingSlash(false);
  console.log(`Repo owner and name: ${repoOwnerAndName}`);
  if (!repoOwnerAndName) {
    return;
  }
  if (repoOwnerAndName.path.split("/").length !== 2) {
    throw new Error("Unexpected relative repo path");
  }

  const repoURL = new URL(repoOwnerAndName.path, REPO_WEBSITE_ROOT);
  const json = schema.parse(
    await (
      await fetch(new URL(repoOwnerAndName.path, REPOS_API_ENDPOINT_ROOT))
    ).json(),
  );
  if (!("id" in json)) {
    throw new Error(
      `Repo (presumed URL ${styleText("blue", repoURL.toString())}) doesn't exist on Codeberg.`,
    );
  }
  console.log(`Repo URL: ${repoURL}`);
  if (json.html_url !== repoURL.toString()) {
    throw new Error(`Unexpected repo URL from API: ${json.original_url}`);
  }
  const sshURL = new URL(
    repoOwnerAndName.extendBasename(".git").path,
    REPO_SSH_ROOT,
  );
  console.log(`SSH URL: ${sshURL}`);
  if (json.ssh_url !== sshURL.toString()) {
    throw new Error("Unexpected SSH URL from API: json.ssh_url");
  }

  const githubURL = new URL(repoOwnerAndName.path, "https://github.com/");
  const githubURLDotGit = new URL(
    repoOwnerAndName.extendBasename(".git").path,
    "https://github.com/",
  );
  if (json.original_url !== githubURL.toString()) {
    throw new Error(`Unexpected original URL from API: ${json.original_url}`);
  }

  for (const remote of (
    await new PrintableShellCommand("git", ["remote"]).text({
      trimTrailingNewlines: "single-if-present",
    })
  ).split("\n")) {
    console.log(`Checking remote: ${remote}`);
    const url = new URL(
      await new PrintableShellCommand("git", [
        ["-C", args.dir],
        "remote",
        "get-url",
        remote,
      ]).text(),
    );
    console.log(`↪ URL: ${url}`);

    if (
      url.toString() !== githubURL.toString() &&
      url.toString() !== githubURLDotGit.toString()
    ) {
      console.log("Skipping… ");
      continue;
    }

    await new PrintableShellCommand("git", [
      ["-C", args.dir],
      "remote",
      "set-url",
      remote,
      sshURL.toString(),
    ]).shellOut({ print: "inline" });
  }
  const targetDir = REPO_CODEBERG_LOCAL_CHECKOUT_ROOT.join(repoOwnerAndName);
  console.log(
    `Moving: ${REPO_CODEBERG_LOCAL_CHECKOUT_ROOT.blue} → ${targetDir.blue}`,
  );
  await sourceDir.rename(targetDir);
}

if (import.meta.main) {
  await moveCodebergRepo(parseArgs());
}
