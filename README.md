# Forensic Accounting and Financial Investigation System

A comprehensive blockchain-based system for managing forensic accounting investigations, evidence collection, and expert witness coordination using Clarity smart contracts.

## System Overview

This system provides a secure, transparent, and immutable platform for forensic accountants and financial investigators to manage complex cases from initial evidence collection through expert testimony preparation.

## Core Features

### 1. Evidence Management
- **Chain of Custody**: Immutable tracking of evidence handling and transfers
- **Evidence Collection**: Secure storage of financial documents, transaction records, and digital evidence
- **Access Control**: Role-based permissions for evidence viewing and modification
- **Audit Trail**: Complete history of all evidence-related activities

### 2. Investigation Tracking
- **Case Management**: Comprehensive case lifecycle management
- **Progress Monitoring**: Real-time tracking of investigation milestones
- **Task Assignment**: Delegation and tracking of investigation tasks
- **Timeline Management**: Chronological organization of investigation activities

### 3. Expert Witness Coordination
- **Expert Registry**: Verified database of qualified expert witnesses
- **Scheduling**: Coordination of expert witness availability and assignments
- **Qualification Tracking**: Maintenance of expert credentials and specializations
- **Testimony Preparation**: Documentation and preparation support

### 4. Secure Communication
- **Confidential Messaging**: Encrypted communication between team members
- **Document Sharing**: Secure sharing of sensitive investigation materials
- **Access Logs**: Complete audit trail of all communication activities
- **Privacy Controls**: Granular privacy settings for sensitive information

### 5. Billing and Expense Tracking
- **Transparent Billing**: Immutable record of all billable hours and expenses
- **Rate Management**: Flexible billing rate structures for different services
- **Expense Documentation**: Detailed tracking of case-related expenses
- **Client Reporting**: Automated generation of billing reports

## Smart Contract Architecture

The system consists of five interconnected Clarity smart contracts:

### 1. Evidence Management Contract (`evidence-manager.clar`)
- Manages evidence collection and chain of custody
- Implements access control and audit trails
- Handles evidence metadata and storage references

### 2. Investigation Tracking Contract (`investigation-tracker.clar`)
- Tracks case progress and milestones
- Manages task assignments and deadlines
- Maintains investigation timelines

### 3. Expert Witness Contract (`expert-witness.clar`)
- Manages expert witness registry and qualifications
- Handles scheduling and availability
- Tracks expert assignments to cases

### 4. Communication Contract (`secure-communication.clar`)
- Provides encrypted messaging capabilities
- Manages document sharing permissions
- Maintains communication audit logs

### 5. Billing Contract (`billing-tracker.clar`)
- Tracks billable hours and expenses
- Manages billing rates and client accounts
- Generates transparent billing records

## Data Types and Structures

### Principal Types
- **Investigators**: Licensed forensic accountants and investigators
- **Clients**: Organizations or individuals requesting investigations
- **Experts**: Qualified expert witnesses
- **Administrators**: System administrators with elevated privileges

### Case Status Types
- `pending`: Case initiated but not yet active
- `active`: Investigation in progress
- `review`: Under review or quality assurance
- `completed`: Investigation completed
- `archived`: Case archived for long-term storage

### Evidence Types
- `financial-records`: Bank statements, transaction logs, financial documents
- `digital-evidence`: Computer files, emails, digital communications
- `physical-documents`: Paper documents, contracts, agreements
- `witness-statements`: Recorded statements and testimonies

## Security Features

### Access Control
- Role-based permissions system
- Multi-signature requirements for sensitive operations
- Time-locked access for certain functions
- Audit logging for all access attempts

### Data Integrity
- Cryptographic hashing of all evidence
- Immutable audit trails
- Tamper-evident storage
- Blockchain-based verification

### Privacy Protection
- Encrypted storage of sensitive information
- Selective disclosure mechanisms
- Privacy-preserving audit trails
- Confidentiality controls

## Installation and Setup

### Prerequisites
- Clarinet CLI tool
- Node.js and npm
- Stacks blockchain testnet access

### Installation Steps
1. Clone the repository
2. Install dependencies: `npm install`
3. Initialize Clarinet project: `clarinet integrate`
4. Deploy contracts to testnet: `clarinet deploy --testnet`
5. Run tests: `npm test`

## Usage Examples

### Creating a New Investigation
```clarity
(contract-call? .investigation-tracker create-case 
  "Financial Fraud Investigation" 
  "Investigation of suspected embezzlement" 
  u1000000) ;; estimated budget in microSTX
