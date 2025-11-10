# Urban-Mobility-Pass

A unified blockchain-based mobility pass system enabling seamless access to buses, trains, and bikes with automated usage-based fare settlement among operators. This solution provides a single pass for all urban transportation modes while ensuring fair revenue distribution through validated tap data.

## Overview

The Urban-Mobility-Pass system revolutionizes urban transportation by providing passengers with a single pass that works across all transit modes—buses, trains, and bike-sharing services. The system automatically tracks usage through validated taps and intelligently distributes fares among participating operators based on actual service consumption.

## System Architecture

### pass-registry Contract

The pass-registry contract manages pass issuance, refills, and zone/time-based access rules:

- **Pass Issuance**: Create new mobility passes with unique identifiers
- **Pass Refills**: Add credit to existing passes
- **Zone Management**: Define and enforce geographical zone restrictions
- **Time Rules**: Implement time-based validity and peak/off-peak pricing
- **Pass Types**: Support various pass types (daily, weekly, monthly, pay-per-ride)
- **Balance Tracking**: Monitor pass credits and usage limits

### fare-router Contract

The fare-router contract handles fare splitting and settlement among operators:

- **Tap Validation**: Verify and record passenger taps across services
- **Operator Registration**: Register transit operators (bus, train, bike companies)
- **Fare Calculation**: Compute fares based on distance, zones, and time
- **Revenue Distribution**: Split collected fares among operators proportionally
- **Settlement Processing**: Automate periodic settlement transactions
- **Usage Analytics**: Track ridership patterns and operator performance

## Key Features

### Unified Access

- **Single Pass**: One pass for buses, trains, and bikes
- **Seamless Experience**: Tap-in/tap-out across all services
- **Real-Time Balance**: Instant balance updates after each journey
- **Auto-Reload**: Optional automatic refill when balance is low
- **Multi-Device**: Link pass to mobile app and physical card

### Smart Fare Management

- **Dynamic Pricing**: Adjust fares based on time, distance, and zones
- **Fare Capping**: Daily and weekly maximum fare limits
- **Transfer Credits**: Discounted or free transfers between modes
- **Zone-Based Pricing**: Pay only for zones traveled
- **Peak/Off-Peak**: Different rates for rush hour vs. normal hours

### Fair Revenue Distribution

- **Usage-Based Split**: Operators paid based on actual service provided
- **Validated Taps**: Only completed journeys generate revenue
- **Transparent Accounting**: All transactions recorded on-chain
- **Automated Settlement**: No manual reconciliation required
- **Real-Time Tracking**: Operators see revenue accumulate in real-time

## How It Works

### 1. Pass Registration

Passengers register for a mobility pass:
1. Choose pass type (pay-per-ride, daily, weekly, monthly)
2. Select zones and services needed
3. Add initial credit to pass
4. Receive unique pass identifier
5. Link to mobile app or physical card

### 2. Service Access

When using transportation:
1. Passenger taps in at entry point (bus, train station, bike dock)
2. System validates pass status and balance
3. Journey is logged with timestamp and location
4. Passenger taps out at destination
5. Fare is calculated and deducted from pass
6. Balance is updated instantly

### 3. Fare Calculation

System determines appropriate fare:
1. Calculate distance/zones traveled
2. Check time of day (peak/off-peak)
3. Apply pass type discounts
4. Consider transfer credits
5. Apply fare caps if applicable
6. Deduct from pass balance

### 4. Revenue Distribution

Automated settlement among operators:
1. Collect all validated taps for settlement period
2. Calculate each operator's share based on service provided
3. Apply revenue-sharing agreements
4. Process settlement transactions
5. Update operator balances
6. Generate settlement reports

## Contract Functions

### pass-registry

**Public Functions:**
- `register-pass` - Create new pass with type and zones
- `refill-pass` - Add credit to existing pass
- `update-pass-zones` - Modify zone access for pass
- `deactivate-pass` - Suspend or cancel pass
- `set-zone-rules` - Configure zone boundaries and pricing
- `set-time-rules` - Define peak/off-peak hours and rates

**Read-Only Functions:**
- `get-pass` - Retrieve pass details and current balance
- `get-pass-balance` - Query remaining credit
- `is-pass-valid` - Check if pass is active and has sufficient balance
- `get-zone-rules` - Get zone configuration
- `get-time-rules` - Query time-based pricing rules
- `calculate-fare` - Estimate fare for a journey

### fare-router

