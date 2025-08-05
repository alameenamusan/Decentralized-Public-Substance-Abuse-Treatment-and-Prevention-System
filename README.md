# Decentralized Public Substance Abuse Treatment and Prevention System

A comprehensive blockchain-based system for managing substance abuse treatment and prevention services using Clarity smart contracts on the Stacks blockchain.

## System Overview

This system consists of five interconnected smart contracts that manage different aspects of substance abuse treatment and prevention:

### 1. Treatment Facility Capacity Monitoring (`facility-capacity.clar`)
- Tracks available beds in rehabilitation centers
- Manages facility registrations and capacity updates
- Monitors occupancy rates and waiting lists
- Provides real-time availability data

### 2. Medication-Assisted Treatment (`medication-treatment.clar`)
- Manages methadone and suboxone distribution programs
- Tracks patient prescriptions and dosages
- Monitors medication inventory
- Ensures compliance with treatment protocols

### 3. Needle Exchange Program Coordination (`needle-exchange.clar`)
- Operates harm reduction services for drug users
- Tracks needle distribution and collection
- Manages program locations and schedules
- Monitors program effectiveness metrics

### 4. Recovery Support Services (`recovery-support.clar`)
- Coordinates job training and housing for individuals in recovery
- Manages program enrollments and completions
- Tracks success rates and outcomes
- Connects individuals with appropriate services

### 5. Substance Abuse Prevention Education (`prevention-education.clar`)
- Manages school and community drug prevention programs
- Tracks educational sessions and attendance
- Monitors program effectiveness
- Coordinates resource distribution

## Key Features

- **Decentralized Management**: No single point of failure
- **Transparent Operations**: All activities recorded on blockchain
- **Privacy Protection**: Sensitive data handled with care
- **Real-time Monitoring**: Live capacity and availability tracking
- **Compliance Tracking**: Automated regulatory compliance
- **Data Analytics**: Built-in metrics and reporting

## Contract Architecture

Each contract is designed to be:
- **Self-contained**: No cross-contract dependencies
- **Secure**: Proper access controls and validation
- **Efficient**: Optimized for gas usage
- **Scalable**: Designed to handle growing demand
- **Auditable**: Complete transaction history

## Data Types

### Common Data Structures
- **Facilities**: Treatment centers and service providers
- **Patients**: Individuals receiving services (anonymized)
- **Programs**: Specific treatment or prevention initiatives
- **Resources**: Medications, supplies, and materials
- **Metrics**: Performance and outcome measurements

## Access Control

The system implements role-based access control:
- **System Admin**: Overall system management
- **Facility Admin**: Facility-specific operations
- **Healthcare Provider**: Patient care and treatment
- **Program Coordinator**: Program management
- **Public**: Read-only access to aggregate data

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for testing

### Installation
1. Clone the repository
2. Install dependencies: \`npm install\`
3. Run tests: \`npm test\`
4. Deploy contracts: \`clarinet deploy\`

### Testing
The system includes comprehensive tests using Vitest:
- Unit tests for each contract function
- Integration tests for system workflows
- Performance tests for scalability
- Security tests for access control

## Usage Examples

### Register a Treatment Facility
\`\`\`clarity
(contract-call? .facility-capacity register-facility
"Recovery Center A"
u50
"123 Main St"
"inpatient")
\`\`\`

### Update Medication Inventory
\`\`\`clarity
(contract-call? .medication-treatment update-inventory
"methadone"
u1000
u50)
\`\`\`

### Schedule Prevention Program
\`\`\`clarity
(contract-call? .prevention-education schedule-program
"Drug Awareness Week"
"Lincoln High School"
u1640995200)
\`\`\`

## Monitoring and Analytics

The system provides comprehensive monitoring capabilities:
- Real-time capacity tracking
- Treatment outcome metrics
- Program effectiveness analysis
- Resource utilization reports
- Compliance monitoring

## Security Considerations

- All sensitive patient data is anonymized
- Access controls prevent unauthorized operations
- Input validation prevents malicious data
- Audit trails maintain complete transaction history
- Regular security assessments recommended

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For technical support or questions:
- Create an issue in the repository
- Contact the development team
- Review the documentation

## Roadmap

### Phase 1 (Current)
- Core contract deployment
- Basic functionality implementation
- Initial testing and validation

### Phase 2
- Advanced analytics and reporting
- Mobile application integration
- Enhanced privacy features

### Phase 3
- AI-powered treatment recommendations
- Predictive analytics for prevention
- Integration with external health systems
- 
