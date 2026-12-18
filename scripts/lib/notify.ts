// terminal-notifier \
//     -title "Mount Trenzalore drives (LAN)" \
//     -message "❌ Failed" \
//     -execute "/opt/homebrew/bin/reveal-macos "(string escape /Volumes/Trenzalore/)

import { choice, map, option, optional } from "@optique/core";
import { Path } from "path-class";
import { PrintableShellCommand } from "printable-shell-command";
import { sendMessage } from "../api/pushover.ts";

export interface NotiicationInfo {
  title: string;
  message: string;
  /* Only used by `terminal-notifier` */
  execute?: { command: PrintableShellCommand } | { reveal: Path };
}

// TODO: compound notifier?
export interface Notifier {
  send(info: NotiicationInfo): Promise<void>;
}

export class TerminalNotifier implements Notifier {
  async send(info: NotiicationInfo): Promise<void> {
    const executeArgs = (() => {
      if (!info.execute) {
        return [];
      } else if ("command" in info.execute) {
        return [
          [
            "-execute",
            info.execute.command.getPrintableCommand({
              argumentLineWrapping: "inline",
            }),
          ],
        ];
      } else if ("reveal" in info.execute) {
        return [
          [
            "-execute",
            new PrintableShellCommand("reveal-macos", [
              Path.cwd.resolve(info.execute.reveal),
            ]).getPrintableCommand({ argumentLineWrapping: "inline" }),
          ],
        ];
      } else {
        throw new Error("Invalid execute arg");
      }
    })();
    await new PrintableShellCommand("terminal-notifier", [
      ["-title", info.title],
      ["-message", info.message],
      ...executeArgs,
    ])
      .print()
      .shellOut();
  }
}

export class PushoverNotifier implements Notifier {
  async send(info: NotiicationInfo): Promise<void> {
    await sendMessage(info.message, { prefix: info.title });
  }
}

export function notifyOption() {
  return optional(
    map(
      option("--notify", choice(["terminal-notifier", "pushover"], {})),
      (choice) => {
        switch (choice) {
          case "terminal-notifier":
            return new TerminalNotifier();
          case "pushover":
            return new PushoverNotifier();
          default:
            throw new Error("Invalid notifier.") as never;
        }
      },
    ),
  );
}
