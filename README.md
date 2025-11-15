# Municipal Residential Lead Water Service Line Replacement System

## Overview

The Municipal Residential Lead Water Service Line Replacement System is a blockchain-based public health platform designed to identify lead pipes, coordinate replacement projects, and protect drinking water safety. This smart contract solution provides transparent tracking of lead service line replacement efforts, ensuring accountability and efficient resource allocation for municipal water infrastructure improvements.

## Purpose

Lead water service lines pose serious public health risks, particularly to children and pregnant women. This system leverages blockchain technology to:

- **Identify Lead Service Lines**: Systematically inventory and track lead pipes in municipal water systems
- **Prioritize Replacements**: Implement data-driven prioritization for maximum public health impact
- **Coordinate Construction**: Manage replacement projects from planning through completion
- **Track Completion**: Maintain accurate records of replacement progress and outcomes
- **Ensure Water Safety**: Document water quality improvements and lead testing results

## Key Features

### Service Line Inventory Management
- Register properties with service line material identification
- Track lead service line locations throughout the municipality
- Document service line age, condition, and replacement priority
- Maintain historical records of service line materials

### Property & Resident Management
- Register property addresses and owner information
- Link residents to properties for notification purposes
- Track vulnerable populations (children, pregnant women)
- Manage property eligibility for replacement programs

### Replacement Project Coordination
- Create replacement project records with scope and timeline
- Assign contractors and track project status
- Document construction phases and completion
- Link multiple properties to coordinated projects
- Track project costs and funding sources

### Prioritization Engine
- Assign priority scores based on health risk factors
- Consider property characteristics (schools, daycares)
- Account for lead test results and exceedances
- Implement equity considerations in prioritization
- Update priorities based on new information

### Water Testing & Quality Monitoring
- Record lead test results before and after replacement
- Track compliance with EPA Lead and Copper Rule
- Document water quality improvements
- Monitor action level exceedances
- Maintain testing history for regulatory reporting

### Contractor Management
- Register certified contractors for replacement work
- Track contractor credentials and licenses
- Link contractors to specific projects
- Monitor contractor performance and completion rates
- Maintain contractor compliance records

### Funding & Financial Tracking
- Document funding sources (federal, state, local grants)
- Track project costs and budget allocation
- Monitor program expenditures
- Support grant reporting requirements
- Ensure financial transparency

### Community Engagement
- Track resident notifications and communications
- Document educational outreach efforts
- Record resident consent for replacement
- Maintain complaint and inquiry records
- Support public transparency initiatives

## Smart Contract Architecture

The system consists of a primary smart contract: `lead-line-replacement-coordinator`

### Core Functions

#### Inventory Management
- `register-service-line`: Document service line materials and locations
- `update-service-line-material`: Correct material identification after verification
- `mark-line-for-replacement`: Flag lead lines requiring replacement

#### Property Management
- `register-property`: Add properties to the system with address and owner
- `link-resident-to-property`: Associate residents with properties
- `update-property-priority`: Adjust replacement priority scores

#### Project Coordination
- `create-replacement-project`: Initiate new replacement project
- `assign-contractor`: Link certified contractor to project
- `update-project-status`: Track project progress through phases
- `complete-project`: Finalize project with completion documentation
- `link-property-to-project`: Associate properties with projects

#### Water Testing
- `record-lead-test`: Document lead test results
- `record-post-replacement-test`: Track water quality after replacement
- `check-compliance-status`: Verify Lead and Copper Rule compliance

#### Contractor Management
- `register-contractor`: Add certified contractors to approved list
- `update-contractor-status`: Manage contractor active/inactive status
- `get-contractor-projects`: Retrieve contractor work history

#### Prioritization
- `calculate-priority-score`: Determine replacement priority
- `prioritize-by-vulnerability`: Flag high-risk properties
- `get-priority-list`: Generate ranked replacement list

#### Reporting & Retrieval
- `get-service-line-details`: Retrieve complete service line records
- `get-project-status`: Check replacement project progress
- `get-property-history`: View complete property replacement history
- `generate-compliance-report`: Create regulatory compliance reports

## Data Structures

### Service Line Record
- Service line ID
- Property address
- Material type (lead, copper, galvanized, unknown)
- Installation date estimate
- Condition assessment
- Replacement priority score
- Current status

