const express = require('express');
const cors = require('cors');
const fetch = require('node-fetch');
require('dotenv').config();

const app = express();

// Middleware
app.use(cors({ origin: true }));
app.use(express.json());

// Gemini API configuration
const GEMINI_ENDPOINT = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent';
const GEMINI_API_KEY = process.env.GEMINI_API_KEY;

// Helper function to call Gemini AI
async function callGemini(prompt) {
  try {
    const body = {
      contents: [{
        parts: [{
          text: prompt
        }]
      }],
      generationConfig: {
        temperature: 0.7,
        topK: 40,
        topP: 0.95,
        maxOutputTokens: 1024,
      }
    };

    const response = await fetch(`${GEMINI_ENDPOINT}?key=${GEMINI_API_KEY}`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(body),
    });

    if (!response.ok) {
      throw new Error(`Gemini API error: ${response.status} ${response.statusText}`);
    }

    const data = await response.json();
    
    // Extract the generated text
    const generatedText = data?.candidates?.[0]?.content?.parts?.[0]?.text;
    
    if (!generatedText) {
      throw new Error('No generated text received from Gemini');
    }

    return generatedText;
  } catch (error) {
    console.error('Error calling Gemini:', error);
    throw error;
  }
}

// POST /generateReport endpoint
app.post('/generateReport', async (req, res) => {
  try {
    const { current_reading, historical_average_30_days, crop_context } = req.body;

    if (!current_reading || !crop_context) {
      return res.status(400).json({
        success: false,
        error: 'Missing required fields: current_reading and crop_context are required'
      });
    }

    const prompt = `Analyze the following soil health data for a ${crop_context} farm and generate a professional soil health report.

Role: You are an expert agronomist with 20+ years of experience in soil science and crop management.

Format: Respond in JSON only, with the following exact keys: "soil_quality_status", "fertility_index_score", "key_observations", "crop_suitability_analysis", "warnings".

Data:

Current Sensor Reading: ${JSON.stringify(current_reading)}

30-Day Historical Average: ${JSON.stringify(historical_average_30_days || {})}

Instructions:

- soil_quality_status: one of "Excellent", "Good", "Moderate", "Poor", "Critical"
- fertility_index_score: number between 0-100
- key_observations: bullet points comparing current to historical trends
- crop_suitability_analysis: specific analysis for ${crop_context} mentioning pH, N, P, K, moisture requirements
- warnings: any critical issues or "No critical warnings."

Return JSON ONLY with no extra commentary or markdown formatting.`;

    const modelOutput = await callGemini(prompt);
    
    // Try to parse JSON output
    let parsed;
    try {
      // Clean the output to extract JSON
      const jsonMatch = modelOutput.match(/\{[\s\S]*\}/);
      const jsonString = jsonMatch ? jsonMatch[0] : modelOutput;
      parsed = JSON.parse(jsonString);
    } catch (e) {
      console.log('Failed to parse JSON, returning raw output:', modelOutput);
      parsed = { raw: modelOutput };
    }

    return res.json({
      success: true,
      data: parsed
    });

  } catch (err) {
    console.error('Error in generateReport:', err);
    return res.status(500).json({
      success: false,
      error: err.message
    });
  }
});

// POST /generateRecommendation endpoint
app.post('/generateRecommendation', async (req, res) => {
  try {
    const { current_reading, crop_context } = req.body;

    if (!current_reading || !crop_context) {
      return res.status(400).json({
        success: false,
        error: 'Missing required fields: current_reading and crop_context are required'
      });
    }

    const prompt = `Based on the following soil data for a ${crop_context} farm, act as an expert agronomist and generate a detailed, actionable soil improvement plan.

Format: JSON with the following exact keys: "identified_deficiencies", "fertilizer_recommendations", "step_by_step_guide".

Data:

Current Sensor Reading: ${JSON.stringify(current_reading)}

Instructions:

- identified_deficiencies: array of strings with parameter and status (e.g., ["acidic soil", "low nitrogen", "poor drainage"])
- fertilizer_recommendations: array of objects with {name, purpose, application_rate_kg_per_hectare}
- step_by_step_guide: array of numbered steps as strings for application and post-care

Focus on practical, cost-effective solutions suitable for ${crop_context} cultivation.

Return JSON ONLY with no extra commentary or markdown formatting.`;

    const modelOutput = await callGemini(prompt);
    
    // Try to parse JSON output
    let parsed;
    try {
      // Clean the output to extract JSON
      const jsonMatch = modelOutput.match(/\{[\s\S]*\}/);
      const jsonString = jsonMatch ? jsonMatch[0] : modelOutput;
      parsed = JSON.parse(jsonString);
    } catch (e) {
      console.log('Failed to parse JSON, returning raw output:', modelOutput);
      parsed = { raw: modelOutput };
    }

    return res.json({
      success: true,
      data: parsed
    });

  } catch (err) {
    console.error('Error in generateRecommendation:', err);
    return res.status(500).json({
      success: false,
      error: err.message
    });
  }
});

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ status: 'OK', timestamp: new Date().toISOString() });
});

// Export the Express app as a Firebase Cloud Function
exports.api = app;
