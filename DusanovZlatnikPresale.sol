// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IERC20 {
    function transfer(address recipient, uint256 amount) external returns (bool);
}

contract DusanovZlatnikPresale {
    address public owner;
    address public tokenAddress;
    address public fundsReceiver;

    uint256 public constant TOKEN_DECIMALS = 18;
    uint256 public constant TOKEN_PRICE_RSD = 1; // 1 RSD per token
    uint256 public constant BNB_PER_RSD = 13160000000000; // 1 RSD = 0.00001316 BNB = 13160 gwei (wei)

    uint256 public constant MAX_TOKENS_PER_BUYER = 110000 * 10**TOKEN_DECIMALS;
    uint256 public constant TOTAL_TOKENS_FOR_SALE = 1100000 * 10**TOKEN_DECIMALS;

    bool public presaleActive = false;
    uint256 public tokensSold = 0;

    mapping(address => uint256) public tokensBought;

    modifier onlyOwner() {
        require(msg.sender == owner, "Samo vlasnik");
        _;
    }

    constructor(address _tokenAddress, address _fundsReceiver) {
        owner = msg.sender;
        tokenAddress = _tokenAddress;
        fundsReceiver = _fundsReceiver;
    }

    function startPresale() external onlyOwner {
        presaleActive = true;
    }

    function stopPresale() external onlyOwner {
        presaleActive = false;
    }

    function buyTokens() external payable {
        require(presaleActive, "Presale nije aktivan");
        require(msg.value > 0, "Salji BNB");

        uint256 tokensToBuy = (msg.value * 10**TOKEN_DECIMALS) / BNB_PER_RSD;
        require(tokensToBuy >= 1 * 10**TOKEN_DECIMALS, "Minimum 1 token");
        require(tokensBought[msg.sender] + tokensToBuy <= MAX_TOKENS_PER_BUYER, "Prekoracenje limita");
        require(tokensSold + tokensToBuy <= TOTAL_TOKENS_FOR_SALE, "Presale zavrsen");

        tokensBought[msg.sender] += tokensToBuy;
        tokensSold += tokensToBuy;

        IERC20(tokenAddress).transfer(msg.sender, tokensToBuy);

        payable(fundsReceiver).transfer(msg.value);
    }

    function changeFundsReceiver(address newReceiver) external onlyOwner {
        fundsReceiver = newReceiver;
    }

    function withdrawBNB() external onlyOwner {
        payable(owner).transfer(address(this).balance);
    }
}
