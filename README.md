# School Management System Smart Contracts

A decentralized School Management System built with Solidity for managing:

- Staff administration
- Timetable management
- Student management
- Role-based permissions
- ERC20 school fee payment
- NFT-based fee receipts
- Student courses and results

The project is designed with modular smart contracts so they can be deployed separately and later integrated together.

---

# Project Architecture

AdminMgt Contract
        ↓
Manages:
- Staff
- Roles
- Timetable

StudentMgt Contract
        ↓
Manages:
- Students
- Courses
- Results
- Fees

ERC20 Token Contract
        ↓
Used for school fee payment

ERC721 NFT Contract
        ↓
Used as payment receipt NFT