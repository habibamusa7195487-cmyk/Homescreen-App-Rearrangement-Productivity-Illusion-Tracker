# Homescreen App Rearrangement Productivity Illusion Tracker

A blockchain-based system that measures the perceived productivity gained by reorganizing mobile device homescreens versus the actual time lost in the process.

## Overview

This project implements smart contracts on the Stacks blockchain to track and analyze the psychology of digital organization behaviors. It quantifies the gap between perceived productivity improvements and actual time investments in homescreen customization.

## Problem Statement

Mobile device users frequently reorganize their homescreens, creating elaborate folder structures and widget layouts under the belief that better organization leads to improved productivity. However, this often results in:

- **Time paradox**: Hours spent organizing to "save time" later
- **Muscle memory disruption**: Frequent reorganization breaks established usage patterns
- **Widget distraction**: "Glanceable" information becomes constant distraction
- **Productivity theater**: Visual organization creates illusion of actual productivity

## Smart Contracts

### 1. muscle-memory-misalignment-detector

Tracks and flags instances when users attempt to interact with apps based on old homescreen layouts, measuring the cognitive cost of frequent reorganization.

**Key Features:**
- Records layout change events with timestamps
- Detects "ghost taps" on previous app locations
- Calculates muscle memory disruption scores
- Provides time-to-recovery metrics

### 2. widget-surface-area-to-distraction-index

Quantifies the relationship between widget screen real estate and actual user distraction patterns, measuring how "glanceable information" affects focus.

**Key Features:**
- Tracks widget configurations and sizes
- Measures interaction frequency vs. intended usage
- Calculates distraction index based on surface area
- Monitors productivity impact over time

## Technical Architecture

### Blockchain Platform
- **Network**: Stacks blockchain
- **Language**: Clarity smart contracts
- **Framework**: Clarinet for development and testing

### Data Structures
- Layout change events with timestamps
- Tap location histories and pattern detection
- Widget configuration tracking
- User productivity metrics

### Privacy Considerations
All data is user-controlled and stored on-chain with user consent. No personally identifiable information is collected beyond what users explicitly provide.

## Use Cases

1. **Personal Productivity Analysis**: Users gain insights into their organization habits
2. **UX Research**: App developers understand real usage patterns
3. **Behavioral Economics**: Researchers study productivity theater phenomena
4. **Digital Wellness**: Users make informed decisions about digital organization

## Development

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Git

### Setup

```bash
# Clone the repository
git clone <repository-url>
cd Homescreen-App-Rearrangement-Productivity-Illusion-Tracker

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Project Structure

```
.
├── contracts/
│   ├── muscle-memory-misalignment-detector.clar
│   └── widget-surface-area-to-distraction-index.clar
├── tests/
│   └── (contract test files)
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Contract Interaction

### Recording Layout Changes
Users can record homescreen reorganization events to begin tracking productivity impact.

### Detecting Misalignments
The system automatically flags when user behavior suggests interaction with "ghost" app locations.

### Viewing Analytics
Users can query their personal metrics to understand the real cost of organization habits.

## Metrics Tracked

- **Organization Time Investment**: Total time spent rearranging homescreens
- **Perceived Productivity Gain**: Self-reported productivity improvements
- **Actual Time Savings**: Measured reduction in app access time
- **Muscle Memory Disruption**: Frequency and severity of misaligned interactions
- **Widget Distraction Score**: Correlation between widget presence and focus disruption
- **Recovery Time**: Duration required to adapt to new layouts

## Future Enhancements

- Cross-device synchronization
- Machine learning predictions for optimal layouts
- Community benchmarking and anonymous comparisons
- Integration with productivity tracking apps
- Gamification elements to encourage mindful organization

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## License

MIT License - See LICENSE file for details

## Acknowledgments

This project explores the intersection of behavioral psychology, productivity culture, and blockchain technology to help users make more informed decisions about their digital organization habits.

---

**Built with Clarity on Stacks**
