// supabase/functions/pool-shot/index.ts — see handler.ts.
// verify_jwt = true; requireUser re-checks the token and gives the caller id.
// The context read, the lapse writer and the shot writer are service-role
// only (20270113100910).
import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { requireUser, serviceRoleClient } from "../_shared/attune_auth.ts";
import { handlePoolShot } from "./handler.ts";

/** Each RPC is aborted after this long (Spec §7 bounds). The writer's
 * lock_timeout is 3 s, so a lock wait fails in the database first; the abort
 * is the backstop. A thrown or failed RPC becomes INTERNAL_ERROR and the app
 * resends the same recording, which the writer answers idempotently. */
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
  return handlePoolShot(req, {
    userId: async () => {
      try {
        return (await requireUser(req)).id;
      } catch {
        return null;
      }
    },
    context: async ({ sessionId, actor, shotNo, recSha256 }) => {
      const { data, error } = await admin.rpc("pool_shot_context", {
        p_session_id: sessionId,
        p_actor: actor,
        p_expected_shot_no: shotNo,
        p_rec_sha256: recSha256,
      }).abortSignal(AbortSignal.timeout(RPC_TIMEOUT_MS));
      if (error) throw rpcFailed("pool_shot_context_failed");
      return data as Record<string, unknown>;
    },
    lapse: async (sessionId) => {
      const { error } = await admin.rpc("pool_lapse_session", {
        p_session_id: sessionId,
      }).abortSignal(AbortSignal.timeout(RPC_TIMEOUT_MS));
      if (error) throw rpcFailed("pool_lapse_session_failed");
    },
    apply: async ({ sessionId, actor, shotNo, input, rec, recSha256, judged }) => {
      const { data, error } = await admin.rpc("pool_apply_shot", {
        p_session_id: sessionId,
        p_actor: actor,
        p_expected_shot_no: shotNo,
        p_input: input,
        p_rec: rec,
        p_rec_sha256: recSha256,
        p_verdict: judged.verdict,
        p_phase: judged.phase,
        p_ball_in_hand: judged.ballInHand,
        p_balls_after: judged.balls.map((b) => [b.id, b.x, b.y]),
      }).abortSignal(AbortSignal.timeout(RPC_TIMEOUT_MS));
      if (error) throw rpcFailed("pool_apply_shot_failed");
      return data as Record<string, unknown>;
    },
  });
});
