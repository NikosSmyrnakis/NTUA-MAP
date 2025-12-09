const { onCall, HttpsError } = require("firebase-functions/v2/https");
const logger = require("firebase-functions/logger");
const { defineSecret } = require("firebase-functions/params");

// 1) Secret που θα κρατήσει το Gemini key
const GEMINI_API_KEY = defineSecret("GEMINI_API_KEY");

exports.askGemini = onCall(
  { secrets: [GEMINI_API_KEY] },
  async (request) => {
    // προαιρετικά: θέλω user logged in
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Login required.");
    }

    const prompt = request.data?.prompt;
    if (!prompt || prompt.trim().isEmpty) {
      throw new HttpsError("invalid-argument", "Prompt is required.");
    }

    const apiKey = GEMINI_API_KEY.value();

    try {
      // Gemini REST call
      const url =
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=" +
        apiKey;

      const res = await fetch(url, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [{ parts: [{ text: prompt }] }],
        }),
      });

      const json = await res.json();

      if (!res.ok) {
        logger.error("Gemini error", json);
        throw new HttpsError("internal", "Gemini API error.");
      }

      const text =
        json?.candidates?.[0]?.content?.parts?.[0]?.text ??
        "Δεν έχω απάντηση.";

      return { text };
    } catch (e) {
      logger.error(e);
      throw new HttpsError("internal", "Server error.");
    }
  }
);

