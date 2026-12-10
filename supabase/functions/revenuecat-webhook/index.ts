// supabase/functions/revenuecat-webhook/index.ts — see handler.ts.
// RevenueCat calls this (verify_jwt = false); the handler checks the
// Authorization header against REVENUECAT_WEBHOOK_AUTH before any work.
import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { serviceRoleClient } from "../_shared/attune_auth.ts";
import { timedFetch } from "../_shared/timed_fetch.ts";
import { handleRevenueCatWebhook } from "./handler.ts";

const fetch10s = timedFetch(10_000);

serve((req) => {
  const admin = serviceRoleClient();
  return handleRevenueCatWebhook(req, {
    authSecret: Deno.env.get("REVENUECAT_WEBHOOK_AUTH"),
    fetchSubscriber: async (appUserId) => {
      const key = Deno.env.get("REVENUECAT_SECRET_API_KEY");
      if (!key) throw new Error("revenuecat_key_missing");
      const res = await fetch10s(`https://api.revenuecat.com/v1/subscribers/${encodeURIComponent(appUserId)}`, {
        headers: { Authorization: `Bearer ${key}`, Accept: "application/json" },
      });
      if (!res.ok) throw new Error(`revenuecat_${res.status}`);
      return await res.json();
    },
    recordEvent: async (id, type, appUserId) => {
      const { data, error } = await admin.rpc("record_revenuecat_event", {
        p_event_id: id,
        p_event_type: type,
        p_app_user_id: appUserId,
      });
      if (error) throw new Error("record_failed");
      return data === true;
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
