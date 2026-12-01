// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract PolicyWallet {
    address public primarySigner;
    address public secondarySigner;
    uint public dailyLimit;          // max ETH per daily limit (For testing purposes, set to 5 minutes)
    uint public spentToday;          // amount spent in the current time window
    uint public windowStart;         // timestamp when the current time window began
    uint public highValueThreshold;  // amount that requires secondary approval

    mapping(address => bool) public allowlist;  //list of allowed addresses that do no need two signers (Could be approved T or rejected F)

    // New data type for pending transactions
    struct PendingTx {
        address payable to;     //receiving address
        uint256 amount;
        bool executed;          //pending or not 
    }
    mapping(uint => PendingTx) public pendingTxs;

    // events
    event TransactionExecuted(address indexed to, uint amount);
    event TransactionPending(uint indexed txId, address indexed to, uint amount); 
    event TransactionApproved(uint indexed txId);

    constructor(
        address _secondarySigner,
        uint256 _dailyLimit,
        uint256 _highValueThreshold
    ) {
        require(_secondarySigner != address(0), "Invalid secondary signer");
        require(_secondarySigner != msg.sender, "Signers must be different");

        primarySigner = msg.sender;
        secondarySigner = _secondarySigner;
        dailyLimit = _dailyLimit;
        highValueThreshold = _highValueThreshold;
        windowStart = block.timestamp;
    }

    receive() external payable {}    // function to receive ETH

    // Restrictive modifiers. Different policies require primary or secondary signers
    modifier onlyPrimary() {
        require(msg.sender == primarySigner, "Not the primary signer");
        _;
    }

    modifier onlySecondary() {
        require(msg.sender == secondarySigner, "Not the secondary signer");
        _;
    }

    // function to reset the daily window if x time has passed. For testing purposes using 5 minutes
    function _checkAndResetWindow() internal {
        if (block.timestamp >= windowStart + 5 minutes) {
            windowStart = block.timestamp;
            spentToday  = 0;
        }
    }

    // Submit transaction started by primary signer only
    uint public txCounter;      //keep track of pending transactions

    function submitTransaction(address payable to, uint amount) external onlyPrimary {
        require(amount > 0, "Amount must be > 0");
        require(address(this).balance >= amount, "Insufficient balance");

        _checkAndResetWindow();

        bool isAllowlisted = allowlist[to];
        bool exceedsDailyLimit = (spentToday + amount) > dailyLimit;
        bool exceedsThreshold = amount > highValueThreshold;
        // secondary signer needed if address is not in list, higher than daily limit and higher than max ammount 
        bool needsSecondary = !isAllowlisted || exceedsDailyLimit || exceedsThreshold;

        if (!needsSecondary) {
            spentToday += amount;
            (bool success, ) = to.call{value: amount}("");
            require(success, "Transfer failed");
            emit TransactionExecuted(to, amount);
        } else {
            uint txId = txCounter;
            txCounter++;
            pendingTxs[txId] = PendingTx({to: to, amount: amount, executed: false});
            emit TransactionPending(txId, to, amount);
        }
    }

    // Approve a pending transaction by secondary signer only
    function approveTransaction(uint txId) external onlySecondary {
        PendingTx storage ptx = pendingTxs[txId];
        require(ptx.to != address(0), "Transaction does not exist");
        require(!ptx.executed, "Transaction already executed");
        require(address(this).balance >= ptx.amount, "Insufficient balance");

        _checkAndResetWindow();

        ptx.executed = true;
        spentToday  += ptx.amount;

        (bool success, ) = ptx.to.call{value: ptx.amount}("");
        require(success, "Transfer failed");

        emit TransactionApproved(txId);
        emit TransactionExecuted(ptx.to, ptx.amount);
    }

    // Allowlist adding and removing trusted address (Always need primary and secondary signers
    address public proposedAllowlistAdd;
    bool public allowlistAddProposed;

    function proposeAllowlistAdd(address addr) external onlyPrimary {
        require(addr != address(0), "Invalid address");
        proposedAllowlistAdd = addr;
        allowlistAddProposed = true;
    }

    function confirmAllowlistAdd(address addr) external onlySecondary {
        require(allowlistAddProposed, "No proposed allow add from list pending");
        require(proposedAllowlistAdd == addr, "Address mismatch");
        allowlist[addr] = true;
        allowlistAddProposed = false;
        proposedAllowlistAdd = address(0);
    }

    address public proposedAllowlistRemove;
    bool public allowlistRemoveProposed;

    function proposeAllowlistRemove(address addr) external onlyPrimary {
        require(addr != address(0), "Invalid address");
        proposedAllowlistRemove = addr;
        allowlistRemoveProposed = true;
    }

    function confirmAllowlistRemove(address addr) external onlySecondary {
        require(allowlistRemoveProposed, "No proposed allow remove from list pending");
        require(proposedAllowlistRemove == addr, "Address does not match");
        allowlist[addr] = false;
        allowlistRemoveProposed = false;
        proposedAllowlistRemove = address(0);
    }

    // Daily limit update  (propose by primary, confirmed by secondary)
    uint public proposedDailyLimit;
    bool public dailyLimitProposed;
    function proposeLimitChange(uint newLimit) external onlyPrimary {
        proposedDailyLimit = newLimit;
        dailyLimitProposed = true;
    }

    function confirmLimitChange(uint newLimit) external onlySecondary {
        require(dailyLimitProposed, "No proposed daily limit change pending");
        require(proposedDailyLimit == newLimit, "Limit does not match");
        dailyLimit = newLimit;
        dailyLimitProposed = false;
    }

    // Maximum threshold update  (Always need primary and then secondary signer)
    uint public proposedThreshold;
    bool public thresholdProposed;
    function proposeThresholdChange(uint newThreshold) external onlyPrimary {
        proposedThreshold = newThreshold;
        thresholdProposed = true;
    }

    function confirmThresholdChange(uint newThreshold) external onlySecondary {
        require(thresholdProposed, "No proposed treshold change pending");
        require(proposedThreshold == newThreshold, "Threshold does not match");
        highValueThreshold = newThreshold;
        thresholdProposed = false;
    }
 }