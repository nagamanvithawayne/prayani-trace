// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title PrayaniTrace
/// @notice On-chain batch traceability for Prayani raita: logs each handoff
///         (production, distribution, retail) for a batch. Once written, an
///         event can never be edited or deleted — that's what "on-chain"
///         actually buys you over a normal database.
contract PrayaniTrace {

    enum Stage { Produced, Shipped, Received, OnShelf }

    struct Event {
        Stage stage;
        string location;   // e.g. "Lipari Foods, Warren, MI"
        string note;        // e.g. "Cold-chain verified, 38F"
        uint256 timestamp;  // set by the contract itself, can't be faked
        address loggedBy;   // wallet that submitted this entry
    }

    // batchId (e.g. "PRY-CUC-0614-A") => ordered list of events
    mapping(string => Event[]) private batchEvents;

    // Track which batch IDs exist, so we can list them without an indexer
    string[] private allBatchIds;
    mapping(string => bool) private batchExists;

    // Only wallets added here can log events — keeps the ledger trustworthy
    // by restricting who can write, while anyone can still read/verify.
    mapping(address => bool) public authorizedLoggers;
    address public owner;

    event EventLogged(string indexed batchId, Stage stage, string location, uint256 timestamp, address loggedBy);
    event LoggerAuthorized(address indexed logger);
    event LoggerRevoked(address indexed logger);

    modifier onlyOwner() {
        require(msg.sender == owner, "Not contract owner");
        _;
    }

    modifier onlyAuthorized() {
        require(authorizedLoggers[msg.sender], "Not an authorized logger");
        _;
    }

    constructor() {
        owner = msg.sender;
        authorizedLoggers[msg.sender] = true;
    }

    /// @notice Owner can authorize a new wallet to log events (e.g. a
    ///         kitchen manager's or a Lipari warehouse's wallet address).
    function authorizeLogger(address logger) external onlyOwner {
        authorizedLoggers[logger] = true;
        emit LoggerAuthorized(logger);
    }

    function revokeLogger(address logger) external onlyOwner {
        authorizedLoggers[logger] = false;
        emit LoggerRevoked(logger);
    }

    /// @notice Log a new chain-of-custody event for a batch. Anyone
    ///         authorized can call this; nothing written here can later
    ///         be edited or removed by anyone, including the owner.
    function logEvent(
        string calldata batchId,
        Stage stage,
        string calldata location,
        string calldata note
    ) external onlyAuthorized {
        if (!batchExists[batchId]) {
            batchExists[batchId] = true;
            allBatchIds.push(batchId);
        }

        batchEvents[batchId].push(Event({
            stage: stage,
            location: location,
            note: note,
            timestamp: block.timestamp,
            loggedBy: msg.sender
        }));

        emit EventLogged(batchId, stage, location, block.timestamp, msg.sender);
    }

    /// @notice Read the full chain-of-custody history for a batch.
    function getHistory(string calldata batchId) external view returns (Event[] memory) {
        return batchEvents[batchId];
    }

    /// @notice How many stages have been logged for a batch.
    function getEventCount(string calldata batchId) external view returns (uint256) {
        return batchEvents[batchId].length;
    }

    /// @notice List every batch ID that has ever had an event logged.
    function getAllBatchIds() external view returns (string[] memory) {
        return allBatchIds;
    }
}
