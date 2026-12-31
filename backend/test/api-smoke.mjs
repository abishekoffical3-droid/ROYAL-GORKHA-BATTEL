const base = process.env.API_URL ?? "http://127.0.0.1:8080";
const suffix = Math.random().toString(36).slice(2, 9);
const request = async (path, options = {}) => {
  const response = await fetch(`${base}${path}`, {
    ...options,
    headers: { "content-type": "application/json", ...(options.headers ?? {}) }
  });
  const body = await response.json();
  if (!response.ok) throw new Error(`${options.method ?? "GET"} ${path}: ${response.status} ${JSON.stringify(body)}`);
  return body;
};

const first = await request("/v1/auth/register", {
  method: "POST",
  body: JSON.stringify({ username: `ci_${suffix}a`, password: "integration-test-password-01", displayName: "CI Player A" })
});
const second = await request("/v1/auth/register", {
  method: "POST",
  body: JSON.stringify({ username: `ci_${suffix}b`, password: "integration-test-password-02", displayName: "CI Player B" })
});
const auth = (token) => ({ authorization: `Bearer ${token}` });
const profile = await request("/v1/me", { headers: auth(first.accessToken) });
if (profile.user.display_name !== "CI Player A") throw new Error("Profile did not persist.");
await request("/v1/auth/login", {
  method: "POST",
  body: JSON.stringify({ username: first.user.username, password: "integration-test-password-01" })
});
await request("/v1/friends/requests", {
  method: "POST",
  headers: auth(first.accessToken),
  body: JSON.stringify({ username: second.user.username })
});
const inbox = await request("/v1/friends/requests", { headers: auth(second.accessToken) });
if (inbox.requests.length !== 1) throw new Error("Incoming friend request was not persisted.");
await request(`/v1/friends/requests/${first.user.id}/accept`, {
  method: "POST",
  headers: auth(second.accessToken)
});
const friends = await request("/v1/friends", { headers: auth(first.accessToken) });
if (friends.friends.length !== 1) throw new Error("Friendship was not persisted.");
await request("/v1/matchmaking/queue", {
  method: "POST",
  headers: auth(first.accessToken),
  body: JSON.stringify({ mode: "squad", region: "np-kathmandu" })
});
const queue = await request("/v1/matchmaking/queue", { headers: auth(first.accessToken) });
if (queue.queue?.mode !== "squad") throw new Error("Matchmaking queue entry was not persisted.");
await request("/v1/matchmaking/queue", { method: "DELETE", headers: auth(first.accessToken) });
console.log("API integration smoke test passed: register, login, profile, friend inbox, friends and matchmaking queue.");
