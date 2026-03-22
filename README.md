
MediVault is a secure, blockchain-based patient health record management system built on the Stacks blockchain using Clarity smart contracts. The system provides controlled access to medical data, ensuring patient privacy while enabling authorized healthcare providers to access critical health information.

## Features

### Core Functionality
- **Secure Patient Records**: Store encrypted patient health data on-chain
- **Role-Based Access Control**: Multi-tier permission system for patients, doctors, and administrators
- **Consent Management**: Patients control who can access their data
- **Audit Trail**: Complete history of all data access and modifications
- **Emergency Access**: Special protocols for critical medical situations

### Key Components
- **Patient Registration**: Secure patient identity management
- **Doctor Authorization**: Healthcare provider verification and permissions
- **Record Management**: Create, update, and retrieve medical records
- **Access Permissions**: Granular control over data sharing
- **Emergency Override**: Critical care access protocols

## Smart Contract Architecture

The MediVault system consists of a single comprehensive smart contract that manages:

1. **Patient Management**
   - Patient registration and profile management
   - Identity verification and authentication

2. **Healthcare Provider Management**
   - Doctor registration and verification
   - Role and permission assignment

3. **Medical Record Storage**
   - Secure data storage with encryption metadata
   - Version control for record updates
   - Data integrity verification

4. **Access Control System**
   - Permission-based data access
   - Consent management
   - Audit logging

5. **Emergency Protocols**
   - Emergency access procedures
   - Override mechanisms for critical care

## Data Privacy & Security

- **Encryption**: All sensitive data is stored with encryption metadata
- **Zero-Knowledge**: Only authorized parties can decrypt medical data
- **Immutable Audit Trail**: All access attempts are permanently recorded
- **Patient Sovereignty**: Patients maintain ultimate control over their data

## Usage

### For Patients
1. Register with the system using a unique identifier
2. Grant permissions to healthcare providers
3. Monitor access to your medical records
4. Revoke access when necessary

### For Healthcare Providers
1. Register as a verified healthcare provider
2. Request access to patient records
3. Add new medical records with patient consent
4. Access emergency protocols when required

### For Administrators
1. Manage system-wide settings
2. Verify healthcare providers
3. Handle emergency access requests
4. Monitor system integrity

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Data Storage**: On-chain with encryption metadata
- **Access Control**: Role-based permissions
- **Consensus**: Proof of Transfer (PoX)

## Security Considerations

- All medical data requires patient consent for access
- Emergency access is logged and auditable
- Healthcare providers must be verified before accessing data
- System administrators have limited override capabilities
- All actions are permanently recorded on-chain

## Development

### Prerequisites
- Clarinet CLI tool
- Node.js and npm
- Understanding of Clarity smart contract language

### Setup
```bash
# Clone the project
git clone <repository-url>
cd MediVault

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Testing
The project includes comprehensive test suites covering:
- Patient registration and management
- Healthcare provider verification
- Record creation and access control
- Emergency access protocols
- Security and permissions testing

## Contributing

1. Fork the repository
2. Create a feature branch
3. Implement your changes
4. Add comprehensive tests
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Disclaimer

This is a demonstration project for educational purposes. For production medical record systems, additional security measures, compliance with healthcare regulations (HIPAA, GDPR), and professional security audits are required.

## Contact

For questions, issues, or contributions, please open an issue on the project repository.