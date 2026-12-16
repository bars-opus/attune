// The value of an RPC to a function that RETURNS one scalar (boolean, text).
//
// Production supabase-js/PostgREST answers such a call with the bare value
// (`true`); the test suite's pg_rls_client.ts RpcCaller wraps it as
// `[{ <function_name>: value }]`. Reading only the wrapped shape made every
// production read undefined, so the AI Sessions capability gate refused
// everything with FEATURE_DISABLED (2026-12-15). Both shapes are read here;
// anything else is undefined, and callers compare strictly (`=== true`,
// `typeof === "string"`), so an unexpected shape still fails closed.
export function rpcScalar(data: unknown, fn: string): unknown {
  if (Array.isArray(data)) {
    const row = data[0];
    if (row === null || typeof row !== "object") return undefined;
    return (row as Record<string, unknown>)[fn];
  }
  return data ?? undefined;
}
