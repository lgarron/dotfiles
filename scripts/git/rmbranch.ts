#!/usr/bin/env -S bun run --

import assert from "node:assert";
import { styleText } from "node:util";
import {
  argument,
  dependency,
  message,
  multiple,
  object,
  option,
  type Suggestion,
  text,
  type ValueParserResult,
  withDefault,
} from "@optique/core";
import { gitBranch, gitRemote, gitRemoteBranch } from "@optique/git";
import { run } from "@optique/run";
import { PrintableShellCommand } from "printable-shell-command";
import { byOption } from "../lib/optique.ts";

const LS_REMOTE_REGEX = /^([0-9a-f]+)[\t ]refs\/heads\/(.*)$/;
async function collectBranchInfo(
  command: PrintableShellCommand,
): Promise<BranchInfo> {
  const branchInfoRaw = (await command.text()).trim();
  const branchInfo: BranchInfo = {};
  for (const entry of branchInfoRaw.split("\n")) {
    const match = entry.match(LS_REMOTE_REGEX);
    assert(match);
    const [_, commitID, branchName] = match;
    branchInfo[branchName] = { commitID };
  }
  return branchInfo;
}

interface BranchInfo {
  [branch: string]: { commitID: string };
}

const LOCAL = Symbol("local");
const HEADS_CACHE: Record<symbol | string, Promise<BranchInfo>> = {};

function getLocalHeads(): Promise<BranchInfo> {
  return collectBranchInfo(
    new PrintableShellCommand("git", ["show-ref", "--heads"]),
  );
}

function getRemoteHeads(remote: string): Promise<BranchInfo> {
  return collectBranchInfo(
    new PrintableShellCommand(
      "git",
      // TODO: is there porcelain for this?
      ["ls-remote", "--heads", "--", remote],
    ),
  );
}

// `options` is intentionally required.
async function getHeads(options: {
  remote?: string;
}): Promise<{ localHeads: BranchInfo; remoteHeads: BranchInfo }> {
  // biome-ignore lint/suspicious/noAssignInExpressions: https://github.com/biomejs/biome/discussions/7592
  const getLocal = (HEADS_CACHE[LOCAL] ??= getLocalHeads());
  const getRemote = options.remote
    ? // biome-ignore lint/suspicious/noAssignInExpressions: https://github.com/biomejs/biome/discussions/7592
      (HEADS_CACHE[options.remote] ??= getRemoteHeads(options.remote))
    : {};
  const [localHeads, remoteHeads] = await Promise.all([getLocal, getRemote]);
  return { localHeads, remoteHeads };
}

const HEAD = "HEAD" as const;
async function* filterHEAD(
  iterable: AsyncIterable<Suggestion> | [],
): AsyncIterable<Suggestion> {
  for await (const suggestion of iterable) {
    if (suggestion.kind === "literal" && suggestion.text === HEAD) {
      continue;
    }
    yield suggestion;
  }
}

