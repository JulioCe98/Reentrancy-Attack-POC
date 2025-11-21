// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Test} from "forge-std/Test.sol";
import {Bank} from "../src/Bank.sol";
import {Attacker} from "../src/Attacker.sol";
import {console} from "forge-std/console.sol";

contract AttackerTest is Test {
    Bank bank;
    Attacker attacker;

    address owner = vm.addr(1);
    address maliciousUser = vm.addr(2);
    address randomUser = vm.addr(3);

    uint etherToDealBank = 50 ether;
    uint etherToDealMaliciousUser = 10 ether;

    function setUp() public {
        vm.startPrank(owner);
        bank = new Bank();
        vm.stopPrank();

        vm.deal(address(bank), etherToDealBank);
        assert(address(bank).balance == etherToDealBank);

        vm.deal(maliciousUser, etherToDealMaliciousUser);
        assert(maliciousUser.balance == etherToDealMaliciousUser);

        vm.startPrank(maliciousUser);
        attacker = new Attacker(address(bank));
        vm.stopPrank();
    }

    function testExecuteAttack() public {
        uint bankBalanceBefAttack = address(bank).balance;
        assert(bankBalanceBefAttack == etherToDealBank);

        uint attackerBalanceBefAttack = address(attacker).balance;
        assert(attackerBalanceBefAttack == 0);

        vm.startPrank(maliciousUser);

        uint amountToDeposit = maliciousUser.balance; //10 ether
        attacker.executeAttack{value: amountToDeposit}();

        vm.stopPrank();

        uint bankBalanceAftAttack = address(bank).balance;
        assert(bankBalanceAftAttack == 0);

        uint attackerBalanceAftAttack = address(attacker).balance;
        assert(attackerBalanceAftAttack == etherToDealBank + amountToDeposit);
    }

    function testWithdrawEther() public {
        uint amountToDeal = 1 ether;
        vm.deal(address(attacker), amountToDeal);
        assert(address(attacker).balance == amountToDeal);

        uint maliciousUserBalanceBef = maliciousUser.balance;

        vm.startPrank(maliciousUser);
        attacker.withdrawEther();
        vm.stopPrank();

        uint maliciousUserBalanceAft = maliciousUser.balance;
        assert(
            maliciousUserBalanceAft == maliciousUserBalanceBef + amountToDeal
        );
    }

    function testWithdrawEtherNotOwner() public {
        uint amountToDeal = 1 ether;
        vm.deal(address(attacker), amountToDeal);
        assert(address(attacker).balance == amountToDeal);

        uint randomUserBalanceBef = randomUser.balance;

        vm.startPrank(randomUser);

        vm.expectRevert();
        attacker.withdrawEther();

        vm.stopPrank();

        uint randomUserBalanceAft = randomUser.balance;
        assert(randomUserBalanceAft == randomUserBalanceBef);

        uint attackerBalanceAft = address(attacker).balance;
        assert(attackerBalanceAft == amountToDeal);
    }

    function testExecuteAttackWithoutVulnerability() public {
        uint bankBalanceBefAttack = address(bank).balance;
        assert(bankBalanceBefAttack == etherToDealBank);

        uint attackerBalanceBefAttack = address(attacker).balance;
        assert(attackerBalanceBefAttack == 0);

        uint maliciousUserBalanceBefAttack = maliciousUser.balance;
        assert(maliciousUserBalanceBefAttack == etherToDealMaliciousUser);

        vm.startPrank(maliciousUser);

        uint amountToDeposit = maliciousUser.balance; //10 ether
        vm.expectRevert("Trasfer failed");
        attacker.executeAttackWithoutVulnerability{value: amountToDeposit}();

        vm.stopPrank();

        uint bankBalanceAftAttack = address(bank).balance;
        assert(bankBalanceAftAttack == bankBalanceBefAttack);

        uint attackerBalanceAftAttack = address(attacker).balance;
        assert(attackerBalanceAftAttack == attackerBalanceBefAttack);
        assert(maliciousUser.balance == maliciousUserBalanceBefAttack);
    }
}
