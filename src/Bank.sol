// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

contract Bank {
    mapping(address => uint) amountPerUser;

    /**
     * Allows deposit ether into the smart contract
     */
    function depositEther() external payable {
        uint etherAmount = msg.value;
        require(etherAmount >= 1 ether, "Min amount 1 ether");

        amountPerUser[msg.sender] += etherAmount;
    }

    /**
     * Allows withdraw ether of the smart contract
     * @param amount_ is the amount of ether to withdraw
     * Note: This method was created with a vulnerability only for POC
     */
    function withdrawEther(uint amount_) external {
        require(amount_ >= 1 ether, "Min amount 1 ether");
        require(address(this).balance >= amount_);

        uint userBalance = amountPerUser[msg.sender];
        require(userBalance >= amount_);

        (bool result, ) = msg.sender.call{value: amount_}("");
        require(result, "Trasfer failed");

        amountPerUser[msg.sender] = userBalance - amount_;
    }

    /**
     * Allows withdraw ether of the smart contract
     * @param amount_ is the amount of ether to withdraw
     * This function applies CEI PATTERN SECURITY
     */
    function withdrawEtherWithoutVulnerability(uint amount_) external {
        require(amount_ >= 1 ether, "Min amount 1 ether");
        require(address(this).balance >= amount_);

        uint userBalance = amountPerUser[msg.sender];
        require(userBalance >= amount_, "User doesn't have enough balance");

        amountPerUser[msg.sender] = userBalance - amount_;

        (bool result, ) = msg.sender.call{value: amount_}("");
        require(result, "Trasfer failed");
    }
}
