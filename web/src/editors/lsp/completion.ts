import type { CompletionContext, CompletionResult, CompletionSource } from '@codemirror/autocomplete';
import { LSPPlugin, serverCompletionSource } from '@codemirror/lsp-client';
import { luaCompletions, staticLabels } from '../lua/completion';

/**
 * Server completions minus the names the API completions already offer, so
 * each pipeline function appears once, with its snippet and reference docs.
 */
export const serverCompletions: CompletionSource = async (context: CompletionContext) => {
  if (!context.view || !LSPPlugin.get(context.view)) return null;
  let result: CompletionResult | null;
  try {
    result = await serverCompletionSource(context);
  } catch {
    // A request that timed out or a server that went away; the static source still answers.
    return null;
  }
  if (!result) return null;
  const known = staticLabels(await luaCompletions(context));
  return {
    ...result,
    options: result.options.filter((option) => !known.has(/^\w+/.exec(option.label)?.[0] ?? '')),
  };
};
