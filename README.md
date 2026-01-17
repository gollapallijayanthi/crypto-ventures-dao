# CryptoVentures DAO — Decentralized Governance System

CryptoVentures DAO is a production-style decentralized governance system that enables members to collectively manage treasury funds and investment decisions using on-chain voting, delegation, and timelocked execution.

The system is inspired by real-world DAO governance architectures such as **Compound**, **Aave**, and **MakerDAO**, and is designed to solve common governance challenges including whale dominance, inefficient approvals, execution risks, and lack of transparency.

---

## 🎯 Objective

To build a comprehensive DAO governance protocol where:

- Members stake ETH to gain governance influence  
- Voting power is weighted to prevent whale dominance  
- Proposals follow a secure lifecycle  
- Treasury funds are managed across multiple risk categories  
- Execution is protected using a timelock mechanism  

---

## 🏗 System Architecture

The protocol is divided into modular smart contracts with clear separation of concerns:

### Core Contracts

| Module | Description |
|-------|-------------|
| **Roles** | Role-based access control for DAO permissions |
| **StakeManager** | ETH staking, quadratic voting power, delegation |
| **Governance** | Proposal creation, voting, quorum, lifecycle |
| **Timelock** | Delayed execution and emergency cancellation |
| **Treasury** | Multi-fund treasury with controlled withdrawals |

---

## 🔄 Proposal Lifecycle

```

Pending
↓
Active (Voting Period)
↓
Queued (Approved)
↓
Executed (After Timelock)
↓
Defeated / Cancelled

```

Each proposal moves deterministically through its lifecycle and cannot be executed more than once.

---

## 📊 Proposal Types

| Type | Use Case | Quorum | Timelock |
|------|----------|--------|----------|
| High Conviction | Major investments | 25% | 3 days |
| Experimental | Risk-based bets | 15% | 1 day |
| Operational | Routine expenses | 5% | 6 hours |

---

## 🗳 Voting Mechanism

### Quadratic Voting

Voting power is calculated as:

```

Voting Power = √(Staked ETH)

````

This reduces the influence of large token holders and promotes fair participation.

---

## 🔁 Delegation

- Members may delegate voting power to another address  
- Delegation is optional and revocable  
- Delegated voting power is automatically included when voting  

---

## ⏱ Timelock Security

Approved proposals cannot be executed immediately.

The timelock ensures:

- Protection from malicious proposals  
- Time for community review  
- Emergency cancellation by guardian role  

---

## 💰 Treasury Management

The DAO treasury is divided into three independent funds:

| Fund | Purpose |
|------|---------|
| High Conviction Fund | Large, long-term investments |
| Experimental Fund | High-risk experimental strategies |
| Operational Fund | Infrastructure and operating expenses |

Each fund enforces balance limits and fails gracefully if insufficient funds exist.

---

## 🔐 Access Control Roles

| Role | Responsibility |
|------|----------------|
| **PROPOSER_ROLE** | Create proposals |
| **VOTER_ROLE** | Participate in voting |
| **EXECUTOR_ROLE** | Execute queued proposals |
| **GUARDIAN_ROLE** | Emergency cancellation |
| **ADMIN_ROLE** | System configuration |

Multiple roles may be assigned to the same address.

---

## 🧪 Testing

The project includes automated tests covering:

- Governance logic  
- Voting and quorum rules  
- Delegation and revocation  
- Timelock enforcement  
- Treasury transfers  
- Edge cases and failures  

All tests pass using:

```bash
npx hardhat test
````

---

## 🚀 Local Development

### Install dependencies

```bash
npm install
```

### Start local blockchain

```bash
npx hardhat node
```

### Deploy contracts

```bash
npx hardhat run scripts/deploy.ts --network localhost
```

### Seed test data

```bash
npx hardhat run scripts/seed.ts --network localhost
```

---

## 📁 Project Structure

```
crypto-ventures-dao/
│
├── contracts/
│   ├── access/
│   ├── governance/
│   ├── staking/
│   └── treasury/
│
├── scripts/
│   ├── deploy.ts
│   └── seed.ts
│
├── test/
│   ├── governance.test.ts
│   ├── voting.test.ts
│   ├── delegation.test.ts
│   ├── timelock.test.ts
│   └── treasury.test.ts
│
├── .env.example
├── hardhat.config.ts
└── README.md
```

---

## 🛡 Security Considerations

* Timelock-based execution
* Emergency guardian cancellation
* Reentrancy protection
* Role-based access control
* Safe ETH transfer patterns
* Compiler optimization with `viaIR`

---

## 🧰 Tech Stack

* **Solidity 0.8.28**
* **Hardhat**
* **TypeScript**
* **OpenZeppelin Contracts**
* **Ethers.js**
* **Mocha & Chai**

---

## 📜 License

MIT License

---



##  Summary

This project demonstrates:

* Real DAO governance architecture
* Production-grade Solidity patterns
* Secure treasury management
* Fair and decentralized voting mechanisms
* End-to-end deployment and testing

It mirrors governance systems currently used in modern DeFi protocols and is suitable for academic evaluation, portfolio demonstration, and technical review.