**Public Functions:**
- `register-operator` - Add new transit operator
- `record-tap` - Log passenger tap (in or out)
- `process-settlement` - Execute revenue distribution
- `update-operator-share` - Modify revenue split percentages
- `validate-journey` - Confirm completed journey

**Read-Only Functions:**
- `get-operator` - Retrieve operator information
- `get-tap-record` - Query specific tap entry
- `get-journey` - Get journey details
- `calculate-operator-share` - Compute revenue for operator
- `get-pending-settlement` - View unsettled amounts
- `get-operator-revenue` - Query total operator earnings

## Use Cases

### Daily Commuters

- **Fixed Routes**: Monthly pass with unlimited rides in home zones
- **Multi-Modal**: Combine train, bus, and bike for complete journey
- **Cost Savings**: Automatic fare capping ensures best price
- **Convenience**: Single payment method across all services

### Occasional Users

- **Pay-Per-Ride**: Only pay for journeys taken
- **Flexibility**: Access any service as needed
- **No Commitment**: No monthly fees or contracts
- **Fair Pricing**: Only charged for actual usage

### Tourists

- **Visitor Passes**: Special tourist passes with unlimited rides
- **Simple Access**: No need to understand each service's payment system
- **Zone Coverage**: Passes cover popular tourist areas
- **Multi-Day Options**: 1-day, 3-day, 7-day passes available

### Transit Operators

- **Expanded Reach**: Access to integrated network of passengers
- **Fair Revenue**: Paid based on actual service provided
- **Reduced Overhead**: No cash handling or ticket machines needed
- **Data Insights**: Understand ridership patterns and demand

## Benefits

**For Passengers:**
- Simplified payment across all transit modes
- Best price guarantee through fare capping
- Real-time balance tracking
- Seamless transfers between services
- Mobile and contactless options

**For Transit Operators:**
- Automated revenue collection
- Fair usage-based payment distribution
- Reduced operational costs
- Improved ridership data
- Enhanced service integration

**For Cities:**
- Increased public transit usage
- Reduced traffic congestion
- Lower emissions from private vehicles
- Better transportation planning data
- Improved urban mobility

## Technical Specifications

- **Blockchain**: Stacks (Bitcoin-anchored)
- **Smart Contracts**: Clarity language
- **Pass Storage**: On-chain balance and rules
- **Tap Validation**: Cryptographic verification
- **Settlement**: Automated periodic distribution
- **Integration**: API for operator systems

## Security Features

- **Cryptographic IDs**: Unique pass identifiers
- **Tap Verification**: Prevent fraud and double-tapping
- **Balance Protection**: Secure credit storage
- **Operator Authentication**: Verified operators only
- **Immutable Records**: Complete audit trail
- **Settlement Validation**: Multi-party verification

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Stacks wallet
- Understanding of Clarity smart contracts

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
clarinet test

# Deploy to testnet
clarinet deploy --testnet
```

## Testing

The project includes comprehensive test coverage:
- Pass registration and refills
- Zone and time rule validation
- Tap recording and journey completion
- Fare calculation accuracy
- Revenue distribution fairness
- Edge cases and error handling

## Future Enhancements

- Mobile app integration with NFC
- AI-powered route optimization
- Carbon credit rewards for eco-friendly choices
- Integration with ride-sharing services
- Smart contracts for parking
- Predictive fare estimation
- Multi-city pass compatibility
- Loyalty rewards program

## Integration Partners

The system can integrate with:
- Transit agency management systems
- Mobile payment platforms
- Bike-sharing networks
- Real-time transit tracking apps
- City transportation APIs

## Regulatory Compliance

Designed to comply with:
- Public transit regulations
- Payment card industry (PCI) standards
- Data privacy laws (GDPR, etc.)
- Accessibility requirements
- Consumer protection regulations

## Revenue Model

- **Transaction Fees**: Small fee on each journey
- **Operator Subscriptions**: Monthly fees for system access
- **Premium Features**: Advanced analytics and reporting
- **White-Label Solutions**: Custom deployments for cities

## Contributing

Contributions are welcome! Please ensure:
- All tests pass
- Code follows Clarity best practices
- Documentation is updated
- Changes maintain backward compatibility

## License

MIT License - See LICENSE file for details

## Support

For questions or issues:
- Open a GitHub issue
- Contact support team
- Check documentation

## Disclaimer

This system facilitates transportation payment but does not replace legal obligations for transit operators. Operators remain responsible for service quality, safety, and regulatory compliance.
