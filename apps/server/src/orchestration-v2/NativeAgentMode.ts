import {
  replaceComposerContextReferences,
  stripAttachmentOnlyBootstrapPrompt,
} from "@t3tools/shared/composerContextReferences";
import * as Config from "effect/Config";
import * as Effect from "effect/Effect";

export const enabled = Config.Boolean("T3CODE_NATIVE_AGENT_MODE").pipe(
  Config.withDefault(false),
  Effect.orDie,
);

export const supportsDriver = (driver: string) => driver === "codex" || driver === "claudeAgent";

export function attachmentMessageText(text: string, hasAttachments: boolean): string {
  if (!hasAttachments) return text;
  const body = stripAttachmentOnlyBootstrapPrompt(text);
  const withoutAttachmentReferences = replaceComposerContextReferences(body, (reference) =>
    reference.kind === "image" || reference.kind === "file" ? "" : reference.source,
  );
  return withoutAttachmentReferences.trim() === "" ? "" : body;
}
