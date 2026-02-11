import { serve } from "https://deno.land/std/http/server.ts";

serve(async (req: Request) => {
  const { reference } = await req.json();
  const paystackKey = Deno.env.get("PAYSTACK_SECRET_KEY");

  if (!reference || !paystackKey) {
    return new Response(JSON.stringify({ status: false, message: "Missing reference or key" }), { headers: { "Content-Type": "application/json" }});
  }

  const res = await fetch(`https://api.paystack.co/transaction/verify/${reference}`, {
    method: "GET",
    headers: { Authorization: `Bearer ${paystackKey}` },
  });

  const data = await res.json();

  if (data.status) {
    // Payment verified, update Supabase orders
    await fetch(`https://xuwpwpjiajodtmgxezcs.supabase.co/rest/v1/orders`, {
      method: "PATCH",
      headers: {
        "apikey": Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, // Service role needed to write
        "Authorization": `Bearer ${Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        paid: true
      }),
    });

    return new Response(JSON.stringify({ status: true, message: "Payment verified" }), { headers: { "Content-Type": "application/json" }});
  }

  return new Response(JSON.stringify({ status: false, message: "Payment failed or unverified" }), { headers: { "Content-Type": "application/json" }});
});
