// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// CometReg — On-chain name registry, fee in USDC
contract CometReg {
    address public owner;
    struct Record { string data; address registrant; uint256 createdAt; bool active; }
    mapping(bytes32 => Record) private records;
    mapping(bytes32 => string)  private nameOf;
    uint256 public registerFee = 0.01 ether;
    uint256 public totalRegistered;
    event Registered(string name, address indexed who, string data);
    event Updated(string name, string newData);
    constructor() { owner = msg.sender; }
    modifier onlyOwner() { require(msg.sender == owner, "Not owner"); _; }
    function register(string calldata name, string calldata data) external payable {
        require(msg.value >= registerFee, "Fee too low");
        bytes32 key = keccak256(abi.encodePacked(name));
        require(!records[key].active, "Name taken");
        records[key] = Record(data, msg.sender, block.timestamp, true);
        nameOf[key]  = name;
        totalRegistered++;
        emit Registered(name, msg.sender, data);
    }
    function update(string calldata name, string calldata data) external {
        bytes32 key = keccak256(abi.encodePacked(name));
        require(records[key].registrant == msg.sender, "Not owner");
        records[key].data = data;
        emit Updated(name, data);
    }
    function lookup(string calldata name) external view returns (string memory data, address registrant, uint256 createdAt, bool active) {
        Record storage r = records[keccak256(abi.encodePacked(name))];
        return (r.data, r.registrant, r.createdAt, r.active);
    }
    function setFee(uint256 fee) external onlyOwner { registerFee = fee; }
    function withdraw() external onlyOwner { payable(owner).transfer(address(this).balance); }
}