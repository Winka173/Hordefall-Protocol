// Deletes the signed-in player's account. Their save goes with it through the foreign key.
// Called by the game (Settings › Account › Delete account) and by the web page for people who no longer have the game.
const api = Deno.env.get("SUPABASE_URL") ?? "";
const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
const cors = {
  "access-control-allow-origin": "https://winka.top",
  "access-control-allow-headers": "authorization, apikey, content-type",
  "access-control-allow-methods": "POST, OPTIONS",
};

function answer(body: object, status: number) {
  return new Response(JSON.stringify(body), { status, headers: { ...cors, "content-type": "application/json" } });
}

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") return new Response(null, { headers: cors });
  if (request.method !== "POST") return answer({ error: "method" }, 405);
  const token = (request.headers.get("authorization") ?? "").replace(/^Bearer\s+/i, "");
  if (token.length < 20) return answer({ error: "sign-in" }, 401);
  // Who is asking: the auth server reads the player's own pass.
  const who = await fetch(`${api}/auth/v1/user`, {
    headers: { apikey: serviceKey, authorization: `Bearer ${token}` },
    signal: AbortSignal.timeout(8_000),
  });
  if (!who.ok) return answer({ error: "sign-in" }, 401);
  const id = (await who.json()).id;
  if (typeof id !== "string" || !/^[0-9a-f-]{36}$/.test(id)) return answer({ error: "sign-in" }, 401);
  const gone = await fetch(`${api}/auth/v1/admin/users/${id}`, {
    method: "DELETE",
    headers: { apikey: serviceKey, authorization: `Bearer ${serviceKey}`, "content-type": "application/json" },
    body: JSON.stringify({ should_soft_delete: false }),
    signal: AbortSignal.timeout(8_000),
  });
  if (!gone.ok && gone.status !== 404) return answer({ error: "delete" }, 500);
  await gone.body?.cancel();
  return answer({ deleted: true }, 200);
});
