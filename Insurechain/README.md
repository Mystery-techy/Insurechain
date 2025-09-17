# Insurechain

A decentralized insurance protocol built on the Stacks blockchain that provides smart contract protection coverage through a trustless, community-driven system.

## Overview

Insurechain revolutionizes digital asset protection by offering decentralized insurance coverage directly on-chain. Users can purchase protection coverage for their digital assets and submit reimbursement requests in case of losses, all managed through transparent smart contracts.

## Key Features

- **Decentralized Coverage**: Purchase protection coverage without intermediaries
- **Transparent Claims**: All reimbursement requests are processed on-chain
- **Community Treasury**: Pooled resources ensure sustainable coverage
- **Automated Processing**: Smart contract automation reduces processing time
- **Partial Payouts**: System handles partial reimbursements when treasury is limited
- **Time-based Expiry**: Built-in request expiration prevents indefinite pending states

## How It Works

### 1. Purchase Coverage
Users can purchase protection coverage by depositing STX tokens into the protocol treasury. The deposited amount becomes their maximum coverage limit.

### 2. Submit Reimbursement Requests
When losses occur, users can submit reimbursement requests up to their coverage limit. Requests are timestamped and tracked on-chain.

### 3. Administrative Review
Protocol administrators review and approve/deny requests based on validity criteria. The system ensures transparency through on-chain events.

### 4. Automated Payouts
Approved requests are automatically processed, with funds transferred directly from the treasury to the requestor.

## Smart Contract Functions

### Public Functions

#### Coverage Management
- `purchase-coverage(coverage-amount)` - Purchase protection coverage
- `submit-reimbursement-request(request-amount)` - Submit a reimbursement request

#### Administrative Functions
- `approve-reimbursement(requestor, request-amount)` - Approve and process a request
- `deny-reimbursement(requestor, request-amount)` - Deny a reimbursement request
- `check-and-timeout-request(requestor, request-amount)` - Manually expire old requests
- `transfer-admin-rights(new-admin)` - Transfer administrative privileges

### Read-Only Functions

#### Information Queries
- `get-treasury-balance()` - Get current treasury balance
- `has-protection(account)` - Check if an account has coverage
- `get-coverage-amount(account)` - Get coverage amount for an account
- `get-request-status(requestor, request-amount)` - Get status of a specific request

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR_INVALID_COVERAGE_AMOUNT | Invalid coverage amount provided |
| u101 | ERR_INSUFFICIENT_TREASURY | Insufficient funds in treasury |
| u102 | ERR_REQUEST_NOT_FOUND | Reimbursement request not found |
| u103 | ERR_ACCESS_DENIED | Unauthorized access attempt |
| u104 | ERR_ALREADY_PROTECTED | Account already has protection |
| u105 | ERR_INVALID_ADDRESS | Invalid principal address |
| u106 | ERR_NO_PROTECTION_FOUND | No protection coverage found |
| u107 | ERR_ZERO_VALUE | Zero amount not allowed |
| u108 | ERR_REQUEST_ALREADY_HANDLED | Request already processed |
| u109 | ERR_TREASURY_DEPLETED | Treasury has no funds |
| u110 | ERR_REQUEST_TIMEOUT | Request has expired |
| u111 | ERR_REQUEST_EXCEEDS_COVERAGE | Request exceeds coverage limit |

## Request Lifecycle

1. **Pending** - Request submitted and awaiting review
2. **Approved** - Request approved and funds disbursed
3. **Partially-Paid** - Request partially fulfilled due to limited treasury
4. **Denied** - Request rejected by administrator
5. **Expired** - Request timed out (30 days)

## Configuration

- **Request Timeout**: 4,320 blocks (~30 days with 10-minute block times)
- **Minimum Amount**: All amounts must be greater than 0
- **Single Coverage**: One coverage policy per account

## Deployment

### Prerequisites
- Stacks CLI installed
- Clarinet for local testing
- STX tokens for deployment

### Local Development
```bash
# Clone the repository
git clone https://github.com/your-org/insurechain.git
cd insurechain

# Install Clarinet
curl -L https://github.com/hirosystems/clarinet/releases/download/v1.8.0/clarinet-linux-x64.tar.gz | tar xz
mv clarinet /usr/local/bin/

# Test the contract
clarinet test

# Deploy locally
clarinet integrate
```

### Mainnet Deployment
```bash
# Deploy to Stacks mainnet
stx deploy_contract insurechain contracts/insurechain.clar --fee 10000
```

## Usage Examples

### Purchase Coverage
```clarity
(contract-call? .insurechain purchase-coverage u1000000) ;; 1 STX coverage
```

### Submit Request
```clarity
(contract-call? .insurechain submit-reimbursement-request u500000) ;; Request 0.5 STX
```

### Check Status
```clarity
(contract-call? .insurechain get-request-status tx-sender u500000)
```

## Security Features

- **Access Control**: Administrative functions restricted to protocol admin
- **Input Validation**: All inputs validated for security
- **Reentrancy Protection**: Contract structure prevents reentrancy attacks
- **Time-based Limits**: Automatic expiration prevents stale requests
- **Treasury Management**: Controlled fund disbursement with balance checks

## Governance

The protocol is initially managed by a single administrator who can:
- Approve or deny reimbursement requests
- Transfer administrative rights
- Process expired requests

Future versions may implement decentralized governance through DAOs.

## Economic Model

- **Coverage Fees**: Users pay upfront for maximum coverage amount
- **Treasury Pool**: All coverage fees pool together for payouts
- **Risk Sharing**: Community shares risk through pooled resources
- **Sustainability**: Treasury grows with new coverage purchases

## Roadmap

### Phase 1 (Current)
-  Basic coverage and reimbursement system
-  Administrative controls
-  Automated payouts

### Phase 2 (Planned)
- [ ] Decentralized governance implementation
- [ ] Risk assessment algorithms
- [ ] Multi-signature administration
- [ ] Coverage premium calculations

### Phase 3 (Future)
- [ ] Cross-chain coverage support
- [ ] Insurance marketplace
- [ ] Automated claim verification
- [ ] Integration with DeFi protocols

## Contributing

We welcome contributions to Insurechain! Please follow these steps:

1. Fork the repository
2. Create a feature branch
3. Make your changes with tests
4. Submit a pull request

### Development Guidelines
- Follow Clarity best practices
- Include comprehensive tests
- Update documentation
- Follow semantic versioning

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

- **Documentation**: [docs.insurechain.io](https://docs.insurechain.io)
- **Discord**: [discord.gg/insurechain](https://discord.gg/insurechain)
- **Twitter**: [@InsureChainSTX](https://twitter.com/InsureChainSTX)
- **Email**: support@insurechain.io

## Disclaimer

Insurechain is experimental software. Users should thoroughly understand the risks before participating. This is not traditional insurance and provides no regulatory guarantees. Use at your own risk.

---

Built with ❤️ on Stacks