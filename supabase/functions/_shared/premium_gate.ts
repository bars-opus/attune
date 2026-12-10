// supabase/functions/_shared/premium_gate.ts
// Subscriptions phase 3: the server lock every premium AI start asks
// before any provider call or quota reservation. Answers 402
// {error, code: "PREMIUM_REQUIRED", need}; the app turns that into the
// paywall, never an error message. A check that fails (database down,
// no service-role env in tests) allows: not attacker-controllable, and a
// paying couple is never locked out by our own outage (same rule as the
// fair-use gate). Only starts are gated: continuing, reading and finishing
// stay open (design §4.4).
import { serviceRoleClient } from "./attune_auth.ts";

export type PremiumNeed = "solo" | "couples";

/// Subscriptions phase 4: the features an AI start names, so the free
/// month's reminders can say what the couple used (names only). Personal
/// journal AI never passes one.
/// A private AI session is its creator's own use (never named to the
/// partner); a shared one is the couple's.
export type TrialFeature = "ai_sessions" | "ai_sessions_private" | "ask_attune" | "ai_ideas";

export interface PremiumDeps {
  /// public.premium_allows(p_user, p_need) via the service role; with a
  /// feature, premium_allows_noting (same answer, and the use is noted).
  premiumAllows?: (userId: string, need: PremiumNeed, feature?: TrialFeature) => Promise<boolean>;
  /// A service-role client the function already holds; else one is made.
  // deno-lint-ignore no-explicit-any
  premiumClient?: { rpc: (fn: string, args: Record<string, unknown>) => PromiseLike<{ data: any; error: any }> };
}

async function defaultPremiumAllows(
  deps: PremiumDeps,
  userId: string,
  need: PremiumNeed,
  feature?: TrialFeature,
): Promise<boolean> {
  const client = deps.premiumClient ?? serviceRoleClient();
  const { data, error } = feature
    ? await client.rpc("premium_allows_noting", { p_user: userId, p_need: need, p_feature: feature })
    : await client.rpc("premium_allows", { p_user: userId, p_need: need });
  if (error) throw new Error("premium_check_failed");
  // supabase-js gives the scalar; the repo's real-Postgres test adapter
  // gives it as a one-row array.
  if (Array.isArray(data)) {
    const row = data[0];
    return row !== null && typeof row === "object" && Object.values(row)[0] === true;
  }
  return data === true;
}

/// True when [userId] may start something needing [need], or when the
/// check fails (fail open, logged by kind).
export async function premiumAllowed(
  deps: PremiumDeps,
  userId: string,
  need: PremiumNeed,
  feature?: TrialFeature,
): Promise<boolean> {
  try {
    return deps.premiumAllows
      ? await deps.premiumAllows(userId, need, feature)
      : await defaultPremiumAllows(deps, userId, need, feature);
  } catch (error) {
    console.error("premium_check_failed", error instanceof Error ? error.name : typeof error);
    return true;
  }
}

/// null when [userId] may start something needing [need]; else the 402.
export async function premiumDenied(
  deps: PremiumDeps,
  userId: string,
  need: PremiumNeed,
  feature?: TrialFeature,
): Promise<Response | null> {
  if (await premiumAllowed(deps, userId, need, feature)) return null;
  return new Response(JSON.stringify({ error: true, code: "PREMIUM_REQUIRED", need }), {
    status: 402,
    headers: { "Content-Type": "application/json" },
  });
}