const remoteParser = dependency(gitRemote());
const branchParser = remoteParser.derive({
  metavar: "BRANCH",
  mode: "async",
  factory: (remote) => {
    const localBranchValueParser = gitBranch();
    const remoteBranchValueParser = gitRemoteBranch(remote);

    async function parse(prefix: string): Promise<ValueParserResult<string>> {
      const result = await localBranchValueParser.parse(prefix);
      if (prefix === HEAD) {
        return {
          success: false,
          error: message`'HEAD' is not a valid branch name (in git)`,
        };
      }
      if (result.success) {
        return result;
      }
      return remoteBranchValueParser.parse(prefix);
    }

    async function* suggest(prefix: string): AsyncIterable<Suggestion> {
      const [localBranches, remoteBranches] = await Promise.all([
        Array.fromAsync(
          filterHEAD(localBranchValueParser.suggest?.(prefix) ?? []),
        ),
        Array.fromAsync(
          filterHEAD(remoteBranchValueParser.suggest?.(prefix) ?? []),
        ),
      ]);
      const suggestionsInfos: Partial<
        Record<
          string,
          { local: boolean; remote: boolean; suggestion: Suggestion }
        >
      > = {};
      for (const suggestion of localBranches) {
        if (suggestion.kind !== "literal") {
          throw new Error(
            "Internal error: non-literal local branch suggestion",
          );
        }
        if (suggestionsInfos[suggestion.text]?.local) {
          throw new Error("Duplicate local branch suggestion?");
        }
        suggestionsInfos[suggestion.text] = {
          local: true,
          remote: false,
          suggestion: {
            ...suggestion,
            description: message`${text(suggestion.text)}`,
          },
        };
      }
      for (const suggestion of remoteBranches) {
        if (suggestion.kind !== "literal") {
          throw new Error(
            "Internal error: non-literal remote branch suggestion",
          );
        }
        const existing = suggestionsInfos[suggestion.text];
        if (existing) {
          if (existing.remote) {
            throw new Error("Duplicate local branch suggestion?");
          }
          if (existing.local) {
            existing.remote = true;
            existing.suggestion = {
              ...existing.suggestion,
              description: message`${text(suggestion.text)}, ${text(remote)}/${text(suggestion.text)}`,
            };
          } else {
            throw new Error(
              "Internal error: suggestion materialized out of nowhere.",
            );
          }
        } else {
          suggestionsInfos[suggestion.text] = {
            local: false,
            remote: true,
            suggestion: {
              ...suggestion,
              description: message`${text(remote)}/${text(suggestion.text)}`,
            },
          };
        }
      }
      for (const suggestionsInfo of Object.values(suggestionsInfos)) {
        // biome-ignore lint/style/noNonNullAssertion: TypeScript is being a bit dramatic here. (We need the `Partial<…>` for accurate type checking about, but this seemingly forces the type to include explicit entries with `undefined` values.)
        yield suggestionsInfo!.suggestion;
      }
    }

    return {
      mode: "async",
      metavar: "BRANCH",
      parse,
      suggest,
      format: (s: string): string => s,
      placeholder: "",
    };
  },
  defaultValue: () => "main",
});

function parseArgs() {
  return run(
    object({
      remote: withDefault(
        option("--remote", remoteParser, {
          description: message`Delete from the specified remote if it exists. Note: local branches can be provided (and will be suggested) even if they do not exist on the remote. Only one remote is supported per invocation. Defaults to \`origin\`.`,
        }),
        // TODO: check default branch's tracking remote, or at least check if `origin` remote exists.
        "origin",
      ),
      branches: multiple(argument(branchParser), { min: 1 }),
    }),
    {
      description: message`Remove \`git\` branches locally and remotely.`,
      ...byOption(),
    },
  );
}

export async function removeBranch(
  args: Awaited<ReturnType<typeof parseArgs>>,
): Promise<void> {
  const { localHeads, remoteHeads } = await getHeads(args);
  const remoteBranchesToRemove: string[] = [];
  const localBranchesToRemove: string[] = [];
  for (const branch of args.branches) {
    if (branch in remoteHeads) {
      remoteBranchesToRemove.push(branch);
      console.log(
        `Branch ${styleText("blue", branch)} was on the remote at ${styleText("blue", remoteHeads[branch].commitID)}, removing.`,
      );
    } else {
      console.log(
        `Branch ${styleText("gray", branch)} was not on the remote (${styleText("blue", args.remote)}).`,
      );
    }
    if (branch in localHeads) {
      localBranchesToRemove.push(branch);
      console.log(
        `Branch ${styleText("blue", branch)} was locally at ${styleText("blue", localHeads[branch].commitID)}, removing.`,
      );
    } else {
      console.log(`Branch ${styleText("gray", branch)} did not exist locally.`);
    }
  }
  if (localBranchesToRemove.length > 0) {
    await new PrintableShellCommand("git", [
      ["branch", "-D", "--"],
      ...localBranchesToRemove,
    ]).shellOut({
      print: {
        skipLineWrapBeforeFirstArg: true,
        argumentLineWrapping:
          localBranchesToRemove.length > 1 ? "by-entry" : "inline",
      },
    });
  }
  if (args.remote && remoteBranchesToRemove.length > 0) {
    await new PrintableShellCommand("git", [
      ["push", "--"],
      args.remote,
      remoteBranchesToRemove.map((branch) => `:${branch}`),
    ]).shellOut({
      print: {
        skipLineWrapBeforeFirstArg: true,
        argumentLineWrapping:
          remoteBranchesToRemove.length > 1 ? "by-entry" : "inline",
      },
    });
  }
}

if (import.meta.main) {
  await removeBranch(await parseArgs());
}
