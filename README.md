# Reentrancy Attack - Proof of Concept (POC) 🔐

## Summary 📘

This project is a **Proof of Concept (POC)** demonstrating how a **reentrancy attack** works in Solidity smart contracts.  

It includes a Bank contract with two withdrawal methods: one **vulnerable** and one **secure** following the **CEI pattern** (Checks-Effects-Interactions).  

An Attacker contract is also included, designed to exploit the vulnerable function.

This project is intended for **educational and security testing purposes**.

## Contracts Overview 🧩

| Contract | Description |
| --- | --- |
| **Bank** | Allows users to deposit and withdraw Ether. Includes one vulnerable and one safe withdrawal method. |
| **Attacker** | Exploits the vulnerable withdrawal using a reentrancy loop triggered via `receive()`. |

## Bank Contract 🏦

### Storage

| Variable | Type | Description |
| --- | --- | --- |
| `amountPerUser` | mapping(address => uint256) | Tracks Ether deposited by each user. |

### Functions

| Function | Description |
| --- | --- |
| `depositEther()` | Allows a user to deposit Ether into the Bank. |
| `withdrawEther(amount_)` | Vulnerable to reentrancy because it sends Ether before updating internal state. |
| `withdrawEtherWithoutVulnerability(amount_)` | Safe implementation using the CEI pattern: updates state before transferring Ether. |

## Attacker Contract ⚠️

### Purpose

The Attacker contract demonstrates how an external contract can exploit `withdrawEther()` through recursive calls triggered in `receive()`.

### Functions

| Function | Description |
| --- | --- |
| `executeAttack()` | Performs an initial deposit, then calls `withdrawEther()` to start the exploit. |
| `receive()` | Triggered when Ether is received. If the Bank still holds funds, it calls the vulnerable withdraw again. |

## How the Reentrancy Attack Works 🔁

1. The attacker deposits Ether into the Bank.  
2. The attacker calls `withdrawEther()`.  
3. The Bank sends Ether **before** updating the balance.  
4. This triggers the attacker’s `receive()` function.  
5. The attacker calls `withdrawEther()` again with the old balance.  
6. The loop continues until the Bank is drained.  

## CEI Pattern (Checks - Effects - Interactions) 🛡️

The safe withdrawal function implements the CEI strategy:

1. **Checks:** Ensure the caller has a valid balance.  
2. **Effects:** Update the balance **before** interacting with external contracts.  
3. **Interactions:** Send Ether **after** state updates.  

Using CEI prevents reentrancy because the attacker cannot re-enter with an unchanged balance.

## Purpose of This Project 🎯

This POC helps demonstrate:

- How a real reentrancy exploit works.  
- Why incorrect ordering of operations leads to vulnerabilities.  
- How to fix the issue using CEI.  
- Practical material for smart-contract security and auditing.  

---

## ✨ Author

Project created by **Julio** — created to learn more about security in Smart Contracts.

