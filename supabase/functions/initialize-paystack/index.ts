// import { serve } from "https://deno.land/std/http/server.ts";

// // serve(async (req) => {
// serve(async (req: Request) => {
//     const paystackKey = Deno.env.get("PAYSTACK_SECRET_KEY");
//     console.log("PAYSTACK SECRET KEY:", Deno.env.get("PAYSTACK_SECRET_KEY"));


//   console.log(
//     "Paystack key prefix:",
//     paystackKey ? paystackKey.slice(0, 8) : "UNDEFINED"
//   );

  
// if (!paystackKey) {
//   console.log("PAYSTACK_SECRET_KEY is undefined!");
//   return new Response(JSON.stringify({status: false, message: "Missing Paystack key"}), {
//     headers: { "Content-Type": "application/json" },
//   });
// }

//   // if (!paystackKey) {
//   //   return new Response(
//   //     JSON.stringify({ error: "Paystack key missing" }),
//   //     { status: 500 }
//   //   );
//   // }
// //     const paystackKey = Deno.env.get("sk_test_9a75aee24cd5087dab420b7a3f511d4e097adda8");

// //   console.log(
// //     "Paystack key prefix:",
// //     paystackKey?.slice(0, 8)
// //   );

// //   const key = Deno.env.get("PAYSTACK_SECRET_KEY");
// // console.log("KEY CHECK:", key ? key.slice(0, 10) : "UNDEFINED");


//   const { email, amount, reference } = await req.json();

//   const paystackRes = await fetch(
//   "https://api.paystack.co/transaction/initialize",
//   {
//     method: "POST",
//     headers: {
//       Authorization: `Bearer ${paystackKey}`,
//       "Content-Type": "application/json",
//     },
//     body: JSON.stringify({ email, amount, reference, currency: "NGN" }),
//   }
// );

//   const paystackRes = await fetch(
//     "https://api.paystack.co/transaction/initialize",
//     {
//       method: "POST",
//       headers: {
//         Authorization: `Bearer ${Deno.env.get("sk_test_9a75aee24cd5087dab420b7a3f511d4e097adda8")}`,
//         "Content-Type": "application/json",
//       },
//       body: JSON.stringify({
//         email,
//         amount,
//         reference,
//         currency: "NGN",
//       }),
//     }
//   );

//   const data = await paystackRes.json();

//   return new Response(JSON.stringify(data), {
//     headers: { "Content-Type": "application/json" },
//   });
// });

import { serve } from "https://deno.land/std/http/server.ts";

serve(async (req: Request) => {
  const paystackKey = Deno.env.get("PAYSTACK_SECRET_KEY");

  console.log("PAYSTACK SECRET KEY prefix:", paystackKey ? paystackKey.slice(0, 8) : "UNDEFINED");

  if (!paystackKey) {
    console.log("PAYSTACK_SECRET_KEY is undefined!");
    return new Response(JSON.stringify({ status: false, message: "Missing Paystack key" }), {
      headers: { "Content-Type": "application/json" },
    });
  }

  const { email, amount, reference } = await req.json();

  const paystackRes = await fetch("https://api.paystack.co/transaction/initialize", {
    method: "POST",
    headers: {
      Authorization: `Bearer ${paystackKey}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      email,
      amount,
      reference,
      currency: "NGN",
      callback_url: "myapp://verify-payment?reference=UNIQUE_REF",
    }),
  });

  const data = await paystackRes.json();

  return new Response(JSON.stringify(data), {
    headers: { "Content-Type": "application/json" },
  });
});


