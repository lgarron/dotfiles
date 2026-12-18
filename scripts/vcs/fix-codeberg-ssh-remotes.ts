#!/usr/bin/env -S bun run --

import { PrintableShellCommand } from "printable-shell-command";

function replaceProtocol(url: URL, newProtocol: string): URL {
  const { protocol: oldProtocol, href } = url;
  if (!href.startsWith(oldProtocol)) {
    throw new Error(
      "Internal error: url serialization does not start with its protocol?",
    );
  }
  return new URL(newProtocol + href.slice(oldProtocol.length));
}

for (const remote of (
  await new PrintableShellCommand("git", ["remote"]).text({
    trimTrailingNewlines: "single-if-present",
  })
).split("\n")) {
  const url = new URL(
    await new PrintableShellCommand("git", [
      "remote",
      "get-url",
      remote,
    ]).text(),
  );
  if (url.hostname === "codeberg.org") {
    const newURL = replaceProtocol(url, "ssh:");
    newURL.username = "git";

    console.log(`${url} → ${newURL}`);

    await new PrintableShellCommand("git", [
      "remote",
      "set-url",
      remote,
      newURL.toString(),
    ]).shellOut({ print: "inline" });
  }
}
