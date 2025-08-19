# 🎯 Skill-Based Challenge Contracts

> Smart contracts for skill-based competitions with verifiable off-chain proof validation

## 🌟 Overview

This Clarity smart contract enables users to create and participate in skill-based challenges where participants deposit STX tokens and winners are determined through verifiable off-chain proofs. Perfect for coding competitions, design contests, gaming tournaments, and more!

## ✨ Features

- 🏆 **Challenge Creation**: Create custom challenges with deposits and time limits
- 💰 **Secure Deposits**: Automatic STX token handling with escrow functionality  
- 🔐 **Proof Verification**: Off-chain proof submission with hash verification
- ⏰ **Time-Bounded**: Automatic challenge expiration and refund mechanisms
- 👥 **Multi-Participant**: Support for unlimited participants per challenge
- 🎁 **Winner-Takes-All**: Verified winners claim the entire prize pool

## 🚀 Quick Start

### Prerequisites
- [Clarinet CLI](https://github.com/hirosystems/clarinet)
- Stacks wallet for testing

### Installation
```bash
git clone <repository-url>
cd Skill-Based-Challenge-Contracts
clarinet console
```

## 📋 Usage

### Creating a Challenge
```clarity
(contract-call? .Skill-Based-Challenge-Contracts create-challenge 
  "Coding Challenge #1"                    ;; title
  "Solve the algorithm puzzle"             ;; description  
  u1000000                                 ;; deposit (1 STX in microSTX)
  u1000)                                   ;; duration in blocks
```

### Joining a Challenge
```clarity
(contract-call? .Skill-Based-Challenge-Contracts join-challenge 
  u1                                       ;; challenge-id
  0x1234567890abcdef...)                   ;; submission hash
```

### Submitting Proof (Challenge Creator/Owner Only)
```clarity
(contract-call? .Skill-Based-Challenge-Contracts submit-proof
  u1                                       ;; challenge-id
  'ST1PARTICIPANT...                       ;; winner's address
  0x1234567890abcdef...                    ;; proof hash
  0xverificationdata...)                   ;; verification data
```

### Claiming Winnings
```clarity
(contract-call? .Skill-Based-Challenge-Contracts claim-winnings u1)
```

## 🔍 Read-Only Functions

### Get Challenge Details
```clarity
(contract-call? .Skill-Based-Challenge-Contracts get-challenge u1)
```

### Get Participant Info
```clarity
(contract-call? .Skill-Based-Challenge-Contracts get-participant u1 'ST1PARTICIPANT...)
```

### Get Challenge Statistics
```clarity
(contract-call? .Skill-Based-Challenge-Contracts get-challenge-stats u1)
```

## ⚡ Contract Functions

| Function | Description | Access |
|----------|-------------|---------|
| `create-challenge` | Create a new skill challenge | Public |
| `join-challenge` | Join existing challenge with deposit | Public |
| `submit-proof` | Submit verification proof for winner | Creator/Owner |
| `claim-winnings` | Claim prize pool as verified winner | Winner Only |
| `refund-challenge` | Get refund after expiration (no winner) | Participants |
| `cancel-challenge` | Cancel challenge before participants join | Creator |

## 🔒 Security Features

- ✅ **Deposit Escrow**: Funds held securely in contract
- ✅ **Hash Verification**: Submission integrity through cryptographic hashes  
- ✅ **Access Control**: Role-based permissions for sensitive operations
- ✅ **Time Locks**: Automatic expiration and refund mechanisms
- ✅ **Proof Validation**: Off-chain computation with on-chain verification

## ⏰ Challenge Lifecycle

1. **Creation** 🎪 - Challenge creator sets parameters and deadline
2. **Participation** 🏃‍♂️ - Users join with deposits and submission hashes
3. **Submission** 📝 - Off-chain work completion and proof generation
4. **Verification** ✅ - Creator/owner verifies winner with proof
5. **Reward** 🎁 - Winner claims entire prize pool
6. **Refund** 💸 - Automatic refunds if no winner after grace period

## 🧪 Testing

```bash
clarinet test
```

## 🤝 Contributing

Contributions welcome! Please read our contributing guidelines and submit pull requests.

## 📄 License

MIT License - see LICENSE file for details

## 🔗 Links

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Guide](https://docs.stacks.co/write-smart-contracts/clarity-language/)