### Property Record
- Property ID
- Street address
- Owner name and contact
- Property type (residential, school, daycare)
- Vulnerable population present
- Notification status
- Replacement consent

### Replacement Project
- Project ID
- Project name
- Start date and target completion date
- Contractor assignment
- Project status (planned, in-progress, completed)
- Number of lines replaced
- Total cost
- Funding sources

### Lead Test Result
- Test ID
- Property ID
- Sample date
- Lead concentration (ppb)
- EPA action level status
- Pre/post replacement indicator
- Laboratory reference

### Contractor Record
- Contractor ID
- Company name
- License number
- Certification status
- Active status
- Projects completed
- Performance rating

## Security Features

- **Access Control**: Role-based permissions for municipal staff, contractors, and administrators
- **Data Integrity**: Blockchain ensures records cannot be altered inappropriately
- **Audit Trail**: Complete history of all inventory changes and project activities
- **Public Transparency**: Selected data available for public inquiry
- **Regulatory Compliance**: Built-in support for EPA reporting requirements

## Use Cases

1. **Lead Line Identification**: Municipal water utility systematically inventories service line materials across the system
2. **Priority-Based Replacement**: City prioritizes replacements based on health risks, targeting schools and homes with children first
3. **Grant Management**: Municipality tracks federal IIJA funding utilization for lead line replacement
4. **Regulatory Reporting**: Generate compliance reports for EPA Lead and Copper Rule Revisions (LCRR)
5. **Resident Communication**: Track notification of affected residents and obtain replacement consent
6. **Contractor Performance**: Monitor contractor completion rates and quality metrics
7. **Water Quality Verification**: Document water safety improvements after replacement

## Technical Requirements

- **Blockchain Platform**: Stacks blockchain
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet
- **Node Version**: Compatible with Stacks 2.0+

## Getting Started

### Prerequisites
- Clarinet installed
- Stacks wallet for deployment
- Basic understanding of Clarity smart contracts
- Familiarity with municipal water systems and lead service line issues

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd Municipal-residential-lead-water-service-line-replacement

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Testing

The system includes comprehensive test coverage for:
- Service line inventory management
- Property and resident registration
- Replacement project creation and tracking
- Priority score calculation
- Lead testing documentation
- Contractor assignment and management
- Compliance reporting

Run tests with:
```bash
clarinet test
```

## Regulatory Compliance

This system is designed to support compliance with:

- **EPA Lead and Copper Rule (LCR)**: Original rule and revisions (LCRR)
- **Infrastructure Investment and Jobs Act (IIJA)**: Lead service line replacement funding requirements
- **State Drinking Water Regulations**: State-specific lead regulations
- **Safe Drinking Water Act (SDWA)**: Federal drinking water standards
- **Environmental Justice Requirements**: Equitable distribution of replacements

## Public Health Benefits

- **Risk Reduction**: Systematic identification and removal of lead exposure sources
- **Child Protection**: Prioritization of properties with children and vulnerable populations
- **Water Safety**: Documented improvements in drinking water quality
- **Community Trust**: Transparent tracking builds public confidence
- **Health Equity**: Data-driven prioritization ensures equitable service

## Future Enhancements

- Integration with GIS mapping systems
- Mobile application for field inventory
- Automated priority scoring with machine learning
- Real-time water quality monitoring integration
- Public-facing dashboard for community transparency
- Integration with 311 complaint systems
- Automated resident notification system
- Contractor bidding platform
- Financial management system integration

## Contributing

Contributions are welcome! Please follow standard development practices:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass and compliance requirements are met
5. Submit a pull request

## License

This project is licensed under the MIT License.

## Support

For questions or support, please contact the development team or open an issue in the repository.

## Acknowledgments

Developed to support municipal efforts to eliminate lead service lines and protect public health. Special thanks to water utility professionals, public health officials, and environmental justice advocates for their input on system requirements and prioritization criteria.

## Important Notes

This system is designed to support, not replace, existing water utility management systems. Always follow applicable federal, state, and local regulations for drinking water safety. Consult with legal and regulatory experts before implementing in production environments. Lead service line replacement should be conducted by licensed professionals following industry best practices.
