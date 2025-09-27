# Soil Monitor Cloud Functions

Firebase Cloud Functions backend for AI-powered soil analysis and recommendations.

## Setup Instructions

### 1. Install Dependencies

```bash
cd functions
npm install
```

### 2. Configure Environment Variables

#### Option A: Firebase Functions Config
```bash
firebase functions:config:set gemini.key="YOUR_GEMINI_API_KEY"
```

#### Option B: Environment Variables (for local development)
```bash
cp .env.example .env
# Edit .env and add your Gemini API key
```

### 3. Get Gemini API Key

1. Go to [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Create a new API key
3. Add it to your environment configuration

### 4. Deploy Functions

```bash
firebase deploy --only functions
```

### 5. Local Development

```bash
# Start Firebase emulators
firebase emulators:start --only functions

# Functions will be available at:
# http://localhost:5001/your-project-id/us-central1/api
```

## API Endpoints

### POST /generateReport
Generates AI-powered soil health reports.

**Payload:**
```json
{
  "current_reading": {
    "temperature": 25.5,
    "humidity": 60.0,
    "ph": 6.8,
    "moisture": 45.0,
    "nitrogen": 120.0,
    "phosphorus": 80.0,
    "potassium": 200.0
  },
  "historical_average_30_days": {
    "temperature": 24.0,
    "humidity": 65.0,
    "ph": 6.5,
    "moisture": 50.0,
    "nitrogen": 110.0,
    "phosphorus": 75.0,
    "potassium": 190.0
  },
  "crop_context": "Chili"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "soil_quality_status": "Good",
    "fertility_index_score": 78,
    "key_observations": "Soil pH is optimal, nitrogen levels are adequate...",
    "crop_suitability_analysis": "Chili crops will thrive in current conditions...",
    "warnings": "No critical warnings."
  }
}
```

### POST /generateRecommendation
Generates AI-powered soil improvement recommendations.

**Payload:**
```json
{
  "current_reading": {
    "temperature": 25.5,
    "humidity": 60.0,
    "ph": 5.2,
    "moisture": 45.0,
    "nitrogen": 80.0,
    "phosphorus": 80.0,
    "potassium": 200.0
  },
  "crop_context": "Chili"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "identified_deficiencies": ["acidic soil", "low nitrogen"],
    "fertilizer_recommendations": [
      {
        "name": "Lime",
        "purpose": "Increase pH levels",
        "application_rate_kg_per_hectare": 2.5
      },
      {
        "name": "Urea",
        "purpose": "Increase nitrogen levels",
        "application_rate_kg_per_hectare": 3.0
      }
    ],
    "step_by_step_guide": [
      "1. Test soil pH and nutrient levels",
      "2. Apply lime to increase pH",
      "3. Apply urea for nitrogen deficiency",
      "4. Water thoroughly after application",
      "5. Monitor soil conditions weekly"
    ]
  }
}
```

### GET /health
Health check endpoint.

**Response:**
```json
{
  "status": "OK",
  "timestamp": "2024-01-15T10:30:00.000Z"
}
```

## Error Handling

All endpoints return consistent error responses:

```json
{
  "success": false,
  "error": "Error message description"
}
```

## Security

- API keys are stored securely in Firebase Functions config
- CORS is configured for the Flutter app
- Input validation is performed on all endpoints
- Rate limiting can be added if needed

## Monitoring

- View logs: `firebase functions:log`
- Monitor performance in Firebase Console
- Set up alerts for function errors

## Troubleshooting

### Common Issues

1. **Gemini API Key Invalid**
   - Verify the API key is correct
   - Check if the key has proper permissions

2. **JSON Parsing Errors**
   - Gemini sometimes returns non-JSON responses
   - Functions include fallback to return raw output

3. **Function Timeout**
   - Increase timeout in firebase.json if needed
   - Optimize prompt length for faster responses

### Debug Mode

Enable debug logging by setting environment variable:
```bash
firebase functions:config:set debug.enabled=true
```
