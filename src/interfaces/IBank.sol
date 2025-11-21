// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

interface IBank {
    function depositEther() external payable;

    function withdrawEther(uint amount_) external;

    function withdrawEtherWithoutVulnerability(uint amount_) external;
}
