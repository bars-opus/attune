// supabase/functions/subscription-refresh/index.ts — see handler.ts.
// verify_jwt = true; requireUser re-checks the token and gives the caller id.
import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { requireUser, serviceRoleClient } from "../_shared/attune_auth.ts";
import { timedFetch } from "../_shared/timed_fetch.ts";
import { handleSubscriptionRefresh } from "./handler.ts";

const fetch10s = timedFetch(10_000);

serve((req) => {
  const admin = serviceRoleClient();
  return handleSubscriptionRefresh(req, {
    userId: async () => {
      try {
        return (await requireUser(req)).id;
      } catch {
        return null;
      }
    },
    fetchSubscriber: async (appUserId) => {
      const key = Deno.env.get("REVENUECAT_SECRET_API_KEY");
      if (!key) throw new Error("revenuecat_key_missing");
      const res = await fetch10s(`https://api.revenuecat.com/v1/subscribers/${encodeURIComponent(appUserId)}`, {
        headers: { Authorization: `Bearer ${key}`, Accept: "application/json" },
      });
      if (!res.ok) throw new Error(`revenuecat_${res.status}`);
      return await res.json();
    },
    syncUser: async (userId, entitlements, eventId, snapshotAt) => {
      const { error } = await admin.rpc("subscriptions_sync_user", {
        p_user: userId,
        p_entitlements: entitlements,
        p_event_id: eventId,
        p_snapshot_at: snapshotAt,
      });
      if (error) throw new Error("sync_failed");
    },
  });
});
