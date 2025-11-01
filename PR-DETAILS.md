## Summary

This PR implements two smart contracts that measure the psychology of homescreen organization behaviors. The system tracks the gap between perceived productivity improvements and actual time costs of digital organization habits.

## Changes

### New Contracts

**muscle-memory-misalignment-detector.clar** (295 lines)
- Tracks layout change events with timestamp and reorganization reasoning
- Records "ghost tap" incidents when users tap old app locations
- Calculates muscle memory disruption scores based on misalignment frequency
- Monitors time-to-recovery metrics for layout adaptation
- Provides user profile management with activation states

**widget-surface-area-to-distraction-index.clar** (408 lines)
- Tracks widget configurations including dimensions and screen positions
- Logs interaction events with productivity and duration metrics
- Calculates distraction scores based on excess glances vs. intended usage
- Analyzes correlation between widget surface area and distraction patterns
- Generates daily focus summaries and surface area recommendations

## Features

### Muscle Memory Tracking
- User registration and profile management
- Layout change event recording with full context
- App location tracking across different layouts
- Ghost tap detection with coordinate and recovery time data
- Disruption index calculation (misaligned taps / total taps × 100)
- Adaptation detection (considers user adapted when disruption < 5%)

### Widget Distraction Analysis
- Widget configuration management (max 50 per user)
- Interaction logging with productivity classification
- Distraction metrics based on excess vs. intended glances
- Focus score calculation (productive interactions / total × 100)
- Surface area impact analysis with recommendations
- Daily summary tracking for long-term pattern analysis

## Data Structures

### Maps
- `user-profiles` / `widget-users`: Core user data and tracking state
- `layout-changes`: Historical record of all reorganization events
- `widget-configs`: Complete widget specifications and settings
- `ghost-taps` / `interaction-logs`: Detailed event tracking
- `disruption-scores` / `distraction-metrics`: Calculated analytics
- `daily-summaries` / `surface-area-analysis`: Aggregated insights

### Read-Only Functions
All data maps have corresponding getter functions for querying user-specific data, plus global statistics counters for total users, layouts, interactions, and events.

## Technical Details

### Error Handling
- Custom error codes for owner-only, not-found, invalid-input, unauthorized, and duplicate-entry scenarios
- Profile activation checks before allowing data modifications
- Input validation for coordinates, dimensions, and count values

### Privacy & Control
- All data is user-scoped with principal-based access control
- Users can deactivate profiles or pause tracking at any time
- No cross-user data access or aggregation without explicit consent

## Testing

Contracts validated with `clarinet check`:
- ✔ 2 contracts checked
- All syntax and type checks passed
- 38 warnings for potentially unchecked data (expected for user input parameters)

## Use Cases

1. **Personal Insights**: Users understand real costs of organization habits
2. **Behavioral Research**: Data for productivity theater phenomenon studies  
3. **UX Optimization**: App developers learn actual vs. perceived usability
4. **Digital Wellness**: Evidence-based decisions about screen organization

## Future Enhancements

- Cross-device layout synchronization
- Machine learning for optimal layout prediction
- Anonymous community benchmarking
- Integration with productivity and time-tracking apps
- Gamification for mindful organization habits

---

**Contract Lines**: 295 + 408 = 703 total lines of Clarity code  
**Validation**: All checks passed with clarinet check  
**No Dependencies**: Self-contained contracts with no cross-contract calls or traits
