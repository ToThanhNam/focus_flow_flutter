// supabase/functions/r2-signed-url/index.ts
import { serve } from "https://deno.land/std@0.177.0/http/server.ts"
import { AwsClient } from "https://deno.land/x/aws_sign_v4@1.0.2/mod.ts"

const R2_ACCOUNT_ID = Deno.env.get("R2_ACCOUNT_ID")!
const R2_ACCESS_KEY = Deno.env.get("R2_ACCESS_KEY")!
const R2_SECRET_KEY = Deno.env.get("R2_SECRET_KEY")!
const R2_BUCKET = "focusflow-attachments"

const r2 = new AwsClient({
  accessKeyId: R2_ACCESS_KEY,
  secretAccessKey: R2_SECRET_KEY,
  region: "auto",
  service: "s3",
})

serve(async (req) => {
  const { action, path } = await req.json()
  const url = `https://${R2_ACCOUNT_ID}.r2.cloudflarestorage.com/${R2_BUCKET}/${path}`

  if (action === "upload") {
    const signed = await r2.sign(new Request(url, { method: "PUT" }), {
      aws: { signQuery: true },
    })
    return new Response(JSON.stringify({ signedUrl: signed.url.toString() }))
  }

  if (action === "download") {
    const signed = await r2.sign(new Request(url, { method: "GET" }), {
      aws: { signQuery: true },
    })
    return new Response(JSON.stringify({ signedUrl: signed.url.toString() }))
  }

  return new Response("Invalid action", { status: 400 })
})
