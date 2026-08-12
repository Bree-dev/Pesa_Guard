# Implementation Plan - Truly Dynamic AI Recommendations and Categorization

The current logic for investment recommendations and spending categorization uses hardcoded rules and strings. I will upgrade these features to leverage Gemini AI for personalized financial insights and intelligent transaction grouping.

## User Review Required

> [!IMPORTANT]
> - **AI-Driven Recommendations**: I will add a new asynchronous flow to fetch personalized investment advice from Gemini. This means recommendations will no longer appear instantly but will be much more tailored to the user's actual spending habits.
> - **Structured AI Output**: I will use Gemini's "JSON Mode" to ensure the AI returns data in a format the app can understand and display cleanly.

## Proposed Changes

### [Utils]

#### [MODIFY] [pesaguard_ai_service.dart](file:///home/bree/Desktop/pesaguard/lib/core/utils/pesaguard_ai_service.dart)
- Add `getStructuredInvestmentAdvice` method.
- Configure it to use `responseMimeType: 'application/json'` for reliable parsing.
- Update system instructions to focus on generating `InvestmentModel` compatible JSON.

### [State Management]

#### [MODIFY] [financial_provider.dart](file:///home/bree/Desktop/pesaguard/lib/presentation/state/financial_provider.dart)
- **Dynamic Recommendations**:
    - Add `List<InvestmentModel> _dynamicRecommendations = []`.
    - Add `bool _isLoadingRecommendations = false`.
    - Add `fetchAiRecommendations()` method that calls the AI service and parses the JSON.
    - Call `fetchAiRecommendations()` whenever the balance or transactions change significantly.
- **Improved Categorization**:
    - Enhance `getCategorySpending()` with a broader set of keywords and a "Smart Fallback" logic.

### [Screens]

#### [MODIFY] [home_screen.dart](file:///home/bree/Desktop/pesaguard/lib/presentation/screens/home_screen.dart)
- Update the recommendation display (if applicable) to show a loading state while AI is "thinking."

## Verification Plan

### Automated Tests
- Run `analyze_file` to ensure JSON parsing and asynchronous logic are correct.

### Manual Verification
- Verify that the app shows "AI is generating personalized tips..." then displays specific Kenyan investment advice (e.g., mentioning specific Saccos or MMFs).
- Verify that categorization correctly handles new transaction types added via the simulator.
