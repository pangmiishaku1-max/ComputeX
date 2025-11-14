
## Overview

ComputeX is a decentralized marketplace where users can rent compute power using tokens. The platform connects compute providers who offer their computational resources with users who need processing power for various tasks.

## Features

### Core Functionality
- **Provider Registration**: Compute providers can register their services with pricing and specifications
- **Job Posting**: Users can post compute jobs with requirements and payment
- **Token-Based Payments**: All transactions are handled through secure token transfers
- **Job Management**: Track job status from posted to completed
- **Provider Ratings**: Reputation system for compute providers
- **Automatic Payments**: Secure escrow and automatic payment upon job completion

### Smart Contract Architecture
- **compute-marketplace.clar**: Main contract handling all marketplace operations
- Provider management and verification
- Job lifecycle management
- Token escrow and payment processing
- Reputation and rating system

## Contract Functions

### Provider Functions
- `register-provider`: Register as a compute provider
- `update-provider-info`: Update provider details and pricing
- `get-provider-info`: Retrieve provider information

### Job Functions
- `post-job`: Create a new compute job with requirements
- `accept-job`: Provider accepts a job
- `complete-job`: Mark job as completed
- `cancel-job`: Cancel a job (with conditions)

### Payment Functions
- `deposit-tokens`: Deposit tokens for job payments
- `withdraw-tokens`: Withdraw available tokens
- `process-payment`: Process payment for completed jobs

### Query Functions
- `get-job-details`: Get job information
- `get-available-jobs`: List available jobs
- `get-provider-jobs`: Get jobs for a specific provider
- `get-user-balance`: Check user token balance

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testing

### Installation
```bash
cd ComputeX
clarinet check
clarinet test
```

### Development
```bash
# Create new contract
clarinet contract new [contract-name]

# Check syntax
clarinet check

# Run tests
clarinet test
```

## Project Structure
```
ComputeX/
├── contracts/
│   └── compute-marketplace.clar
├── tests/
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── docs/
├── Clarinet.toml
├── package.json
└── README.md
```

## Usage Examples

1. **Register as Provider**:
   ```clarity
   (contract-call? .compute-marketplace register-provider 
     "High-performance GPU cluster" 
     u1000 
     "gpu,ml,ai")
   ```

2. **Post Compute Job**:
   ```clarity
   (contract-call? .compute-marketplace post-job 
     "ML model training" 
     u5000 
     "gpu,24gb-vram" 
     u3600)
   ```

3. **Accept Job**:
   ```clarity
   (contract-call? .compute-marketplace accept-job u1)
   ```

## Token Economics

- Jobs require token deposits for payment security
- Providers earn tokens upon successful job completion
- Platform fee: 2.5% of job value
- Reputation affects provider visibility and rates

## Security Features

- Escrow system prevents payment disputes
- Job cancellation policies protect both parties
- Provider verification and rating system
- Secure token handling with proper validations

## License

MIT License - see LICENSE file for details

## Contributing

1. Fork the repository
2. Create feature branch
3. Add tests for new functionality
4. Ensure `clarinet check` passes
5. Submit pull request

## Support

For issues and questions:
- GitHub Issues
- Documentation: [Clarity Language](https://docs.stacks.co/clarity)
- Clarinet Guide: [Hiro Documentation](https://docs.hiro.so/clarinet)