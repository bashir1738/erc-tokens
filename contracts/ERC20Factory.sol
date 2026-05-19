// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./ERC20.sol";

contract ERC20Factory {
    
    address[] public tokens;

    event TokenCreated(address indexed token, string name, string symbol);

    function createToken(
        string memory _name,
        string memory _symbol,
        uint8 _decimals,
        uint256  _totalSupply

    ) public returns (address) { 
        ERC20Token newToken = new ERC20Token(_name, _symbol, _decimals, _totalSupply);
        address tokenAddress = address(newToken);
        tokens.push(tokenAddress);
        emit TokenCreated(tokenAddress, _name, _symbol);
        return tokenAddress;
    }

    function getAllTokens() public view returns (address[] memory) {
        return tokens;
    }
}