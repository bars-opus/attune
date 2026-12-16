// supabase/functions/chess-move/index.ts — see handler.ts.
// verify_jwt = true; requireUser re-checks the token and gives the caller id.
// The context read, the lapse writer and the move writer are service-role
// only (20270113100810).
import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { requireUser, serviceRoleClient } from "../_shared/attune_auth.ts";
import { handleChessMove } from "./handler.ts";

/** Each RPC is aborted after this long (review M7). The writer's
 * lock_timeout is 3 s, so a lock wait fails in the database first; the abort
 * is the backstop. A thrown or failed RPC becomes INTERNAL_ERROR and the app
 * resends the same move, which the writer answers idempotently. */
const RPC_TIMEOUT_MS = 5_000;

/** An RPC failure, named so the handler's one log line says which; it never
 * carries the database's message. */
function rpcFailed(name: string): Error {
  const error = new Error(name);
  error.name = name;
  return error;
}

serve((req) => {
  const admin = serviceRoleClient();
  return handleChessMove(req, {
    userId: async () => {
      try {
        return (await requireUser(req)).id;
      } catch {
        return null;
      }
    },
    context: async ({ sessionId, actor, ply, uci }) => {
      const { data, error } = await admin.rpc("chess_move_context", {
        p_session_id: sessionId,
        p_actor: actor,
        p_expected_ply: ply,
        p_uci: uci,
      }).abortSignal(AbortSignal.timeout(RPC_TIMEOUT_MS));
      if (error) throw rpcFailed("chess_move_context_failed");
      return data as Record<string, unknown>;
    },
    lapse: async ({ sessionId }) => {
      const { data, error } = await admin.rpc("chess_lapse_session", {
        p_session_id: sessionId,
      }).abortSignal(AbortSignal.timeout(RPC_TIMEOUT_MS));
      if (error) throw rpcFailed("chess_lapse_session_failed");
      return data === true;
    },
    apply: async ({ sessionId, actor, ply, judged }) => {
      const { data, error } = await admin.rpc("chess_apply_move", {
        p_session_id: sessionId,
        p_actor: actor,
        p_expected_ply: ply,
        p_uci: judged.uci,
        p_san: judged.san,
        p_fen_after: judged.fenAfter,
        p_position_key: judged.positionKey,
        p_outcome: judged.outcome,
      }).abortSignal(AbortSignal.timeout(RPC_TIMEOUT_MS));
      if (error) throw rpcFailed("chess_apply_move_failed");
      return data as Record<string, unknown>;
    },
  });
});
