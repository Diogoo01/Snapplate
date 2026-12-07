/**
 * Spike S12 (#22): backend that holds the Gemini key and only serves our app.
 *
 * POST /identify
 *   header X-Firebase-AppCheck: <App Check token from the app>
 *   header X-Photo-Type: image/jpeg | image/png | image/webp
 *   body   <base64 photo, as text>
 * → 200 with the ingredients JSON (evals/schema.json), or an error JSON.
 */
import { createRemoteJWKSet, jwtVerify } from "jose";
import schema from "../../evals/schema.json";
import prompt from "../../evals/prompts/identify-ingredients-v3.txt";

export interface Env {
  GEMINI_API_KEY: string; // secret: `wrangler secret put GEMINI_API_KEY`
  GEMINI_MODEL: string;
  FIREBASE_PROJECT_NUMBER: string;
  FIREBASE_APP_IDS: string; // comma-separated Firebase app IDs allowed to call us
}

const MAX_BODY_BYTES = 4 * 1024 * 1024;
const ALLOWED_MIME = new Set(["image/jpeg", "image/png", "image/webp"]);

// Gemini request body around the photo, encoded once per isolate (bytes, not UTF-16 length:
// the prompt has accented characters).
const encoder = new TextEncoder();
const GEMINI_PREFIX: Record<string, Uint8Array> = Object.fromEntries(
  [...ALLOWED_MIME].map((mime) => [mime, encoder.encode(
    `{"contents":[{"parts":[{"text":${JSON.stringify(prompt)}},{"inline_data":{"mime_type":"${mime}","data":"`,
  )]),
);
const GEMINI_SUFFIX = encoder.encode(`"}}]}],"generationConfig":${JSON.stringify({
  responseMimeType: "application/json", responseJsonSchema: schema, temperature: 0,
})}}`);

// Google's public keys for App Check tokens; jose caches them between requests.
const appCheckKeys = createRemoteJWKSet(new URL("https://firebaseappcheck.googleapis.com/v1/jwks"));

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const url = new URL(request.url);
    if (url.pathname !== "/identify") return error(404, "not_found");
    if (request.method !== "POST") return error(405, "method_not_allowed");

    const appId = await verifyAppCheck(request.headers.get("X-Firebase-AppCheck"), env);
    if (!appId) return error(401, "unauthorized");

    const length = Number(request.headers.get("Content-Length") ?? 0);
    if (!request.body || length === 0) return error(400, "missing_photo");
    if (length > MAX_BODY_BYTES) return error(413, "photo_too_large");

    // The photo arrives as base64 text (body) with its type in X-Photo-Type. To stay within the
    // free plan's 10 ms CPU limit we never read it: it is piped natively into the Gemini request
    // body. Trade-off (spike S12): its content is not validated, so a caller holding a valid
    // App Check token could inject JSON into the request. Checking every byte in JS cost 15-36 ms.
    const mimeType = request.headers.get("X-Photo-Type") ?? "";
    if (!ALLOWED_MIME.has(mimeType)) return error(400, "invalid_photo_type");

    const prefix = GEMINI_PREFIX[mimeType];
    const { readable, writable } = new FixedLengthStream(prefix.byteLength + length + GEMINI_SUFFIX.byteLength);
    const pump = streamGeminiBody(request.body, writable, prefix, GEMINI_SUFFIX);

    const started = Date.now();
    let gemini: Response;
    try {
      gemini = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${env.GEMINI_MODEL}:generateContent`,
        {
          method: "POST",
          headers: { "Content-Type": "application/json", "x-goog-api-key": env.GEMINI_API_KEY },
          body: readable,
        },
      );
    } catch {
      return error((await pump) ? 502 : 400, (await pump) ? "model_unreachable" : "invalid_photo");
    }
    if (!(await pump)) return error(400, "invalid_photo");
    const geminiMs = Date.now() - started;

    // Busy or out of quota: the app should retry later with backoff (S5 finding).
    if (gemini.status === 429) return error(429, "quota_exceeded", geminiMs);
    if (gemini.status === 503) return error(503, "model_busy", geminiMs);
    if (!gemini.ok) return error(502, "model_error", geminiMs);

    const body = (await gemini.json()) as GeminiResponse;
    const text = body.candidates?.[0]?.content?.parts?.[0]?.text;
    if (!text) return error(502, "empty_model_response", geminiMs);

    return new Response(text, {
      headers: { "Content-Type": "application/json", "Server-Timing": `gemini;dur=${geminiMs}` },
    });
  },
} satisfies ExportedHandler<Env>;

/** Returns the calling Firebase app ID if the App Check token is valid, else null. */
async function verifyAppCheck(token: string | null, env: Env): Promise<string | null> {
  if (!token) return null;
  try {
    const { payload } = await jwtVerify(token, appCheckKeys, {
      issuer: `https://firebaseappcheck.googleapis.com/${env.FIREBASE_PROJECT_NUMBER}`,
      audience: `projects/${env.FIREBASE_PROJECT_NUMBER}`,
      algorithms: ["RS256"],
      typ: "JWT",
    });
    const allowed = env.FIREBASE_APP_IDS.split(",").map((id) => id.trim());
    return payload.sub && allowed.includes(payload.sub) ? payload.sub : null;
  } catch {
    return null;
  }
}

/** Writes prefix + photo + suffix using the runtime's native pipe; returns false if it fails. */
async function streamGeminiBody(
  photo: ReadableStream<Uint8Array>, out: WritableStream<Uint8Array>, prefix: Uint8Array, suffix: Uint8Array,
): Promise<boolean> {
  const writer = out.getWriter();
  try {
    await writer.write(prefix);
    writer.releaseLock();
    await photo.pipeTo(out, { preventClose: true });
    const tail = out.getWriter();
    await tail.write(suffix);
    await tail.close();
    return true;
  } catch {
    await writer.abort("invalid photo").catch(() => {});
    return false;
  }
}

function error(status: number, code: string, geminiMs?: number): Response {
  const headers: Record<string, string> = {};
  if (geminiMs !== undefined) headers["Server-Timing"] = `gemini;dur=${geminiMs}`;
  return Response.json({ error: code }, { status, headers });
}

interface GeminiResponse {
  candidates?: { content?: { parts?: { text?: string }[] } }[];
}
