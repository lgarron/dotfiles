#!/usr/bin/env -S bun run --

import { default as assert } from "node:assert";
import { exit } from "node:process";
import { Path } from "path-class";
import { PrintableShellCommand } from "printable-shell-command";

if (
  // TODO: why does `--search` error when used instead of `-v`?
  (await new PrintableShellCommand("command", ["-v", "mysides"])
    .print()
    .spawnPassthrough().exitCodePromise) !== 0
) {
  await new PrintableShellCommand("brew", [
    "install",
    "--no-ask",
    "jeremy4971/mysides-swift/mysides-swift",
  ]).shellOut();
}

const currentHostname = await new PrintableShellCommand("hostname", [
  "-s",
]).text({ trimTrailingNewlines: "single-required" });

async function isSidebarUpToDate(
  targetEntries: [string, Path][],
): Promise<boolean> {
  const existingSidebarMysidesOutput = await new PrintableShellCommand(
    "mysides",
    ["list"],
  ).text({ trimTrailingNewlines: "single-required" });

  // The comparison below is conceptually simple, but comparison in JS is a hot mess. So we have to reimplement it from scratch.

  const existingSidebarEntries = existingSidebarMysidesOutput
    .split("\n")
    .map((line) => {
      const [key, path, ...rest] = line.split(" -> ");
      assert.equal(rest.length, 0);
      return [key, new Path(path)];
    });

  if (existingSidebarEntries.length !== targetEntries.length) {
    console.log(`Discrepancy in length.`);
    console.log(`Existing: ${existingSidebarEntries.length}`);
    console.log(`Target: ${targetEntries.length}`);
    return false;
  }

  for (let i = 0; i < existingSidebarEntries.length; i++) {
    if (existingSidebarEntries[i][0] !== targetEntries[i][0]) {
      console.log(`Discrepancy for key at index ${i}`);
      console.log(
        `Existing: ${existingSidebarEntries[i][0]}`,
        targetEntries[i][0],
      );
      console.log(`Target: ${targetEntries[i][0]}`, targetEntries[i][0]);
      return false;
    }
    if (!targetEntries[i][1].hasTrailingSlash()) {
      console.error(
        "All entries must have trailing slashes. The following didn't: " +
          targetEntries[i][1].blue,
      );
      throw new Error("Invalid path.");
    }
    // TODO: semantic path comparison
    if (
      existingSidebarEntries[i][1].toString() !== targetEntries[i][1].toString()
    ) {
      console.log(`Discrepancy for path at index ${i}`);
      console.log(
        `Existing: ${existingSidebarEntries[i][1]}`,
        targetEntries[i][1],
      );
      console.log(`Target: ${targetEntries[i][1]}`, targetEntries[i][1]);
      return false;
    }
  }
  return true;
}

async function updateSidebar(targetEntries: [string, Path][]) {
  if (await isSidebarUpToDate(targetEntries)) {
    console.info("Sidebar is up to date!");
    return;
  }

  for (const [key, target] of targetEntries) {
    await new PrintableShellCommand("mysides", [
      "add",
      key,
      target.toFileURL().toString(),
    ]).shellOut();
  }
}

async function handleGermain() {
  const targetEntries: [string, Path][] = [
    ["lgarron", Path.homedir],
    ["Downloads", Path.homedir.join("./Downloads/")],
    ["Uploads", Path.homedir.join("./Uploads/")],
    [
      "iCloud Drive",
      Path.homedir.join("./Library/Mobile Documents/com~apple~CloudDocs/"),
    ],
    ["Dropbox", Path.homedir.join("./Dropbox/")],
    ["Germain Locations", Path.homedir.join("./Germain Locations/")],
    ["3D Printing", Path.homedir.join("./Dropbox/3D Printing/")],
    ["Volumes", new Path("/Volumes/")],
    [
      "Trenzalore Locations",
      new Path("/Volumes/Trenzalore/Meta/Trenzalore Locations/"),
    ],
    ["2026", new Path("/Volumes/Trenzalore/Video Editing/2026/")],
  ];
  await updateSidebar(targetEntries);
}

switch (currentHostname) {
  case "Germain": {
    await handleGermain();
    break;
  }
  case "Pythagoras": {
    const targetEntries: [string, Path][] = [
      ["lgarron", Path.homedir.toggleTrailingSlash(true)],
      ["Dropbox", new Path("/Volumes/Samos/Pythagoras/Users/lgarron/Dropbox/")],
      ["Google Drive", Path.homedir.join("./Google Drive/")],
      [
        "OneDrive-Personal",
        Path.homedir.join("./Library/CloudStorage/OneDrive-Personal/"),
      ],
      ["Downloads", Path.homedir.join("./Downloads/")],
      ["Desktop", Path.homedir.join("./Desktop/")],
      ["Volumes", new Path("/Volumes/")],
      ["2026", new Path("/Volumes/Trenzalore/Video Editing/2026/")],
      [
        "Trenzalore Locations",
        new Path("/Volumes/Trenzalore/Meta/Trenzalore Locations/"),
      ],
      [
        "HEVC archived.savedSearch",
        Path.homedir.join("./Library/Saved Searches/HEVC archived.savedSearch"),
      ],
      [
        "HEVC archived (from testing).savedSearch",
        Path.homedir.join(
          "./Library/Saved Searches/HEVC archived (from testing).savedSearch",
        ),
      ],
    ];
    await updateSidebar(targetEntries);
    break;
  }
  case "Hippasus": {
    console.error("Not siderbar settings for this machine.");
    break;
  }
  default: {
    console.error("Unrecognized machine. Falling back to Germain settings.");
    await handleGermain();
  }
}
